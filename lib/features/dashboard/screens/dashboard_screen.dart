import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/daily_summary_dialog.dart';
import '../../quick_add/widgets/quick_add_sheet.dart';
import '../../exercise/screens/exercise_screen.dart';
import '../../ai_education/screens/ai_education_screen.dart';
import '../../job_hunting/screens/job_hunting_screen.dart';
import '../../travel/screens/travel_screen.dart';
import '../../reading/screens/reading_screen.dart';
import '../../languages/screens/languages_screen.dart';
import '../../learning/screens/learning_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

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
      appBar: AppBar(
        title: const Text('Halat'),
        actions: [
          dashboardAsync.whenOrNull(
                data: (state) => IconButton(
                  icon: const Icon(Icons.summarize),
                  tooltip: 'Daily Summary',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => DailySummaryDialog(dashboardState: state),
                    );
                  },
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (state) {
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: state.summaries.length,
            itemBuilder: (context, index) {
              final summary = state.summaries[index];
              return ActivityCard(
                summary: summary,
                onTap: () => _navigateToSection(context, summary.section.key),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => const QuickAddSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
