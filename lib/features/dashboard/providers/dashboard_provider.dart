import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/section_config.dart';
import '../../exercise/providers/exercise_provider.dart';
import '../../ai_education/providers/ai_education_provider.dart';

class SectionSummary {
  final SectionConfig section;
  final int weeklyCount;
  final int weeklyTargetCount;
  final double weeklyProgress;
  final String progressText;
  final List<bool> weekDots; // Mon-Sun, true if activity logged
  final bool hasActivityToday;

  const SectionSummary({
    required this.section,
    this.weeklyCount = 0,
    this.weeklyTargetCount = 0,
    this.weeklyProgress = 0,
    this.progressText = '0',
    this.weekDots = const [false, false, false, false, false, false, false],
    this.hasActivityToday = false,
  });
}

class DashboardState {
  final List<SectionSummary> summaries;

  const DashboardState({this.summaries = const []});
}

class DashboardNotifier extends AsyncNotifier<DashboardState> {
  @override
  Future<DashboardState> build() async {
    final exerciseState = await ref.watch(exerciseProvider.future);
    final aiState = await ref.watch(aiEducationProvider.future);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = today.subtract(Duration(days: now.weekday - 1));

    List<bool> buildWeekDots(bool Function(DateTime date) hasActivity) {
      return List.generate(7, (i) {
        final day = startOfWeek.add(Duration(days: i));
        return hasActivity(day);
      });
    }

    final summaries = <SectionSummary>[];

    // Exercise
    final exerciseGoal = exerciseState.goals.isNotEmpty ? exerciseState.goals.first : null;
    final exerciseTarget = exerciseGoal?.targetCount ?? 3;
    summaries.add(SectionSummary(
      section: SectionConfig.getByKey('exercise'),
      weeklyCount: exerciseState.weeklySessionCount,
      weeklyTargetCount: exerciseTarget,
      weeklyProgress: exerciseTarget > 0
          ? (exerciseState.weeklySessionCount / exerciseTarget).clamp(0.0, 1.0)
          : 0,
      progressText: '${exerciseState.weeklySessionCount}/$exerciseTarget',
      weekDots: buildWeekDots(exerciseState.hasActivityOnDate),
      hasActivityToday: exerciseState.hasActivityOnDate(today),
    ));

    // AI Education
    final aiGoalHours = aiState.goal?.targetHoursPerWeek ?? 5.0;
    final aiTarget = aiGoalHours.ceil();
    summaries.add(SectionSummary(
      section: SectionConfig.getByKey('ai_education'),
      weeklyCount: aiState.weeklySessionCount,
      weeklyTargetCount: aiTarget,
      weeklyProgress: aiGoalHours > 0
          ? (aiState.weeklyHours / aiGoalHours).clamp(0.0, 1.0)
          : 0,
      progressText: '${aiState.weeklyHours.toStringAsFixed(1)}/${aiGoalHours.toStringAsFixed(0)}h',
      weekDots: buildWeekDots(aiState.hasActivityOnDate),
      hasActivityToday: aiState.hasActivityOnDate(today),
    ));

    // Phase 2 stubs
    for (final key in ['job_hunting', 'travel', 'reading', 'languages', 'learning']) {
      summaries.add(SectionSummary(
        section: SectionConfig.getByKey(key),
        progressText: '-',
      ));
    }

    return DashboardState(summaries: summaries);
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardState>(
        DashboardNotifier.new);
