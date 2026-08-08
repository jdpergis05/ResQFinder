import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallPage extends StatelessWidget {
  const CallPage({super.key});

  Future<void> _makePhoneCall(String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Failed to launch dialer for $number');
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final isSmallScreen = screenHeight < 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Responsive scaling helpers
    double fontScale(double size) =>
        size * (screenWidth / 400).clamp(0.85, 1.25);
    double paddingScale(double size) =>
        size * (screenWidth / 400).clamp(0.9, 1.3);

    final isWideScreen = screenWidth > 600;

    final List<Map<String, dynamic>> emergencyContacts = [
      {
        'name': 'Police Station',
        'number': '911',
        'desc': 'Local law enforcement & immediate emergency assistance.',
        'icon': Icons.local_police_rounded,
        'gradient': [Colors.blue.shade600, Colors.indigo.shade800],
      },
      {
        'name': 'Fire Department',
        'number': '912',
        'desc': 'Fire suppression, rescue, and hazmat response.',
        'icon': Icons.local_fire_department_rounded,
        'gradient': [Colors.orange.shade500, Colors.red.shade700],
      },
      {
        'name': 'Ambulance / Medical',
        'number': '913',
        'desc': 'Medical emergencies, trauma, and ambulance transport.',
        'icon': Icons.medical_services_rounded,
        'gradient': [Colors.pink.shade500, Colors.red.shade700],
      },
      {
        'name': 'Disaster Response',
        'number': '914',
        'desc': 'Severe weather, flood response, and search & rescue.',
        'icon': Icons.warning_amber_rounded,
        'gradient': [Colors.amber.shade500, Colors.orange.shade800],
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        toolbarHeight: isSmallScreen ? 70 : 85,
        elevation: 2,
        title: Text(
          'Emergency Contacts',
          style: TextStyle(
            fontSize: fontScale(22),
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(paddingScale(16)),
          child: Column(
            children: [
              // SOS Alert Header Card
              Container(
                padding: EdgeInsets.all(paddingScale(16)),
                margin: EdgeInsets.only(bottom: paddingScale(16)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF450A0A).withOpacity(0.4), Colors.redAccent.withOpacity(0.15)]
                        : [Colors.red.shade50, Colors.red.shade100.withOpacity(0.4)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? Colors.redAccent.withOpacity(0.2) : Colors.red.shade200.withOpacity(0.7),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(paddingScale(10)),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.redAccent,
                        size: fontScale(30),
                      ),
                    ),
                    SizedBox(width: paddingScale(16)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SOS Emergency Hotlines',
                            style: TextStyle(
                              fontSize: fontScale(16),
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.redAccent.shade100 : Colors.red.shade900,
                            ),
                          ),
                          SizedBox(height: paddingScale(4)),
                          Text(
                            'Tap any emergency service below to place a direct call. Please report responsively.',
                            style: TextStyle(
                              fontSize: fontScale(12.5),
                              color: isDark ? Colors.grey.shade400 : Colors.red.shade800,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Contacts List / Grid
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: emergencyContacts.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWideScreen ? 2 : 1,
                    crossAxisSpacing: paddingScale(16),
                    mainAxisSpacing: paddingScale(14),
                    mainAxisExtent: fontScale(125), // Fix height of cards
                  ),
                  itemBuilder: (context, index) {
                    final contact = emergencyContacts[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.15 : 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => _makePhoneCall(contact['number'] as String),
                          child: Padding(
                            padding: EdgeInsets.all(paddingScale(14)),
                            child: Row(
                              children: [
                                // Icon Box
                                Container(
                                  width: fontScale(56),
                                  height: fontScale(56),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: contact['gradient'] as List<Color>,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (contact['gradient'] as List<Color>)[0].withOpacity(0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    contact['icon'] as IconData,
                                    color: Colors.white,
                                    size: fontScale(26),
                                  ),
                                ),
                                SizedBox(width: paddingScale(14)),
                                // Details Text
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        contact['name'] as String,
                                        style: TextStyle(
                                          fontSize: fontScale(16.5),
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                                        ),
                                      ),
                                      SizedBox(height: paddingScale(3)),
                                      Text(
                                        contact['desc'] as String,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: fontScale(12.5),
                                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                          height: 1.25,
                                        ),
                                      ),
                                      SizedBox(height: paddingScale(6)),
                                      // Phone Tag
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_rounded,
                                            size: fontScale(12),
                                            color: Colors.green.shade600,
                                          ),
                                          SizedBox(width: fontScale(4)),
                                          Text(
                                            contact['number'] as String,
                                            style: TextStyle(
                                              fontSize: fontScale(13),
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: paddingScale(10)),
                                // Call Button
                                Container(
                                  width: fontScale(42),
                                  height: fontScale(42),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [Colors.green.shade500, Colors.teal.shade600],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.shade500.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.phone_in_talk_rounded,
                                    color: Colors.white,
                                    size: fontScale(18),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
