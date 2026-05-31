import 'package:flutter/material.dart';

class EvaluationBar extends StatelessWidget {
  final double evaluation;

  const EvaluationBar({super.key, required this.evaluation});

  @override
  Widget build(BuildContext context) {
    double normalized = (evaluation + 10) / 20;
    normalized = normalized.clamp(0.0, 1.0);

    return Container(
      width: 30,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: normalized),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return FractionallySizedBox(
                heightFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white,
                        Colors.white.withValues(alpha: 0.8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.2),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                ),
              );
            },
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: evaluation),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              final normalizedVal = (value + 10) / 20;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    value.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: normalizedVal > 0.5 ? const Color(0xFF0A241A) : Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );

  }
}
