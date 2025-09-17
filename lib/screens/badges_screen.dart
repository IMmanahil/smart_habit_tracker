import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/badge.dart' as myBadge; // Alias to avoid conflict
import '../provider/habit_provider.dart';
import '../widgets/confetti_modal.dart';
import '../utils/constants.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context);

    // Get all badges from provider
    final List<myBadge.Badge> badges = provider.badges;

    return Scaffold(
      appBar: AppBar(title: const Text("Your Badges"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: badges.isEmpty
            ? const Center(
                child: Text(
                  "No badges yet 😢",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1,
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
                          ),
                        );
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: badge.isUnlocked ? badge.color : Colors.white10,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          if (badge.isUnlocked)
                            BoxShadow(
                              color: badge.color.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 6),
                            ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Lottie or Icon
                          SizedBox(
                            width: 80,
                            height: 80,
                            child: badge.isUnlocked
                                ? Image.asset(badge.lottieAsset)
                                : const Icon(
                                    Icons.lock,
                                    color: Colors.white38,
                                    size: 50,
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            badge.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: badge.isUnlocked
                                  ? Colors.white
                                  : Colors.white38,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          if (!badge.isUnlocked)
                            Text(
                              "${badge.streakRequired} days required",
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
