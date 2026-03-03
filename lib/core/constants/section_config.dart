import 'package:flutter/material.dart';

class SectionConfig {
  final String key;
  final String name;
  final Color color;
  final IconData icon;
  final bool isPhase1;

  const SectionConfig({
    required this.key,
    required this.name,
    required this.color,
    required this.icon,
    required this.isPhase1,
  });

  static const List<SectionConfig> sections = [
    SectionConfig(
      key: 'exercise',
      name: 'Exercise',
      color: Colors.green,
      icon: Icons.fitness_center,
      isPhase1: true,
    ),
    SectionConfig(
      key: 'ai_education',
      name: 'AI Education',
      color: Colors.purple,
      icon: Icons.psychology,
      isPhase1: true,
    ),
    SectionConfig(
      key: 'job_hunting',
      name: 'Job Hunting',
      color: Colors.blue,
      icon: Icons.work,
      isPhase1: false,
    ),
    SectionConfig(
      key: 'travel',
      name: 'Travel',
      color: Colors.orange,
      icon: Icons.flight,
      isPhase1: false,
    ),
    SectionConfig(
      key: 'reading',
      name: 'Reading',
      color: Colors.amber,
      icon: Icons.menu_book,
      isPhase1: false,
    ),
    SectionConfig(
      key: 'languages',
      name: 'Languages',
      color: Colors.teal,
      icon: Icons.translate,
      isPhase1: false,
    ),
    SectionConfig(
      key: 'learning',
      name: 'Learning',
      color: Colors.indigo,
      icon: Icons.lightbulb,
      isPhase1: false,
    ),
  ];

  static SectionConfig getByKey(String key) {
    return sections.firstWhere((s) => s.key == key);
  }
}
