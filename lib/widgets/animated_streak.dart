import 'package:flutter/material.dart';

class AnimatedStreak extends StatelessWidget {
  final int number;

  const AnimatedStreak({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: Text(
        "$number",
        key: ValueKey(number),
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
