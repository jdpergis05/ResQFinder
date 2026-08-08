import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/help/contact_us.dart';
import 'package:project/views/pages/help/privacy_policy.dart';
import 'package:project/views/pages/help/tutorial.dart';
import 'package:project/views/pages/settings/edit_profile.dart';
import 'package:project/views/pages/settings/language.dart';
import 'package:project/views/pages/welcome_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? firstName;
  String? lastName;
  String? contNum;
  String? email;
  String? userId;
  String? address;
  String? usertype;
  bool isSwitched = true;

  late double screenWidth;
  late double screenHeight;

  double scale(double size) => size * (screenWidth / 400).clamp(0.85, 1.3);

  @override
  void initState() {
    super.initState();
    isSwitched = isDarkModeNotifier.value;
    loadUserData();
    if (selectedPageNotifier.value != 3) {
      selectedPageNotifier.value = 3;
    }
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      firstName = prefs.getString('firstName') ?? 'Unknown';
      lastName = prefs.getString('lastName') ?? 'User';
      address = prefs.getString('address') ?? 'No Address';
      contNum = prefs.getString('contactNumber') ?? 'N/A';
      email = prefs.getString('email') ?? 'No email';
      userId = prefs.getString('userId') ?? 'N/A';
      usertype = prefs.getString('userType') ?? 'Invalid User Type';
    });
  }

  Future<void> saveTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }

  Widget selectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(top: scale(8), bottom: scale(4)),
        child: Text(
          text,
          style: TextStyle(fontSize: scale(16), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget infoTile(String title, String value) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: scale(12), horizontal: scale(6)),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              title,
              style: TextStyle(
                fontSize: scale(14),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: scale(14), color: Colors.grey[700]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget settingTile(IconData icon, String title, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(scale(50)),
      splashColor: Colors.black26,
      highlightColor: Colors.transparent,
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale(2)),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(scale(40)),
          ),
          leading: Icon(icon, size: scale(22)),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: scale(15)),
          ),
          trailing: Icon(Icons.arrow_forward_ios, size: scale(14)),
        ),
      ),
    );
  }

  Widget changeTheme() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale(2)),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(scale(40)),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0),
        child: InkWell(
          borderRadius: BorderRadius.circular(scale(40)),
          onTap: () async {
            final newMode = !isDarkModeNotifier.value;
            isDarkModeNotifier.value = newMode;
            await saveTheme(newMode);
          },
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(scale(40)),
            ),
            leading: ValueListenableBuilder<bool>(
              valueListenable: isDarkModeNotifier,
              builder: (context, isDarkMode, child) {
                return Icon(
                  isDarkMode ? Iconsax.moon : Iconsax.sun_1,
                  color: isDarkMode ? Colors.deepPurple : Colors.amber,
                  size: scale(24),
                );
              },
            ),
            title: Text(
              "Change Theme",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: scale(15),
              ),
            ),
            trailing: Transform.scale(
              scale: 0.9,
              child: ValueListenableBuilder<bool>(
                valueListenable: isDarkModeNotifier,
                builder: (context, isDarkMode, child) {
                  return Switch(
                    value: isDarkMode,
                    onChanged: (bool value) async {
                      setState(() {
                        isDarkModeNotifier.value = value;
                      });
                      await saveTheme(value);
                    },
                    thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Icon(Iconsax.moon, color: Colors.white);
                      }
                      return const Icon(Iconsax.sun_1, color: Colors.amber);
                    }),
                    activeTrackColor: Colors.deepPurpleAccent.withOpacity(0.4),
                    inactiveTrackColor: Colors.grey.withOpacity(0.3),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    selectedPageNotifier.value = 0;

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const WelcomePage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: const BackButton(color: Colors.transparent),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: scale(16)),
        child: Column(
          children: [
            SizedBox(height: scale(10)),
            CircleAvatar(
              radius: scale(60),
              backgroundImage: (usertype == 'User')
                  ? const AssetImage('assets/icons/user.png')
                  : (usertype == 'Rescuer')
                  ? const AssetImage('assets/icons/rescuer.png')
                  : null,
            ),
            SizedBox(height: scale(12)),
            Text(
              '${firstName ?? ''} ${lastName ?? ''}',
              style: TextStyle(
                fontSize: scale(24),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: scale(50)),
            selectionLabel('Account'),

            // Show Address only if usertype is NOT Rescuer
            if (usertype != 'Rescuer') infoTile('Address', address ?? ''),

            infoTile('Phone Number', contNum ?? ''),
            infoTile('Email', email ?? ''),
            infoTile('User ID', userId ?? ''),
            infoTile('User Type', usertype ?? ''),

            SizedBox(height: scale(20)),
            selectionLabel('Settings'),
            settingTile(
              Iconsax.profile_circle5,
              'Edit Profile',
              const EditProfile(),
            ),
            settingTile(Iconsax.language_square5, 'Language', const Language()),
            changeTheme(),
            selectionLabel('Help'),
            settingTile(Iconsax.info_circle5, 'Tutorial', const Tutorial()),
            settingTile(Iconsax.call5, 'Contact Us', const ContactUs()),
            settingTile(
              Iconsax.lock_15,
              'Privacy Policy',
              const PrivacyPolicy(),
            ),
            SizedBox(height: scale(30)),
            ElevatedButton.icon(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode
                    ? Colors.redAccent.shade200
                    : Colors.redAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: scale(32),
                  vertical: scale(14),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(scale(50)),
                ),
                elevation: 6,
              ),
              icon: Icon(Iconsax.logout, size: scale(22)),
              label: Text(
                'Logout',
                style: TextStyle(
                  fontSize: scale(16),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: scale(40)),
          ],
        ),
      ),
    );
  }
}
