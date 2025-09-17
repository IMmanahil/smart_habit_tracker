import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'badge.g.dart';

@HiveType(typeId: 1)
class Badge {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final Color color;

  @HiveField(2)
  final int streakRequired;

  @HiveField(3)
  final String lottieAsset;

  @HiveField(4)
  bool isUnlocked;

  Badge({
    required this.title,
    required this.color,
    required this.streakRequired,
    required this.lottieAsset,
    this.isUnlocked = false,
  });
}
