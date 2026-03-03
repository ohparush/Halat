import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/section_config.dart';
import '../providers/settings_provider.dart';
import '../../exercise/models/exercise_goal.dart';
import '../../exercise/providers/exercise_provider.dart';
import '../../ai_education/providers/ai_education_provider.dart';
import '../../../core/services/notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final exerciseAsync = ref.watch(exerciseProvider);
    final aiAsync = ref.watch(aiEducationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (settings) {
          return ListView(
            children: [
              // Goals section
              const _SectionHeader(title: 'Goals'),

              // Exercise goals
              exerciseAsync.whenOrNull(
                    data: (exerciseState) {
                      final section = SectionConfig.getByKey('exercise');
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading:
                              Icon(section.icon, color: section.color),
                          title: const Text('Exercise Goals'),
                          subtitle: exerciseState.goals.isNotEmpty
                              ? Text(exerciseState.goals
                                  .map((g) => g.displayText)
                                  .join(', '))
                              : const Text('No goals set'),
                          trailing: const Icon(Icons.edit),
                          onTap: () =>
                              _showExerciseGoalDialog(context, ref, exerciseState),
                        ),
                      );
                    },
                  ) ??
                  const SizedBox.shrink(),

              // AI Education goals
              aiAsync.whenOrNull(
                    data: (aiState) {
                      final section = SectionConfig.getByKey('ai_education');
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading:
                              Icon(section.icon, color: section.color),
                          title: const Text('AI Education Goals'),
                          subtitle: aiState.goal != null
                              ? Text(aiState.goal!.displayText)
                              : const Text('No goal set'),
                          trailing: const Icon(Icons.edit),
                          onTap: () =>
                              _showAiGoalDialog(context, ref, aiState),
                        ),
                      );
                    },
                  ) ??
                  const SizedBox.shrink(),

              const SizedBox(height: 16),

              // Notifications section
              const _SectionHeader(title: 'Notifications'),
              Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Daily Summary Notification'),
                      subtitle: const Text(
                          'Get reminded to review your day'),
                      value: settings.notificationsEnabled,
                      onChanged: (v) async {
                        await ref
                            .read(settingsProvider.notifier)
                            .setNotificationsEnabled(v);
                        if (v) {
                          await NotificationService.scheduleDailySummary(
                            settings.notificationHour,
                            settings.notificationMinute,
                          );
                        } else {
                          await NotificationService.cancelDailySummary();
                        }
                      },
                    ),
                    if (settings.notificationsEnabled)
                      ListTile(
                        title: const Text('Notification Time'),
                        subtitle: Text(
                          '${settings.notificationHour.toString().padLeft(2, '0')}:${settings.notificationMinute.toString().padLeft(2, '0')}',
                        ),
                        trailing: const Icon(Icons.access_time),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: settings.notificationHour,
                              minute: settings.notificationMinute,
                            ),
                          );
                          if (time != null) {
                            await ref
                                .read(settingsProvider.notifier)
                                .setNotificationTime(time.hour, time.minute);
                            await NotificationService.scheduleDailySummary(
                                time.hour, time.minute);
                          }
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // About section
              const _SectionHeader(title: 'About'),
              Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: const ListTile(
                  title: Text('Halat'),
                  subtitle: Text('Version 1.0.0'),
                  leading: Icon(Icons.info_outline),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  void _showExerciseGoalDialog(
      BuildContext context, WidgetRef ref, ExerciseState exerciseState) {
    int targetCount = exerciseState.goals.isNotEmpty
        ? (exerciseState.goals.first.targetCount ?? 3)
        : 3;
    int targetDuration = exerciseState.goals.isNotEmpty
        ? (exerciseState.goals.first.targetDuration ?? 150)
        : 150;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Exercise Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('Sessions/week: '),
                  Expanded(
                    child: Slider(
                      value: targetCount.toDouble(),
                      min: 1,
                      max: 14,
                      divisions: 13,
                      label: '$targetCount',
                      onChanged: (v) =>
                          setState(() => targetCount = v.round()),
                    ),
                  ),
                  Text('$targetCount'),
                ],
              ),
              Row(
                children: [
                  const Text('Min/week: '),
                  Expanded(
                    child: Slider(
                      value: targetDuration.toDouble(),
                      min: 30,
                      max: 600,
                      divisions: 19,
                      label: '$targetDuration',
                      onChanged: (v) =>
                          setState(() => targetDuration = v.round()),
                    ),
                  ),
                  Text('$targetDuration'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (exerciseState.goals.isNotEmpty) {
                  final updated = exerciseState.goals.first;
                  await ref.read(exerciseProvider.notifier).updateGoal(
                        ExerciseGoal(
                          id: updated.id,
                          targetCount: targetCount,
                          targetDuration: targetDuration,
                        ),
                      );
                } else {
                  await ref.read(exerciseProvider.notifier).addGoal(
                        targetCount: targetCount,
                        targetDuration: targetDuration,
                      );
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAiGoalDialog(
      BuildContext context, WidgetRef ref, AiEducationState aiState) {
    double targetHours = aiState.goal?.targetHoursPerWeek ?? 5.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('AI Education Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('Hours/week: '),
                  Expanded(
                    child: Slider(
                      value: targetHours,
                      min: 1,
                      max: 40,
                      divisions: 39,
                      label: targetHours.toStringAsFixed(0),
                      onChanged: (v) => setState(() => targetHours = v),
                    ),
                  ),
                  Text(targetHours.toStringAsFixed(0)),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await ref
                    .read(aiEducationProvider.notifier)
                    .setGoal(targetHours);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
