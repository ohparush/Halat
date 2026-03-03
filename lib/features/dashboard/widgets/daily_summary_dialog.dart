import 'package:flutter/material.dart';
import '../providers/dashboard_provider.dart';

class DailySummaryDialog extends StatelessWidget {
  final DashboardState dashboardState;

  const DailySummaryDialog({super.key, required this.dashboardState});

  @override
  Widget build(BuildContext context) {
    final accomplished = dashboardState.summaries
        .where((s) => s.section.isPhase1 && s.hasActivityToday)
        .toList();
    final missed = dashboardState.summaries
        .where((s) => s.section.isPhase1 && !s.hasActivityToday)
        .toList();

    return AlertDialog(
      title: const Text('Daily Summary'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (accomplished.isNotEmpty) ...[
              Text(
                'Accomplished',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.green,
                    ),
              ),
              const SizedBox(height: 8),
              for (final s in accomplished)
                ListTile(
                  dense: true,
                  leading: Icon(s.section.icon, color: s.section.color),
                  title: Text(s.section.name),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
            if (missed.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Not Yet Logged',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.orange,
                    ),
              ),
              const SizedBox(height: 8),
              for (final s in missed)
                ListTile(
                  dense: true,
                  leading: Icon(s.section.icon, color: s.section.color),
                  title: Text(s.section.name),
                  trailing: Icon(Icons.radio_button_unchecked,
                      color: Colors.grey.shade400),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
