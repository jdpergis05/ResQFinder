import 'package:flutter/material.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/welcome_page.dart';
import 'package:project/views/widget_tree.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  // Load saved theme (default to false = light)
  final bool savedIsDark = prefs.getBool('isDarkMode') ?? false;
  isDarkModeNotifier.value = savedIsDark;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.grey,
              brightness: isDarkMode ? Brightness.dark : Brightness.light,
            ),
          ),
          home: isLoggedIn ? const WidgetTree() : const WelcomePage(),
        );
      },
    );
  }
}
