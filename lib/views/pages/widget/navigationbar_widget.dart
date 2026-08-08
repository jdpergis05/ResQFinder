import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/location_page.dart';
import 'package:project/views/pages/profile_page.dart';
import 'package:project/views/pages/request_assistant_page.dart';
import 'package:project/views/pages/call_page.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

class NavigationbarWidget extends StatefulWidget {
  const NavigationbarWidget({super.key});

  @override
  State<NavigationbarWidget> createState() => _NavigationbarWidgetState();
}

class _NavigationbarWidgetState extends State<NavigationbarWidget> {
  final List<Widget> pages = [
    const LocationPage(),
    const RequestAssistantPage(),
    const CallPage(),
    const ProfilePage(),
  ];

  final _items = [
    SalomonBottomBarItem(
      selectedColor: Colors.blue,
      icon: const Icon(Iconsax.map),
      title: const Text('Location'),
    ),
    SalomonBottomBarItem(
      selectedColor: Colors.redAccent,
      icon: const Icon(Iconsax.flag_2),
      title: const Text('Request'),
    ),
    SalomonBottomBarItem(
      selectedColor: Colors.tealAccent,
      icon: const Icon(Iconsax.call),
      title: const Text('Call'),
    ),
    SalomonBottomBarItem(
      selectedColor: Colors.blueAccent,
      icon: const Icon(Iconsax.user),
      title: const Text('Profile'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isSmallScreen = mediaQuery.size.height < 700;

    return ValueListenableBuilder<int>(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false, // handle manually
            child: Stack(
              children: [
                Positioned.fill(child: pages[selectedPage]),

                // Floating adaptive bottom navigation bar
                Positioned(
                  left: isSmallScreen ? 10 : 16,
                  right: isSmallScreen ? 10 : 16,
                  bottom: 16,
                  child: AnimatedOpacity(
                    opacity: selectedPage == 3 ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 500),
                    child: IgnorePointer(
                      ignoring: selectedPage == 3,
                      child: PhysicalModel(
                        color: isDarkModeNotifier.value
                            ? const Color(0xFF202124)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        elevation: 8,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            alignment: Alignment.center,
                            child: SalomonBottomBar(
                              margin: const EdgeInsets.fromLTRB(10, 16, 10, 10),
                              currentIndex: selectedPage,
                              onTap: (index) =>
                                  selectedPageNotifier.value = index,
                              itemPadding: EdgeInsets.symmetric(
                                horizontal: isSmallScreen ? 10 : 18,
                                vertical: isSmallScreen ? 6 : 8,
                              ),
                              items: _items,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
