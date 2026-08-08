import 'package:flutter/material.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/rescuer_signup_page.dart';
import 'package:project/views/pages/user_signup_page.dart';

class UsertypePage extends StatelessWidget {
  const UsertypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWideScreen = width > 600; // tablet or web

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWideScreen ? width * 0.15 : 24,
                vertical: 40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Select User Type",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Choose how you’ll use the app",
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 40),

                  // Layout changes: side by side for wide screens, stacked for mobile
                  Flex(
                    direction: isWideScreen ? Axis.horizontal : Axis.vertical,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: isWideScreen ? 1 : 0,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ValueListenableBuilder(
                            valueListenable: isDarkModeNotifier,
                            builder: (context, isDarkMode, _) {
                              return _buildOptionCard(
                                context,
                                title: "User",
                                subtitle:
                                    "Request help and share your location",
                                image: "assets/icons/user.png",
                                color: isDarkMode
                                    ? Colors.blueGrey.shade700
                                    : Colors.lightBlueAccent.shade100,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SignupPage(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      if (isWideScreen)
                        const SizedBox(width: 20)
                      else
                        const SizedBox(height: 25),
                      Expanded(
                        flex: isWideScreen ? 1 : 0,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ValueListenableBuilder(
                            valueListenable: isDarkModeNotifier,
                            builder: (context, isDarkMode, _) {
                              return _buildOptionCard(
                                context,
                                title: "Rescuer",
                                subtitle: "Assist and locate people in need",
                                image: "assets/icons/rescuer.png",
                                color: isDarkMode
                                    ? Colors.teal.shade700
                                    : Colors.greenAccent.shade100,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RescuerSignupPage(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// --- Custom Animated Option Card ---
  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String image,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      splashColor: Colors.black12,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: title,
                child: Image.asset(image, height: 120, fit: BoxFit.contain),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[800], fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
