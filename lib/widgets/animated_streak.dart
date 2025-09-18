import 'package:flutter/material.dart';

class AnimatedStreak extends StatelessWidget {
  final int number;

  const AnimatedStreak({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    Color streakColor;
    if (number >= 30) {
      streakColor = Colors.greenAccent;
    } else if (number >= 15) {
      streakColor = Colors.amberAccent;
    } else {
      streakColor = Colors.white;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, anim) {
        return ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        );
      },
      child: Text(
        "$number",
        key: ValueKey(number),
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: streakColor,
          shadows: [
            Shadow(
              color: streakColor.withOpacity(0.6),
              blurRadius: 12,
              offset: const Offset(0, 0),
            ),
          ],
        ),
      ),
    );
  }
}
