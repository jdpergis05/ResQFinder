import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:project/views/pages/login_page.dart';
import 'package:project/views/pages/user_type_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isTablet = size.width > 700;

    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        appBar: AppBar(elevation: 0),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.02,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- Animation ---
                  Lottie.asset(
                    'assets/lotties/location.json',
                    width: size.width * (isTablet ? 0.5 : 0.7),
                    height: size.height * (isTablet ? 0.4 : 0.3),
                  ),

                  SizedBox(height: size.height * 0.04),

                  // --- App Name ---
                  Text(
                    "Res Q Finder",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet
                          ? 48
                          : isSmallScreen
                          ? 28
                          : 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),

                  SizedBox(height: size.height * 0.015),

                  // --- Tagline ---
                  Text(
                    "Quick. Reliable. Life-saving.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet
                          ? 20
                          : isSmallScreen
                          ? 14
                          : 16,
                      color: Colors.black87,
                    ),
                  ),

                  SizedBox(height: size.height * 0.07),

                  // --- Main Card ---
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(size.width * 0.06),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // --- Get Started Button ---
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: size.height * 0.02,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              elevation: 4,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const UsertypePage(),
                                ),
                              );
                            },
                            child: Text(
                              "Get Started",
                              style: TextStyle(
                                fontSize: isTablet
                                    ? 22
                                    : isSmallScreen
                                    ? 16
                                    : 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: size.height * 0.02),

                        // --- Login Link ---
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          },
                          child: Text(
                            "Already have an account? Log in",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: isTablet
                                  ? 18
                                  : isSmallScreen
                                  ? 14
                                  : 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
