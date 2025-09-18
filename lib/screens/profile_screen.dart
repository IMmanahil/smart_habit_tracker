import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isDarkMode = false;
  User? _user;

  @override
  void initState() {
    super.initState();
    _loadTheme();
    _loadCurrentUser();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  void _loadCurrentUser() {
    _user = FirebaseAuth.instance.currentUser;
    setState(() {});
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => isDarkMode = value);
    await prefs.setBool('isDarkMode', value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? "Dark Mode Enabled" : "Dark Mode Disabled"),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primaryPurple,
      ),
    );
  }

  Future<void> _exportData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Export functionality coming soon!")),
    );
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Signed out successfully")));
    Navigator.pushReplacementNamed(
      context,
      '/login',
    ); // Make sure you have a login route
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Profile Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryPurple.withOpacity(0.85),
                    AppColors.accentAqua.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryPurple.withOpacity(0.5),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundImage: const AssetImage(
                      "assets/images/avatar.png",
                    ),
                    backgroundColor: Colors.white12,
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _user?.displayName ?? "Guest User",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black38,
                              blurRadius: 5,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _user?.email ?? "No email",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            /// Dark Mode Toggle
            _buildFuturisticTile(
              icon: Icons.dark_mode,
              title: "Dark Mode",
              trailingWidget: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Switch(
                  key: ValueKey(isDarkMode),
                  value: isDarkMode,
                  onChanged: _toggleDarkMode,
                  activeColor: AppColors.accentAqua,
                  inactiveThumbColor: AppColors.primaryPurple,
                  inactiveTrackColor: Colors.white12,
                ),
              ),
            ),

            /// Export Data
            _buildFuturisticTile(
              icon: Icons.download,
              title: "Export Data",
              onTap: _exportData,
            ),

            /// About
            _buildFuturisticTile(
              icon: Icons.info_outline,
              title: "About",
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: "Smart Habit Tracker",
                  applicationVersion: "1.0.0",
                  applicationIcon: const Icon(
                    Icons.track_changes_rounded,
                    color: AppColors.accentAqua,
                  ),
                  children: const [
                    Text(
                      "Track your daily habits, earn streaks, unlock badges, and stay motivated!",
                    ),
                  ],
                );
              },
            ),

            /// Sign Out
            _buildFuturisticTile(
              icon: Icons.logout,
              title: "Sign Out",
              onTap: _signOut,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuturisticTile({
    required IconData icon,
    required String title,
    Widget? trailingWidget,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.white10, Colors.white12],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.white24.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
            if (trailingWidget != null) trailingWidget,
          ],
        ),
      ),
    );
  }
}
