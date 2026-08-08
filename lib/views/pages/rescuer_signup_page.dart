import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:project/views/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RescuerSignupPage extends StatefulWidget {
  const RescuerSignupPage({super.key});

  @override
  State<RescuerSignupPage> createState() => _RescuerSignupPageState();
}

class _RescuerSignupPageState extends State<RescuerSignupPage> {
  final controllerFirstname = TextEditingController();
  final controllerLastname = TextEditingController();
  final controllerSignemail = TextEditingController();
  final controllerSignpw = TextEditingController();
  final controllerAdminkey = TextEditingController();
  final controllerContact = TextEditingController();

  bool isFormValid = false;
  final String adminKey = 'admin123';

  @override
  void initState() {
    super.initState();
    for (var controller in [
      controllerFirstname,
      controllerLastname,
      controllerSignemail,
      controllerSignpw,
      controllerAdminkey,
      controllerContact,
    ]) {
      controller.addListener(validateForm);
    }
  }

  void validateForm() {
    setState(() {
      isFormValid =
          controllerFirstname.text.isNotEmpty &&
          controllerLastname.text.isNotEmpty &&
          controllerSignemail.text.isNotEmpty &&
          controllerSignpw.text.isNotEmpty &&
          controllerAdminkey.text.isNotEmpty &&
          controllerContact.text.isNotEmpty;
    });
  }

  String generateUserId(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rnd = Random();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
      ),
    );
  }

  Future<void> saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = generateUserId(3);

    await prefs.setString('userId', userId);
    await prefs.setString('firstName', controllerFirstname.text);
    await prefs.setString('lastName', controllerLastname.text);
    await prefs.setString('email', controllerSignemail.text);
    await prefs.setString('password', controllerSignpw.text);
    await prefs.setString('contactNumber', '+63${controllerContact.text}');
    await prefs.setString('userType', 'Rescuer');
  }

  @override
  void dispose() {
    controllerFirstname.dispose();
    controllerLastname.dispose();
    controllerSignemail.dispose();
    controllerSignpw.dispose();
    controllerAdminkey.dispose();
    controllerContact.dispose();
    super.dispose();
  }

  Widget _limitedTextField(
    String title,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType? type,
    int? maxLength,
  }) {
    return Focus(
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;
          return TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: type,
            inputFormatters: [
              if (maxLength != null)
                LengthLimitingTextInputFormatter(maxLength),
            ],
            decoration: InputDecoration(
              labelText: hasFocus || controller.text.isNotEmpty ? title : null,
              hintText: hasFocus ? null : title,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25.0),
              ),
              filled: true,
              fillColor: Colors.grey[100],
              prefixIcon: Icon(
                title.contains('Email')
                    ? Icons.email
                    : title.contains('Password')
                    ? Icons.lock
                    : title.contains('Admin')
                    ? Icons.admin_panel_settings
                    : Icons.person,
                color: Colors.redAccent,
              ),
            ),
            onChanged: (_) => setState(() {}),
          );
        },
      ),
    );
  }

  Widget _contactField() {
    return Focus(
      onFocusChange: (_) => setState(() {}),
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;
          final hasText = controllerContact.text.isNotEmpty;

          return TextField(
            controller: controllerContact,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: hasFocus || hasText ? 'Contact Number' : null,
              hintText: hasFocus ? null : 'Contact Number',
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25.0),
              ),
              filled: true,
              fillColor: Colors.grey[100],
              prefixIcon: const Icon(Icons.phone, color: Colors.redAccent),
              prefixText: hasFocus || hasText ? '+63 ' : '',
              prefixStyle: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            onChanged: (_) => setState(() {}),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final widthScreen = MediaQuery.of(context).size.width;
    final isWideScreen = widthScreen > 600;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWideScreen ? widthScreen * 0.2 : 30.0,
                vertical: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    "assets/lotties/signup.json",
                    repeat: false,
                    width: isWideScreen ? 300 : 200,
                  ),
                  const SizedBox(height: 25),
                  _limitedTextField(
                    'First Name',
                    controllerFirstname,
                    maxLength: 20,
                  ),
                  const SizedBox(height: 16),
                  _limitedTextField(
                    'Last Name',
                    controllerLastname,
                    maxLength: 12,
                  ),
                  const SizedBox(height: 16),
                  _contactField(),
                  const SizedBox(height: 16),
                  _limitedTextField(
                    'Email',
                    controllerSignemail,
                    type: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _limitedTextField(
                    'Password',
                    controllerSignpw,
                    obscure: true,
                  ),
                  const SizedBox(height: 16),
                  _limitedTextField(
                    'Admin Key',
                    controllerAdminkey,
                    obscure: true,
                    maxLength: 20,
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: isFormValid
                            ? Colors.redAccent
                            : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: isFormValid
                          ? () async {
                              if (controllerAdminkey.text == adminKey) {
                                await saveUserData();
                                if (!mounted) return;
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginPage(),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Invalid Admin Key"),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            }
                          : null,
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
