import 'dart:async';
import 'dart:math' show exp, atan, Point, Random;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:flutter_map_mbtiles/flutter_map_mbtiles.dart';
import 'package:geolocator/geolocator.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_compass/flutter_compass.dart';
import 'package:project/data/map_markers.dart';
import 'package:network_info_plus/network_info_plus.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  static const String mbtilesName = 'map.mbtiles';
  static const double minZoom = 12;
  static const double maxZoom = 18;

  String? usertype;
  String? _deviceId;

  final fm.MapController _mapController = fm.MapController();
  late Future<MbTilesTileProvider> _tileProviderFuture;
  LatLng? _myLocation;
  late final fm.LatLngBounds _tileBounds;
  final Map<String, Map<String, dynamic>> _remoteLocations = {};

  String _wifiStatus = 'Checking Wi-Fi...';
  bool _isWiFiConnected = false;

  StreamSubscription<Position>? _positionStream;
  StreamSubscription<ServiceStatus>? _serviceStatusStream;
  StreamSubscription<CompassEvent>? _headingSub;

  Timer? _locationTimer;
  Timer? _pollTimer;
  Timer? _locationTimer2;

  bool _sendingLocation = false;
  bool _mapReady = false;
  bool _hasAutoCentered = false;
  double _heading = 0.0;

  bool _isSendingLocation = false;
  int _consecutiveFailures = 0;
  static const int _maxFailuresBeforeAlert = 3;

  bool _isFetchingRemoteLocations = false;
  StreamSubscription<String?>? _wifiStream;

  final Set<String> _temporarilyBlockedUserIds = {};

  // LoRa ESP32 WiFi info
  static const String baseEsp32SSID = 'ResQFinder';
  static const String esp32Password = 'resqfinder123';
  static const String esp32Ip = '192.168.4.1';

  // Mercator bounds (EPSG:3857)
  final Point<double> _mercatorSW = const Point(13437125.9437, 1604797.7564);
  final Point<double> _mercatorNE = const Point(13474374.5229, 1629771.8798);

  late double screenWidth;
  late double screenHeight;

  double scale(double size) => size * (screenWidth / 400).clamp(0.85, 1.3);

  @override
  void initState() {
    super.initState();
    _locationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _getCurrentLocation();
    });

    _hasAutoCentered = false;
    _tileProviderFuture = _prepareMbtiles();

    final sw = _mercatorToLatLng(_mercatorSW.x, _mercatorSW.y);
    final ne = _mercatorToLatLng(_mercatorNE.x, _mercatorNE.y);
    _tileBounds = fm.LatLngBounds(sw, ne);

    _loadUserData().then((_) async {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _loadLastLocation();
        await _getCurrentLocation(showDialog: false);
      });
      _pollTimer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _fetchRemoteLocations(),
      );
    });

    _listenToWiFiChanges();

    _startLocationStream();

    _headingSub = FlutterCompass.events!.listen((event) {
      if (event.heading != null && mounted) {
        setState(() => _heading = event.heading!);
      }
    });

    _serviceStatusStream = Geolocator.getServiceStatusStream().listen((status) {
      if (status == ServiceStatus.enabled) _getCurrentLocation();
    });
  }

  @override
  void dispose() {
    _headingSub?.cancel();
    _positionStream?.cancel();
    _serviceStatusStream?.cancel();
    _locationTimer?.cancel();
    _pollTimer?.cancel();
    _locationTimer2?.cancel();
    super.dispose();
  }

  int? helpType;
  String? helpLabel;

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUserType = prefs.getString('userType') ?? 'User';
    final savedHelpType = prefs.getInt('helpType');
    final savedHelpLabel = prefs.getString('helpLabel');

    // If userType is rescuer, force helpLabel to 'None'
    if (savedUserType == 'Rescuer') {
      await prefs.setString('helpLabel', 'None');
    }

    setState(() {
      usertype = savedUserType;
      _deviceId =
          prefs.getString('userId') ??
          DateTime.now().millisecondsSinceEpoch.toString();
      helpType = savedHelpType;
      helpLabel = (savedUserType == 'Rescuer') ? 'None' : savedHelpLabel;
    });
  }

  /// Try to get the current connected SSID from multiple sources and return a cleaned string.
  Future<String?> _getCurrentSSID() async {
    String? ssid;
    final NetworkInfo info = NetworkInfo();

    try {
      ssid = await info.getWifiName();
    } catch (_) {
      ssid = null;
    }

    // fallback to wifi_iot
    if (ssid == null || ssid.isEmpty) {
      try {
        ssid = await WiFiForIoTPlugin.getSSID();
      } catch (_) {
        ssid = null;
      }
    }

    if (ssid == null) return null;

    // Common Android behavior: SSID may include surrounding quotes -> strip them
    ssid = ssid.trim();
    if (ssid.startsWith('"') && ssid.endsWith('"') && ssid.length > 1) {
      ssid = ssid.substring(1, ssid.length - 1);
    }
    return ssid;
  }

  void _startLocationStream() {
    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          ),
        ).listen((pos) {
          final current = LatLng(pos.latitude, pos.longitude);
          if (_tileBounds.contains(current) && mounted) {
            setState(() => _myLocation = current);
            if (_mapReady && !_hasAutoCentered) {
              _mapController.move(current, maxZoom);
              _hasAutoCentered = true;
            }
            // ❌ REMOVED: if (_sendingLocation) _sendLocationToESP32(current);
            // The timer in _toggleSendingLocation already handles sending
            _saveLastLocation(current);
          }
        });
  }

  void _showLocationAccuracyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'To continue, your device will need to use Location Accuracy',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('The following settings should be on:'),
                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Device location'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.my_location, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Location Accuracy, which provides more accurate location '
                        'for apps and services using sensors and wireless signals.',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Text(
                  'You can change this anytime in location settings.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No thanks'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await Geolocator.openLocationSettings();
              },
              child: const Text(
                'Turn on',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _getCurrentLocation({bool showDialog = false}) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (showDialog && mounted) {
        _showMessageDialog('Location Disabled', 'Please enable GPS.');
      }
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (showDialog && mounted) {
          _showMessageDialog(
            'Permission Denied',
            'Location permission is required.',
          );
        }
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (showDialog && mounted) {
        _showMessageDialog(
          'Permission Permanently Denied',
          'Please enable location permission from settings.',
        );
      }
      return false;
    }
    // Everything OK: get current location
    final pos = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _myLocation = LatLng(pos.latitude, pos.longitude);
      });
    }
    return true;
  }

  void _listenToWiFiChanges() {
    _wifiStream?.cancel();

    // Periodically check SSID every 2s for live updates
    _wifiStream = Stream.periodic(const Duration(seconds: 2))
        .asyncMap((_) => _getCurrentSSID())
        .listen((ssid) {
          if (!mounted) return;

          bool connected = ssid != null && ssid.startsWith(baseEsp32SSID);

          setState(() {
            _isWiFiConnected = connected;
            _wifiStatus = connected
                ? 'Connected to $ssid'
                : 'Not connected to $baseEsp32SSID';
          });
        });
  }

  Future<void> _saveLastLocation(LatLng location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('last_lat', location.latitude);
    await prefs.setDouble('last_lon', location.longitude);
  }

  Future<void> _loadLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('last_lat');
    final lon = prefs.getDouble('last_lon');
    if (lat != null && lon != null && mounted) {
      final lastLocation = LatLng(lat, lon);
      setState(() => _myLocation = lastLocation);
      if (_mapReady && !_hasAutoCentered) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(lastLocation, maxZoom);
          _hasAutoCentered = true;
        });
      }
    }
  }

  Future<void> _fetchRemoteLocations() async {
    if (_isFetchingRemoteLocations) return; // Skip if already fetching
    _isFetchingRemoteLocations = true;

    try {
      if (usertype == null) return;

      final ssid = await _getCurrentSSID();
      if (ssid == null || !ssid.startsWith(baseEsp32SSID)) {
        if (_isWiFiConnected) {
          setState(() {
            _wifiStatus = 'Disconnected';
            _isWiFiConnected = false;
          });
        }
        return;
      }

      final response = await http
          .get(Uri.parse('http://$esp32Ip/messages'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 && mounted) {
        if (response.body.isEmpty || response.body == 'null') {
          debugPrint('⚠️ Empty response — clearing remote locations.');
          if (mounted) {
            setState(() => _remoteLocations.clear());
          }
          return;
        }

        // Parse raw text response instead of JSON
        final lines = response.body.trim().split('\n');

        // Build new map without setState
        final Map<String, Map<String, dynamic>> newLocations = {};

        for (final line in lines) {
          if (line.isEmpty) continue;

          // Count commas before splitting (optimization)
          int commaCount = 0;
          for (int i = 0; i < line.length; i++) {
            if (line[i] == ',') commaCount++;
          }

          if (commaCount < 7) {
            // Should have at least 7 commas for 8 fields
            debugPrint('⚠️ Invalid message format: $line');
            continue;
          }

          final parts = line.split(',');
          if (parts.length < 8) {
            debugPrint('⚠️ Invalid message format: $line');
            continue;
          }

          final id = parts[0];
          if (id == _deviceId) continue;

          final remoteUserType = parts[1]; // "U" or "R"
          if (usertype == 'User' && remoteUserType == 'U') continue;

          newLocations[id] = {
            'lat': double.tryParse(parts[2]) ?? 0.0,
            'lon': double.tryParse(parts[3]) ?? 0.0,
            'userType': remoteUserType,
            'fullname': parts[4],
            'address': parts[5],
            'contact': parts[6],
            'helpLabel': parts[7],
          };
        }

        // Only call setState if data changed
        if (!_mapsAreEqual(_remoteLocations, newLocations)) {
          setState(() {
            _remoteLocations.clear();
            _remoteLocations.addAll(newLocations);
          });
        }
      } else {
        debugPrint('⚠️ HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to fetch messages: $e');
    } finally {
      _isFetchingRemoteLocations = false;
    }
  }

  // Helper to compare maps
  bool _mapsAreEqual(
    Map<String, Map<String, dynamic>> a,
    Map<String, Map<String, dynamic>> b,
  ) {
    if (a.length != b.length) return false;
    for (var key in a.keys) {
      if (!b.containsKey(key)) return false;
      // Simple comparison - could be more sophisticated
      if (a[key].toString() != b[key].toString()) return false;
    }
    return true;
  }

  /// Send location payload via POST 'message' as the ESP32 expects.
  Future<void> _sendLocationToESP32(LatLng loc) async {
    if (_isSendingLocation) return; // Prevent overlapping sends
    _isSendingLocation = true;

    try {
      // ✅ Random delay to avoid simultaneous sends
      final randomDelayMs = Random().nextInt(500); // 0–499 ms
      await Future.delayed(Duration(milliseconds: randomDelayMs));

      // Defensive checks
      final ssid = await _getCurrentSSID();
      if (ssid == null || !ssid.startsWith(baseEsp32SSID)) {
        debugPrint(
          '⚠️ Skipping send: not connected to ESP32 AP (current: $ssid)',
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final firstName = prefs.getString('firstName') ?? '';
      final lastName = prefs.getString('lastName') ?? '';
      final fullName = '$firstName $lastName';
      final address = prefs.getString('address') ?? 'No address';
      final contact = prefs.getString('contactNumber') ?? 'No contact';
      final helpLabel = prefs.getString('helpLabel') ?? 'None';

      // Map helpLabel to a single letter
      String shortHelpLabel;
      switch (helpLabel.toLowerCase()) {
        case 'ambulance':
          shortHelpLabel = 'A';
          break;
        case 'police':
          shortHelpLabel = 'P';
          break;
        case 'firefighter':
        case 'fire':
          shortHelpLabel = 'F';
          break;
        case 'rescue':
        case 'rescuer':
          shortHelpLabel = 'R';
          break;
        default:
          shortHelpLabel = 'N'; // None or unknown
          break;
      }

      // Map usertype to single letter
      String shortUserType;
      switch (usertype?.toLowerCase()) {
        case 'user':
          shortUserType = 'U';
          break;
        case 'rescuer':
          shortUserType = 'R';
          break;
        default:
          shortUserType = 'U';
          break;
      }

      final payload =
          '$_deviceId,$shortUserType,${loc.latitude.toStringAsFixed(6)},${loc.longitude.toStringAsFixed(6)},$fullName,$address,$contact,$shortHelpLabel';

      debugPrint('📤 Sending payload to ESP32: $payload');
      final response = await http
          .post(
            Uri.parse('http://$esp32Ip/send'),
            headers: {'Content-Type': 'text/plain'},
            body: payload,
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        debugPrint('✅ Location posted to ESP32 successfully.');
        _consecutiveFailures = 0; // Reset on success
      } else {
        debugPrint(
          '❌ ESP32 responded ${response.statusCode}: ${response.body}',
        );
        _consecutiveFailures++;
        _handleSendFailure();
      }
    } catch (e) {
      debugPrint('⚠️ HTTP error sending location: $e');
      _consecutiveFailures++;
      _handleSendFailure();
    } finally {
      _isSendingLocation = false; // Always reset flag
    }
  }

  void _handleSendFailure() {
    if (_consecutiveFailures >= _maxFailuresBeforeAlert && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send location. Check connection.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      _consecutiveFailures = 0; // Reset to avoid spam
    }
  }

  Future<void> _toggleSendingLocation() async {
    if (_sendingLocation) {
      // Stop sending
      _locationTimer?.cancel();
      _sendingLocation = false;
      await _sendRemoveLocation();
    } else {
      // Start sending only if Wi-Fi connected (check real SSID)
      final ssid = await _getCurrentSSID();
      if (ssid == null || !ssid.startsWith(baseEsp32SSID)) {
        // try reconnect once, then re-check
        final ssid2 = await _getCurrentSSID();
        if (ssid2 == null || !ssid2.startsWith(baseEsp32SSID)) {
          if (mounted) _showWiFiChoiceDialog();
          return;
        }
      }

      _sendingLocation = true;

      // Use a periodic timer that verifies SSID with the robust helper
      _locationTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        final currentSSID = await _getCurrentSSID();
        if (currentSSID == null || !currentSSID.startsWith(baseEsp32SSID)) {
          debugPrint(
            '⚠️ Wi-Fi lost or changed ($currentSSID). Stopping location sending.',
          );
          _locationTimer?.cancel();
          _sendingLocation = false;
          await _sendRemoveLocation();
          if (mounted) setState(() {});
          return;
        }

        if (_myLocation != null) {
          await _sendLocationToESP32(_myLocation!);
        } else {
          debugPrint('⚠️ No GPS location yet, skipping send.');
        }
      });
    }

    if (mounted) setState(() {});
  }

  Future<void> _sendRemoveLocation() async {
    final payload = '$_deviceId,REMOVE';
    try {
      debugPrint('📤 Sending REMOVE to ESP32 for $_deviceId');
      await http
          .post(
            Uri.parse('http://$esp32Ip/send'),
            headers: {'Content-Type': 'text/plain'},
            body: payload,
          )
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('⚠️ Error sending REMOVE: $e');
    }
  }

  Future<MbTilesTileProvider> _prepareMbtiles() async {
    final documents = await getApplicationDocumentsDirectory();
    final mbtilesDir = Directory('${documents.path}/mbtiles');
    if (!await mbtilesDir.exists()) await mbtilesDir.create(recursive: true);

    final targetPath = '${mbtilesDir.path}/$mbtilesName';
    final targetFile = File(targetPath);

    if (!await targetFile.exists()) {
      final data = await rootBundle.load('assets/mbtiles/$mbtilesName');
      await targetFile.writeAsBytes(data.buffer.asUint8List());
    }

    return MbTilesTileProvider.fromPath(path: targetPath);
  }

  static LatLng _mercatorToLatLng(double x, double y) {
    final lon = (x / 20037508.34) * 180.0;
    var lat = (y / 20037508.34) * 180.0;
    lat = 180 / pi * (2 * atan(exp(lat * pi / 180.0)) - pi / 2);
    return LatLng(lat, lon);
  }

  // ----------------- UI -----------------
  Widget _buildMarkerLayer() {
    if (_myLocation == null) return const fm.MarkerLayer(markers: []);

    final markers = <fm.Marker>[
      buildMainUserMarker(
        location: _myLocation!,
        heading: _heading,
        imagePath: (usertype == 'User')
            ? 'assets/icons/user.png'
            : 'assets/icons/rescuer.png',
      ),
    ];

    const double markerBoxSize = 100;
    const double imageSize = 50;
    const double bigCircleSize = 24;
    const double smallDotSize = 12;
    const double gap = -12;

    _remoteLocations.forEach((id, info) {
      // Skip temporarily blocked users
      if (_temporarilyBlockedUserIds.contains(id)) return;

      final LatLng loc = LatLng(info['lat'], info['lon']);
      final help = (info['helpLabel'] ?? 'None').toString().toLowerCase();
      String iconPath;

      if (help.contains('f')) {
        iconPath = 'assets/icons/fire.png';
      } else if (help.contains('a')) {
        iconPath = 'assets/icons/first-aid-box.png';
      } else if (help.contains('r')) {
        iconPath = 'assets/icons/sos.png';
      } else if (help.contains('p')) {
        iconPath = 'assets/icons/handcuffs.png';
      } else {
        iconPath = 'assets/icons/rescuer.png';
      }

      markers.add(
        fm.Marker(
          point: loc,
          width: markerBoxSize,
          height: markerBoxSize,
          child: GestureDetector(
            onTap: () => _showUserInfoDialog(info, id),
            child: SizedBox(
              width: markerBoxSize,
              height: markerBoxSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: bigCircleSize,
                    height: bigCircleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurple.withOpacity(0.1),
                    ),
                  ),
                  Container(
                    width: smallDotSize,
                    height: smallDotSize,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurple,
                    ),
                  ),
                  Positioned(
                    top: (bigCircleSize / 2) + gap,
                    child: Container(
                      width: imageSize,
                      height: imageSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.deepPurple.shade200,
                        border: Border.all(color: Colors.white, width: 3),
                        image: DecorationImage(
                          image: AssetImage(iconPath),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });

    return fm.MarkerLayer(markers: markers);
  }

  Widget _buildSendLocationButton() {
    return Positioned(
      right: scale(20),
      bottom: scale(100),
      child: FloatingActionButton.extended(
        onPressed: () async {
          bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
          if (!serviceEnabled) {
            _showMessageDialog('Location Disabled', 'Please enable GPS.');
            return;
          }
          bool connected = await _ensureWiFiConnected();
          if (!connected) return;

          // toggle sending
          await _toggleSendingLocation();
        },
        icon: Icon(
          _sendingLocation ? Iconsax.stop : Iconsax.send_1,
          size: scale(22),
        ),
        label: Text(
          _sendingLocation ? 'Stop Sending' : 'Send Location',
          style: TextStyle(fontSize: scale(14)),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: scale(18),
          vertical: scale(10),
        ),
      ),
    );
  }

  Widget _buildCenterLocationButton() {
    return Positioned(
      right: scale(20),
      bottom: scale(170),
      child: FloatingActionButton(
        onPressed: () async {
          bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();

          if (!isLocationEnabled) {
            _showLocationAccuracyDialog();
            return;
          }

          if (_myLocation != null) {
            _mapController.move(_myLocation!, maxZoom);
          } else {
            await _getCurrentLocation(showDialog: true);
            if (_myLocation != null) {
              _mapController.move(_myLocation!, maxZoom);
            }
          }
        },
        child: SizedBox(
          height: scale(60),
          width: scale(60),
          child: Lottie.asset('assets/lotties/location_center.json'),
        ),
      ),
    );
  }

  void _showWiFiOffDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Wi-Fi Required'),
        content: Text(
          'This feature requires connection to a network starting with "$baseEsp32SSID".\n\n'
          'Please turn on Wi-Fi or connect to the correct network.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await WiFiForIoTPlugin.setEnabled(true, shouldOpenSettings: true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Open Wi-Fi Settings',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _ensureWiFiConnected() async {
    final ssid = await _getCurrentSSID();

    if (ssid != null && ssid.startsWith(baseEsp32SSID)) {
      setState(() {
        _wifiStatus = 'Connected to $ssid';
        _isWiFiConnected = true;
      });
      return true;
    }

    // Not connected: show dialog instead of auto-connect
    if (mounted) _showWiFiOffDialog();
    return false;
  }

  Widget _showWiFiStatusBanner() {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _isWiFiConnected ? Colors.green[600] : Colors.red[600],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isWiFiConnected ? Icons.wifi : Icons.wifi_off,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              _wifiStatus,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  void _showWiFiChoiceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('WiFi Required'),
        content: Text(
          'This feature requires connection to a network starting with "$baseEsp32SSID".\n\nWould you like to connect now?',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              List<WifiNetwork> wifiList = [];
              try {
                wifiList = await WiFiForIoTPlugin.loadWifiList();
              } catch (e) {
                debugPrint('⚠️ WiFi scan error: $e');
              }
              final target = wifiList.firstWhere(
                (wifi) =>
                    wifi.ssid != null && wifi.ssid!.startsWith(baseEsp32SSID),
                orElse: () => WifiNetwork.fromJson({'ssid': baseEsp32SSID}),
              );

              await WiFiForIoTPlugin.connect(
                target.ssid ?? baseEsp32SSID,
                password: esp32Password,
                security: NetworkSecurity.WPA,
              );

              debugPrint('✅ Connecting to ${target.ssid}');
            },
            child: const Text('Connect', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showMessageDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showUserInfoDialog(Map<String, dynamic> userInfo, String userId) {
    // Mapping short codes to full names
    final userTypeMap = {'U': 'User', 'R': 'Rescuer'};
    final helpLabelMap = {
      'A': 'Ambulance',
      'P': 'Police',
      'F': 'Firefighter',
      'R': 'Rescue',
      'N': 'None',
    };

    // Transform received codes to full names
    final userType = userTypeMap[userInfo['userType'] ?? 'U'] ?? 'User';
    final helpLabel = helpLabelMap[userInfo['helpLabel'] ?? 'N'] ?? 'None';

    showDialog(
      context: context,
      builder: (context) {
        final isUser = userType == 'User';
        final avatar = isUser
            ? 'assets/icons/user.png'
            : 'assets/icons/rescuer.png';

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(scale(20)),
          ),
          titlePadding: EdgeInsets.all(0),
          contentPadding: EdgeInsets.symmetric(
            horizontal: scale(20),
            vertical: scale(10),
          ),
          title: Container(
            padding: EdgeInsets.all(scale(16)),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(scale(20)),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: scale(26),
                  backgroundImage: AssetImage(avatar),
                ),
                SizedBox(width: scale(12)),
                Expanded(
                  child: Text(
                    userInfo['fullname'] ?? 'Unknown User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: scale(18),
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isUser)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      Iconsax.location,
                      color: Colors.deepPurple,
                      size: scale(20),
                    ),
                    title: Text(
                      "Address",
                      style: TextStyle(fontSize: scale(15)),
                    ),
                    subtitle: Text(
                      userInfo['address'] ?? 'Unknown',
                      style: TextStyle(fontSize: scale(14)),
                    ),
                  ),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Iconsax.call,
                    color: Colors.deepPurple,
                    size: scale(20),
                  ),
                  title: Text(
                    "Contact Number",
                    style: TextStyle(fontSize: scale(15)),
                  ),
                  subtitle: Text(
                    userInfo['contact'] ?? 'N/A',
                    style: TextStyle(fontSize: scale(14)),
                  ),
                ),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Iconsax.user_tag,
                    color: Colors.deepPurple,
                    size: scale(20),
                  ),
                  title: Text("User ID", style: TextStyle(fontSize: scale(15))),
                  subtitle: Text(userId, style: TextStyle(fontSize: scale(14))),
                ),
                ListTile(
                  dense: true,
                  leading: Icon(
                    Iconsax.info_circle,
                    color: Colors.deepPurple,
                    size: scale(20),
                  ),
                  title: Text(
                    "Help Type",
                    style: TextStyle(fontSize: scale(15)),
                  ),
                  subtitle: Text(
                    helpLabel,
                    style: TextStyle(fontSize: scale(14)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            // Close button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontSize: scale(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Remove Location button, only for rescuers
            if (isUser)
              TextButton(
                onPressed: () {
                  setState(() {
                    _temporarilyBlockedUserIds.add(userId);
                  });
                  Navigator.pop(context);
                },
                child: Text(
                  "Remove Location",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: scale(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
    return Scaffold(
      body: FutureBuilder<MbTilesTileProvider>(
        future: _tileProviderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading MBTiles: ${snapshot.error}'),
            );
          }

          final tileProvider = snapshot.data!;

          return Stack(
            children: [
              fm.FlutterMap(
                mapController: _mapController,
                options: fm.MapOptions(
                  initialCenter: _tileBounds.center,
                  initialZoom: 13,
                  minZoom: minZoom,
                  maxZoom: maxZoom,
                  cameraConstraint: fm.CameraConstraint.contain(
                    bounds: _tileBounds,
                  ),
                  onMapReady: () {
                    if (!mounted) return;
                    setState(() => _mapReady = true);
                    if (_myLocation != null) {
                      _mapController.move(_myLocation!, maxZoom);
                    }
                  },
                  interactionOptions: const fm.InteractionOptions(
                    flags:
                        fm.InteractiveFlag.drag |
                        fm.InteractiveFlag.pinchZoom |
                        fm.InteractiveFlag.doubleTapZoom,
                  ),
                ),
                children: [
                  fm.TileLayer(
                    tileProvider: tileProvider,
                    urlTemplate: '{z}/{x}/{y}.png',
                    tileDimension: 256,
                  ),
                  _buildMarkerLayer(),
                ],
              ),
              _buildSendLocationButton(),
              _buildCenterLocationButton(),
              Positioned(
                left: 0,
                right: 0,
                top: MediaQuery.of(context).padding.top + 40,
                child: _showWiFiStatusBanner(),
              ),
              if (helpLabel != null && usertype != 'Rescuer')
                Positioned(
                  top: MediaQuery.of(context).padding.top + 80,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(
                          50,
                        ), // 🟢 Keeps it oval
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Requesting: $helpLabel',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
