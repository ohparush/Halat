import 'package:flutter/material.dart';
import '../../../core/constants/section_config.dart';
import '../../../shared/widgets/section_icon.dart';

class JobHuntingScreen extends StatelessWidget {
  const JobHuntingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final section = SectionConfig.getByKey('job_hunting');
    return Scaffold(
      appBar: AppBar(
        title: Text(section.name),
        backgroundColor: section.color.withValues(alpha: 0.1),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SectionIcon(section: section, size: 48),
            const SizedBox(height: 16),
            Text(section.name,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Coming in Phase 2',
                style: TextStyle(
                    color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
            const SizedBox(height: 4),
            Text('Pipeline tracking, interviews, and meetings',
                style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}
