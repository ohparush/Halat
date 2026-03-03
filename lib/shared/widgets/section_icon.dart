import 'package:flutter/material.dart';
import '../../core/constants/section_config.dart';

class SectionIcon extends StatelessWidget {
  final SectionConfig section;
  final double size;

  const SectionIcon({
    super.key,
    required this.section,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: section.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        section.icon,
        color: section.color,
        size: size,
      ),
    );
  }
}
