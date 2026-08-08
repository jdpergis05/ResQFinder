import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:project/data/notifiers.dart';
import 'package:project/views/pages/profile_page.dart';
import 'package:project/views/widget_tree.dart';

class ContactUs extends StatelessWidget {
  const ContactUs({super.key});

  Widget _buildDeveloperCard(BuildContext context, Map<String, String> dev) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: AssetImage(dev['image']!), // ← developer photo
          backgroundColor: Colors.grey[200],
        ),
        title: Text(
          dev['name']!,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dev['role']!, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Iconsax.sms, size: 18, color: Colors.deepPurple),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dev['email']!,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const FaIcon(
                  FontAwesomeIcons.github,
                  size: 18,
                  color: Colors.black,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dev['github']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final developers = [
      {
        'name': 'John Daryl Pergis',
        'role': 'Lead Developer',
        'email': 'johndarylpergis@gmail.com',
        'github': 'https://github.com/johndaryl',
        'image': 'assets/images/1.jpeg',
      },
      {
        'name': 'Ken Cedrick Paril',
        'role': 'UI/UX Designer',
        'email': 'kencedrickparil@gmail.com',
        'github': 'https://github.com/ken',
        'image': 'assets/images/2.jpg',
      },
      {
        'name': 'John Cristoffer Manansala',
        'role': 'IoT & Hardware Engineer',
        'email': 'topi@gmail.com',
        'github': 'https://github.com/topi',
        'image': 'assets/images/3.jpg',
      },
    ];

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
          title: const Text("Contact the Developers"),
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
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "We’d love to hear from you!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "If you have feedback, questions, or collaboration ideas, feel free to contact any of our developers below.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 30),

            ...developers.map((dev) => _buildDeveloperCard(context, dev)),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            Center(
              child: Text(
                "© 2025 ResQFinder Dev Team",
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
