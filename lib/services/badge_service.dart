import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/badge.dart' as myBadge; // Alias to avoid conflict

class BadgeService {
  /// Returns all badges for given habits
  List<myBadge.Badge> allBadges(List<Habit> habits) {
    return [
      myBadge.Badge(
        title: "3-Day Streak",
        color: Colors.orange,
        streakRequired: 3,
        lottieAsset: "assets/lotties/badge_3days.json",
        isUnlocked: habits.any((h) => h.currentStreak >= 3),
      ),
      myBadge.Badge(
        title: "7-Day Streak",
        color: Colors.yellow,
        streakRequired: 7,
        lottieAsset: "assets/lotties/badge_7days.json",
        isUnlocked: habits.any((h) => h.currentStreak >= 7),
      ),
      // Add more badges as needed
    ];
  }

  /// Check and unlock badges for a specific habit
  List<myBadge.Badge> checkAndUnlock(Habit habit) {
    final unlocked = <myBadge.Badge>[];

    if (habit.currentStreak >= 3) {
      unlocked.add(
        myBadge.Badge(
          title: "3-Day Streak",
          color: Colors.orange,
          streakRequired: 3,
          lottieAsset: "assets/lotties/badge_3days.json",
          isUnlocked: true,
        ),
      );
    }

    if (habit.currentStreak >= 7) {
      unlocked.add(
        myBadge.Badge(
          title: "7-Day Streak",
          color: Colors.yellow,
          streakRequired: 7,
          lottieAsset: "assets/lotties/badge_7days.json",
          isUnlocked: true,
        ),
      );
    }

    return unlocked;
  }
}
