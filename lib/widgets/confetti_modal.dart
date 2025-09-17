import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ConfettiModal extends StatelessWidget {
  final String badgeTitle;
  final String badgeLottie; // Lottie JSON path for badge animation
  final VoidCallback? onClose;

  const ConfettiModal({
    super.key,
    required this.badgeTitle,
    required this.badgeLottie,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.6),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937), // dark card background
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Confetti Lottie
              Lottie.asset(
                "assets/lotties/confetti.json",
                width: 200,
                height: 200,
                repeat: false,
              ),

              const SizedBox(height: 20),

              /// Badge animation / icon
              Lottie.asset(badgeLottie, width: 100, height: 100, repeat: false),

              const SizedBox(height: 16),

              /// Badge title
              Text(
                badgeTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              /// Close button
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  if (onClose != null) onClose!();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 32,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Awesome!",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
