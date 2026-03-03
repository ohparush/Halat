import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/section_config.dart';
import '../providers/exercise_provider.dart';
import '../widgets/exercise_log_form.dart';

class ExerciseScreen extends ConsumerWidget {
  const ExerciseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = SectionConfig.getByKey('exercise');
    final exerciseAsync = ref.watch(exerciseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(section.name),
        backgroundColor: section.color.withValues(alpha: 0.1),
      ),
      body: exerciseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (state) {
          return ListView(
            children: [
              // Goals summary
              if (state.goals.isNotEmpty)
                Card(
                  margin: const EdgeInsets.all(16),
                  color: section.color.withValues(alpha: 0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.flag, color: section.color),
                            const SizedBox(width: 8),
                            Text('Weekly Goals',
                                style: Theme.of(context).textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final goal in state.goals)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                const Icon(Icons.circle, size: 6),
                                const SizedBox(width: 8),
                                Expanded(child: Text(goal.displayText)),
                              ],
                            ),
                          ),
                        const Divider(height: 16),
                        Text(
                          'This week: ${state.weeklySessionCount} sessions, ${state.weeklyDurationMinutes} min',
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: section.color),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  margin: const EdgeInsets.all(16),
                  color: section.color.withValues(alpha: 0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'This week: ${state.weeklySessionCount} sessions, ${state.weeklyDurationMinutes} min',
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: section.color),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Set weekly goals in Settings',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ),

              // Log form
              const ExerciseLogForm(),

              // This week's history
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("This Week's Activity",
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              if (state.thisWeekActivities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No activities this week. Start logging!',
                      style: TextStyle(color: Colors.grey)),
                )
              else
                ...state.thisWeekActivities.map((activity) => Dismissible(
                      key: Key(activity.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        ref.read(exerciseProvider.notifier).deleteActivity(activity.id);
                      },
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: section.color.withValues(alpha: 0.15),
                          child: Icon(section.icon, color: section.color, size: 20),
                        ),
                        title: Text(activity.exerciseType),
                        subtitle: Text(
                            '${activity.duration} min${activity.notes != null ? ' - ${activity.notes}' : ''}'),
                        trailing: Text(
                          DateFormat('E, MMM d').format(activity.date),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
