import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/section_config.dart';
import '../../../shared/widgets/section_icon.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../exercise/screens/exercise_screen.dart';
import '../../ai_education/screens/ai_education_screen.dart';
import '../../job_hunting/screens/job_hunting_screen.dart';
import '../../travel/screens/travel_screen.dart';
import '../../reading/screens/reading_screen.dart';
import '../../languages/screens/languages_screen.dart';
import '../../learning/screens/learning_screen.dart';

class SectionsListScreen extends ConsumerWidget {
  const SectionsListScreen({super.key});

  void _navigateToSection(BuildContext context, String key) {
    Widget screen;
    switch (key) {
      case 'exercise':
        screen = const ExerciseScreen();
        break;
      case 'ai_education':
        screen = const AiEducationScreen();
        break;
      case 'job_hunting':
        screen = const JobHuntingScreen();
        break;
      case 'travel':
        screen = const TravelScreen();
        break;
      case 'reading':
        screen = const ReadingScreen();
        break;
      case 'languages':
        screen = const LanguagesScreen();
        break;
      case 'learning':
        screen = const LearningScreen();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sections')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: SectionConfig.sections.length,
        itemBuilder: (context, index) {
          final section = SectionConfig.sections[index];
          final summary = dashboardAsync.whenOrNull(
            data: (state) => state.summaries
                .where((s) => s.section.key == section.key)
                .firstOrNull,
          );

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: SectionIcon(section: section),
              title: Text(section.name),
              subtitle: Text(
                section.isPhase1
                    ? (summary?.progressText ?? 'Loading...')
                    : 'Coming Soon',
                style: TextStyle(
                  color:
                      section.isPhase1 ? section.color : Colors.grey.shade500,
                  fontStyle:
                      section.isPhase1 ? FontStyle.normal : FontStyle.italic,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: section.isPhase1 ? null : Colors.grey.shade400,
              ),
              onTap: () => _navigateToSection(context, section.key),
            ),
          );
        },
      ),
    );
  }
}
