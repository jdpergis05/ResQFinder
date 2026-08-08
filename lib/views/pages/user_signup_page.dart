import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:project/views/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final controllerFirstname = TextEditingController();
  final controllerLastname = TextEditingController();
  final controllerContNum = TextEditingController();
  final controllerSignemail = TextEditingController();
  final controllerSignpw = TextEditingController();
  final controllerAddress = TextEditingController();

  bool isFormValid = false;

  final List<String> addressChoices = [
    'Manila',
    'Cebu',
    'Davao',
    'Baguio',
    'Iloilo',
  ];

  @override
  void initState() {
    super.initState();
    for (var controller in [
      controllerFirstname,
      controllerLastname,
      controllerContNum,
      controllerSignemail,
      controllerSignpw,
    ]) {
      controller.addListener(validateForm);
    }
  }

  void validateForm() {
    setState(() {
      isFormValid =
          controllerFirstname.text.isNotEmpty &&
          controllerLastname.text.isNotEmpty &&
          controllerContNum.text.isNotEmpty &&
          controllerSignemail.text.isNotEmpty &&
          controllerSignpw.text.isNotEmpty &&
          controllerAddress.text.isNotEmpty;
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
    await prefs.setString('address', controllerAddress.text);
    await prefs.setString('contactNumber', '+63${controllerContNum.text}');
    await prefs.setString('email', controllerSignemail.text);
    await prefs.setString('password', controllerSignpw.text);
    await prefs.setString('userType', 'User');
  }

  @override
  void dispose() {
    controllerFirstname.dispose();
    controllerLastname.dispose();
    controllerSignemail.dispose();
    controllerSignpw.dispose();
    controllerContNum.dispose();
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
          final hasText = controllerContNum.text.isNotEmpty;

          return TextField(
            controller: controllerContNum,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10), // Limit to 10 digits only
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
                  _limitedTextField(
                    'Address',
                    controllerAddress,
                    maxLength: 12,
                  ),
                  const SizedBox(height: 5),
                  const Padding(
                    padding: EdgeInsets.only(left: 12),
                    child: Text(
                      'House no. or blk and lot (ex. blk 12 lot 3, No. 5)',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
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
                              await saveUserData();
                              if (!mounted) return;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginPage(),
                                ),
                              );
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
