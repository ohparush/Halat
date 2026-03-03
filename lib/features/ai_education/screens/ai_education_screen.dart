import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/section_config.dart';
import '../providers/ai_education_provider.dart';
import '../widgets/ai_log_form.dart';
import '../widgets/article_list.dart';

class AiEducationScreen extends ConsumerWidget {
  const AiEducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = SectionConfig.getByKey('ai_education');
    final aiAsync = ref.watch(aiEducationProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(section.name),
          backgroundColor: section.color.withValues(alpha: 0.1),
          bottom: TabBar(
            indicatorColor: section.color,
            labelColor: section.color,
            tabs: const [
              Tab(text: 'Sessions'),
              Tab(text: 'Articles'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Sessions tab
            aiAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
              data: (state) {
                return ListView(
                  children: [
                    // Goal summary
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
                                Text('Weekly Goal',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (state.goal != null)
                              Text(
                                'Target: ${state.goal!.displayText}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            Text(
                              'This week: ${state.weeklySessionCount} sessions, ${state.weeklyHours.toStringAsFixed(1)} hours',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: section.color),
                            ),
                            if (state.goal != null)
                              LinearProgressIndicator(
                                value: (state.weeklyHours /
                                        state.goal!.targetHoursPerWeek)
                                    .clamp(0.0, 1.0),
                                backgroundColor:
                                    section.color.withValues(alpha: 0.2),
                                valueColor: AlwaysStoppedAnimation(section.color),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Log form
                    const AiLogForm(),

                    // This week's sessions
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text("This Week's Sessions",
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    if (state.thisWeekActivities.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No sessions this week.',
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
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) {
                              ref
                                  .read(aiEducationProvider.notifier)
                                  .deleteActivity(activity.id);
                            },
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    section.color.withValues(alpha: 0.15),
                                child: Icon(section.icon,
                                    color: section.color, size: 20),
                              ),
                              title: Text(activity.topic),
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

            // Articles tab
            const ArticleList(),
          ],
        ),
      ),
    );
  }
}
