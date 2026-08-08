import 'package:flutter/material.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/location_page.dart';
import 'package:project/views/pages/profile_page.dart';
import 'package:project/views/pages/request_assistant_page.dart';
import 'package:project/views/pages/call_page.dart';
import 'pages/widget/navigationbar_widget.dart';

List<Widget> pages = [
  const LocationPage(),
  const RequestAssistantPage(),
  const CallPage(),
  const ProfilePage(),
];

class WidgetTree extends StatefulWidget {
  const WidgetTree({super.key});

  @override
  State<WidgetTree> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 700;

    return WillPopScope(
      onWillPop: () async {
        if (selectedPageNotifier.value != 0) {
          selectedPageNotifier.value = 0; // Go back to the main tab
          return false; // Prevent app exit
        } else {
          // --- Adaptive exit dialog ---
          final shouldExit = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                insetPadding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.08,
                ),
                title: Text(
                  'Exit App',
                  style: TextStyle(
                    fontSize: isTablet ? 26 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: Text(
                  'Do you want to close the app?',
                  style: TextStyle(fontSize: isTablet ? 20 : 16),
                ),
                actionsAlignment: MainAxisAlignment.spaceEvenly,
                actionsPadding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.02,
                  vertical: size.height * 0.01,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: isTablet ? 18 : 16,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 24 : 18,
                        vertical: isTablet ? 14 : 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      'Exit',
                      style: TextStyle(
                        fontSize: isTablet ? 18 : 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
          return shouldExit ?? false;
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        bottomNavigationBar: const NavigationbarWidget(),
        body: ValueListenableBuilder<int>(
          valueListenable: selectedPageNotifier,
          builder: (context, selectedIndex, _) {
            // --- Adaptive content padding based on screen size ---
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Padding(
                key: ValueKey<int>(selectedIndex),
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.02,
                  vertical: size.height * 0.01,
                ),
                child: pages[selectedIndex],
              ),
            );
          },
        ),
      ),
    );
  }
}
