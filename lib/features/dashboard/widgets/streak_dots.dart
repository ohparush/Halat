import 'package:flutter/material.dart';

class StreakDots extends StatelessWidget {
  final List<bool> days;
  final Color color;
  final double dotSize;

  const StreakDots({
    super.key,
    required this.days,
    required this.color,
    this.dotSize = 8,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (i) {
        final filled = i < days.length && days[i];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? color : color.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                labels[i],
                style: TextStyle(
                  fontSize: 8,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
