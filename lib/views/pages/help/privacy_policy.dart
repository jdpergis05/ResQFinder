import 'package:flutter/material.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/profile_page.dart';
import 'package:project/views/widget_tree.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        selectedPageNotifier.value = 3;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WidgetTree()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Privacy Policy"),
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
                (route) => false,
              );
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "ResQFinder Privacy Policy",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Last updated: October 16, 2025",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              const Text(
                "Your privacy is important to us. This Privacy Policy explains how we collect, use, and protect your personal information when using the ResQFinder mobile application.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 25),

              _buildSectionTitle("1. Information We Collect"),
              const Text(
                "• Location Data – We collect your device’s GPS coordinates to help rescuers and users locate each other during emergencies.\n"
                "• Full Name – Used to identify your account and personalize your experience within the application.\n"
                "• Address – Used for verification or to provide relevant location-based services or assistance.\n"
                "• Contact Number – Used to reach the user in case communication through the map is lost or unavailable.\n"
                "• Network Information – Used to connect with nearby ESP32 LoRa devices for offline communication.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("2. How We Use Your Information"),
              const Text(
                "We use the collected data to:\n"
                "• Share your location with rescuers or users nearby.\n"
                "• Display nearby users on the map.\n"
                "• Improve connectivity and reliability of the app’s offline location sharing features.\n"
                "• Provide a better rescue coordination experience.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("3. Data Sharing and Security"),
              const Text(
                "• Your data is not shared with any third parties.\n"
                "• Location and identification data are transmitted only through local Wi-Fi or LoRa networks.\n"
                "• We apply security measures to prevent unauthorized access to your information.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("4. Data Retention"),
              const Text(
                "Your location and device data are stored temporarily and automatically deleted after disconnection or upon stopping location sharing.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("5. Your Rights"),
              const Text(
                "You have the right to:\n"
                "• Stop location sharing anytime.\n"
                "• Request removal of stored data.\n"
                "• Refuse permission for location access (though some features may be limited).",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("6. Updates to This Policy"),
              const Text(
                "We may update this Privacy Policy from time to time. Updates will be reflected in this section, and we encourage you to review it regularly.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),

              _buildSectionTitle("7. Contact Us"),
              const Text(
                "If you have any questions or concerns regarding this Privacy Policy, please contact our development team via the Contact Us page.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 30),

              const Divider(),
              Center(
                child: Text(
                  "© 2025 ResQFinder Dev Team",
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.deepPurple,
        ),
      ),
    );
  }
}
