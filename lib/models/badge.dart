import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'badge.g.dart';

@HiveType(typeId: 1)
class Badge extends HiveObject {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final int colorValue; // Store color as int for Hive

  @HiveField(2)
  final int streakRequired;

  @HiveField(3)
  final String lottieAsset;

  @HiveField(4)
  bool isUnlocked;

  Badge({
    required this.title,
    required Color color,
    required this.streakRequired,
    required this.lottieAsset,
    this.isUnlocked = false,
  }) : colorValue = color.value;

  /// Get Flutter Color from stored int
  Color get color => Color(colorValue);

  /// Unlock the badge
  void unlock() => isUnlocked = true;

  /// Check if badge can be unlocked given a streak
  bool canUnlock(int streak) => streak >= streakRequired;
}
