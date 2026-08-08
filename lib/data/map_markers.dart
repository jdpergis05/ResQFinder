import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'map_cone_pointer.dart';

/// Builds a marker for the main user with the cone (heading) indicator
Marker buildMainUserMarker({
  required LatLng location,
  required double heading,
  String? imagePath,
}) {
  const double markerBoxSize = 100;
  const double imageSize = 50;
  const double bigCircleSize = 24;
  const double smallDotSize = 12;
  const double gap = -12;

  return Marker(
    point: location,
    width: markerBoxSize,
    height: markerBoxSize,
    child: SizedBox(
      width: markerBoxSize,
      height: markerBoxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Direction cone
          Transform.rotate(
            angle: heading * (3.14159 / 180.0),
            child: const CustomPaint(
              size: Size(80, 80),
              painter: ConePainter(color: Colors.blue, length: 100, width: 100),
            ),
          ),

          // Outer circle
          Container(
            width: bigCircleSize,
            height: bigCircleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.shade100,
            ),
          ),

          // Inner dot
          Container(
            width: smallDotSize,
            height: smallDotSize,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.lightBlue,
            ),
          ),

          // Profile image
          Positioned(
            top: (bigCircleSize / 2) + gap,
            child: Container(
              width: imageSize,
              height: imageSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                color: Colors.blue,
                image: DecorationImage(
                  image: AssetImage(imagePath ?? ''),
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
  );
}

/// Builds markers for all remote (other) users
List<Marker> buildRemoteUserMarkers(Map<String, LatLng> remoteLocations, user) {
  const double markerBoxSize = 100;
  const double imageSize = 50;
  const double bigCircleSize = 24;
  const double smallDotSize = 12;
  const double gap = -12;

  final List<Marker> markers = [];

  remoteLocations.forEach((id, latlng) {
    markers.add(
      Marker(
        point: latlng,
        width: markerBoxSize,
        height: markerBoxSize,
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
                  color: Colors.blue.shade100,
                ),
              ),
              Container(
                width: smallDotSize,
                height: smallDotSize,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.lightBlue,
                ),
              ),
              Positioned(
                top: (bigCircleSize / 2) + gap,
                child: Container(
                  width: imageSize,
                  height: imageSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    image: DecorationImage(
                      image: AssetImage(user),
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
    );
  });

  return markers;
}
