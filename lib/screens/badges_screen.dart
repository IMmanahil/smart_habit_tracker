import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/badge.dart' as myBadge;
import '../provider/habit_provider.dart';
import '../widgets/confetti_modal.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);
    final List<myBadge.Badge> badges = provider.badges;

    final size = MediaQuery.of(context).size;
    final crossAxisCount = size.width < 600 ? 2 : 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Your Badges",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade900,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: badges.isEmpty
            ? const Center(
                child: Text(
                  "No badges yet 😢",
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
              )
            : GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.9,
                ),
                itemCount: badges.length,
                itemBuilder: (_, i) {
                  final badge = badges[i];
                  return GestureDetector(
                    onTap: () {
                      if (badge.isUnlocked) {
                        showDialog(
                          context: context,
                          barrierDismissible: true,
                          builder: (_) => ConfettiModal(
                            badgeTitle: badge.title,
                            badgeLottie: badge.lottieAsset,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Locked! Complete ${badge.streakRequired} days to unlock.",
                            ),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.black87,
                          ),
                        );
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        gradient: badge.isUnlocked
                            ? LinearGradient(
                                colors: [
                                  badge.color.withOpacity(0.95),
                                  badge.color.withOpacity(0.7),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : LinearGradient(
                                colors: [Colors.white10, Colors.white12],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: badge.isUnlocked
                            ? [
                                BoxShadow(
                                  color: badge.color.withOpacity(0.6),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ]
                            : [],
                        border: badge.isUnlocked
                            ? Border.all(color: Colors.white24, width: 1.5)
                            : Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          /// Badge Icon or Lock
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 500),
                            child: badge.isUnlocked
                                ? Image.asset(
                                    badge.lottieAsset,
                                    key: ValueKey(badge.lottieAsset),
                                    width: 80,
                                    height: 80,
                                  )
                                : const Icon(
                                    Icons.lock,
                                    color: Colors.white38,
                                    size: 50,
                                  ),
                          ),
                          const SizedBox(height: 14),

                          /// Badge Title
                          Text(
                            badge.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: badge.isUnlocked
                                  ? Colors.white
                                  : Colors.white38,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              shadows: badge.isUnlocked
                                  ? const [
                                      Shadow(
                                        color: Colors.white24,
                                        blurRadius: 4,
                                        offset: Offset(0, 1),
                                      ),
                                    ]
                                  : [],
                            ),
                          ),
                          const SizedBox(height: 6),

                          /// Required Streak for Locked Badges
                          if (!badge.isUnlocked)
                            Text(
                              "${badge.streakRequired} days required",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white30,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
