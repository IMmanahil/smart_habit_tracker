import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';

import '../provider/habit_provider.dart';
import '../widgets/habit_card.dart';
import 'add_edit_habit_screen.dart';
import 'reports_screen.dart';
import 'badges_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);
    final habits = provider.habits;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Your Habits",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          _buildAppBarIcon(
            context,
            icon: Icons.bar_chart_rounded,
            tooltip: "Reports",
            screen: const ReportsScreen(),
          ),
          _buildAppBarIcon(
            context,
            icon: Icons.emoji_events_rounded,
            tooltip: "Badges",
            screen: const BadgesScreen(),
          ),
          _buildAppBarIcon(
            context,
            icon: Icons.person_rounded,
            tooltip: "Profile",
            screen: const ProfileScreen(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddEditHabitScreen()),
          );
        },
        label: const Text("Add Habit"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.white.withOpacity(0.15),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 90, 12, 12),
          child: habits.isEmpty
              ? _buildEmptyState(context)
              : ListView.separated(
                  itemCount: habits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    return _GlassContainer(child: HabitCard(habit: habits[i]));
                  },
                ),
        ),
      ),
    );
  }

  /// Custom Icon with blur glass effect
  Widget _buildAppBarIcon(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required Widget screen,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white),
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      ),
    );
  }

  /// Empty state when no habits exist
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            "assets/lotties/empty_list.json",
            width: 220,
            repeat: true,
          ),
          const SizedBox(height: 20),
          const Text(
            "No habits yet",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Tap + to create your first habit 🎯",
            style: TextStyle(fontSize: 15, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

/// Glass effect wrapper for Habit Cards
class _GlassContainer extends StatelessWidget {
  final Widget child;
  const _GlassContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: child,
        ),
      ),
    );
  }
}
