import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:project/data/notifiers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RequestAssistantPage extends StatefulWidget {
  const RequestAssistantPage({super.key});

  @override
  State<RequestAssistantPage> createState() => _RequestAssistantPageState();
}

class _RequestAssistantPageState extends State<RequestAssistantPage> {
  String? _userType;

  @override
  void initState() {
    super.initState();
    _loadUserType();
    _setDefaultRescuer();
  }

  Future<void> _loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userType = prefs.getString('userType') ?? 'Invalid User Type';
    });
  }

  Future<void> _setDefaultRescuer() async {
    final prefs = await SharedPreferences.getInstance();
    final savedType = prefs.getInt('helpType');

    // ✅ Set default to Rescuer (value = 4) if nothing is stored
    if (savedType == null) {
      await prefs.setInt('helpType', 4);
      await prefs.setString('helpLabel', 'Rescuer');
      helpTypeNotifier.value = 4;
    } else {
      helpTypeNotifier.value = savedType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWideScreen = size.width > 600;

    // Show loading indicator while fetching userType
    if (_userType == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 🚫 Restrict Rescuers from accessing this page
    if (_userType == 'Rescuer') {
      return Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.redAccent,
          toolbarHeight: isWideScreen ? 100 : 80,
          title: Text(
            'Request Assistance',
            style: TextStyle(
              fontSize: isWideScreen ? 26 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          elevation: 2,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset("assets/lotties/locked.json"),
              const SizedBox(height: 20),
              Text(
                'Access Restricted',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rescuers cannot request assistance.',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Normal access for other users
    final helpOptions = [
      {
        'icon': Icons.local_police,
        'label': 'Police',
        'value': 1,
        'color': Colors.blue,
      },
      {
        'icon': Icons.local_hospital,
        'label': 'Ambulance',
        'value': 2,
        'color': Colors.redAccent,
      },
      {
        'icon': Icons.fire_truck,
        'label': 'Firefighter',
        'value': 3,
        'color': Colors.orange,
      },
      {
        'icon': Icons.volunteer_activism,
        'label': 'Rescuer',
        'value': 4,
        'color': Colors.green,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        toolbarHeight: isWideScreen ? 100 : 80,
        title: Text(
          'Request Assistance',
          style: TextStyle(
            fontSize: isWideScreen ? 26 : 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isWideScreen ? size.width * 0.15 : 16,
          vertical: 20,
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: helpTypeNotifier,
          builder: (context, selectedValue, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = 2;
                double childAspectRatio = 1;
                if (constraints.maxWidth > 900) {
                  crossAxisCount = 4;
                  childAspectRatio = 1.1;
                } else if (constraints.maxWidth > 600) {
                  crossAxisCount = 3;
                  childAspectRatio = 1;
                }

                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: helpOptions.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemBuilder: (context, index) {
                    final option = helpOptions[index];
                    final isSelected = selectedValue == option['value'];

                    return GestureDetector(
                      onTap: () async {
                        helpTypeNotifier.value = option['value'] as int;

                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setInt('helpType', option['value'] as int);
                        await prefs.setString(
                          'helpLabel',
                          option['label'] as String,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${option['label']} selected'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (option['color'] as Color).withOpacity(0.2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected
                                ? option['color'] as Color
                                : Colors.grey[300]!,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                            if (isSelected)
                              BoxShadow(
                                color: (option['color'] as Color).withOpacity(
                                  0.3,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? option['color'] as Color
                                    : Colors.grey[200],
                              ),
                              padding: EdgeInsets.all(isWideScreen ? 24 : 16),
                              child: Icon(
                                option['icon'] as IconData,
                                size: isWideScreen ? 60 : 48,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              option['label'] as String,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isWideScreen ? 20 : 16,
                                color: isSelected
                                    ? option['color'] as Color
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
