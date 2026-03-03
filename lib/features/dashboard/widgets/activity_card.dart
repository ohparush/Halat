import 'package:flutter/material.dart';
import '../../../shared/widgets/section_icon.dart';
import '../providers/dashboard_provider.dart';
import 'progress_ring.dart';
import 'streak_dots.dart';

class ActivityCard extends StatelessWidget {
  final SectionSummary summary;
  final VoidCallback onTap;

  const ActivityCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final section = summary.section;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SectionIcon(section: section),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          section.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const Spacer(),
                        if (summary.hasActivityToday)
                          Icon(Icons.check_circle, color: section.color, size: 18)
                        else if (section.isPhase1)
                          Icon(Icons.radio_button_unchecked,
                              color: Colors.grey.shade400, size: 18),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (section.isPhase1)
                      Row(
                        children: [
                          ProgressRing(
                            progress: summary.weeklyProgress,
                            text: summary.progressText,
                            color: section.color,
                          ),
                          const SizedBox(width: 12),
                          StreakDots(days: summary.weekDots, color: section.color),
                        ],
                      )
                    else
                      Text(
                        'Coming soon',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              if (section.isPhase1)
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
