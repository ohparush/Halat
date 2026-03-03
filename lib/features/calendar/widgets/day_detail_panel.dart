import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/section_config.dart';
import '../../../core/models/trackable_activity.dart';

class DayDetailPanel extends StatelessWidget {
  final DateTime day;
  final Map<String, List<TrackableActivity>> activitiesBySection;

  const DayDetailPanel({
    super.key,
    required this.day,
    required this.activitiesBySection,
  });

  @override
  Widget build(BuildContext context) {
    if (activitiesBySection.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              DateFormat('EEEE, MMMM d').format(day),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'No activities on this day',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            DateFormat('EEEE, MMMM d').format(day),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final entry in activitiesBySection.entries) ...[
          Builder(builder: (context) {
            final section = SectionConfig.getByKey(entry.key);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Icon(section.icon, color: section.color, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        section.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: section.color,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final activity in entry.value)
                  ListTile(
                    dense: true,
                    title: Text(activity.displayTitle),
                    trailing: activity.durationMinutes != null
                        ? Text('${activity.durationMinutes} min')
                        : null,
                  ),
              ],
            );
          }),
        ],
      ],
    );
  }
}
