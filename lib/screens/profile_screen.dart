import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = value;
    });
    await prefs.setBool('isDarkMode', value);
    // Optional: notify app to rebuild theme if using Provider or similar
  }

  Future<void> _exportData() async {
    // Placeholder: integrate Hive or Firebase export later
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Export functionality coming soon!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Profile Header
            Row(
              children: const [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: AssetImage("assets/images/avatar.png"),
                ),
                SizedBox(width: 16),
                Text(
                  "Your Name",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            /// Dark Mode Toggle
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.dark_mode, color: Colors.white70),
              title: const Text(
                "Dark Mode",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              trailing: Switch(
                value: isDarkMode,
                onChanged: _toggleDarkMode,
                activeColor: AppColors.accentAqua,
              ),
            ),
            const Divider(color: Colors.white24),

            /// Export Data
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.download, color: Colors.white70),
              title: const Text(
                "Export Data",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              onTap: _exportData,
            ),
            const Divider(color: Colors.white24),

            /// App Info
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline, color: Colors.white70),
              title: const Text(
                "About",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: "Smart Habit Tracker",
                  applicationVersion: "1.0.0",
                  applicationIcon: const Icon(Icons.track_changes_rounded),
                  children: [
                    const Text(
                      "Track your daily habits, earn streaks, unlock badges, and stay motivated!",
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
