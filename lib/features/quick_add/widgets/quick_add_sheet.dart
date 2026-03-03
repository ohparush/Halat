import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/section_config.dart';
import '../../exercise/providers/exercise_provider.dart';
import '../../ai_education/providers/ai_education_provider.dart';

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key});

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  String? _selectedSection;
  String? _selectedType;
  int _duration = 30;

  @override
  Widget build(BuildContext context) {
    final exerciseState = ref.watch(exerciseProvider).valueOrNull;
    final aiState = ref.watch(aiEducationProvider).valueOrNull;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Quick Add',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Smart defaults
              Text('Quick Log', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (exerciseState != null)
                    for (final type in exerciseState.exerciseTypes.take(4))
                      _QuickButton(
                        label: '$type 45min',
                        color: SectionConfig.getByKey('exercise').color,
                        onTap: () async {
                          await ref.read(exerciseProvider.notifier).addActivity(
                                exerciseType: type,
                                duration: 45,
                              );
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$type 45min logged!')),
                            );
                          }
                        },
                      ),
                  if (aiState != null)
                    _QuickButton(
                      label: 'AI Study 60min',
                      color: SectionConfig.getByKey('ai_education').color,
                      onTap: () async {
                        await ref.read(aiEducationProvider.notifier).addActivity(
                              topic: 'General AI',
                              duration: 60,
                            );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('AI Study 60min logged!')),
                          );
                        }
                      },
                    ),
                ],
              ),
              const Divider(height: 32),

              // Custom log
              Text('Custom Log', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Section',
                  border: OutlineInputBorder(),
                ),
                value: _selectedSection,
                items: const [
                  DropdownMenuItem(value: 'exercise', child: Text('Exercise')),
                  DropdownMenuItem(value: 'ai_education', child: Text('AI Education')),
                ],
                onChanged: (v) => setState(() {
                  _selectedSection = v;
                  _selectedType = null;
                }),
              ),
              const SizedBox(height: 12),

              if (_selectedSection == 'exercise' && exerciseState != null)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Exercise Type',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedType,
                  items: exerciseState.exerciseTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                ),

              if (_selectedSection == 'ai_education' && aiState != null)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Topic',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedType,
                  items: aiState.topics
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                ),

              if (_selectedSection != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Duration: '),
                    Expanded(
                      child: Slider(
                        value: _duration.toDouble(),
                        min: 5,
                        max: 180,
                        divisions: 35,
                        label: '$_duration min',
                        onChanged: (v) => setState(() => _duration = v.round()),
                      ),
                    ),
                    Text('$_duration min'),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _selectedType == null
                      ? null
                      : () async {
                          if (_selectedSection == 'exercise') {
                            await ref.read(exerciseProvider.notifier).addActivity(
                                  exerciseType: _selectedType!,
                                  duration: _duration,
                                );
                          } else if (_selectedSection == 'ai_education') {
                            await ref
                                .read(aiEducationProvider.notifier)
                                .addActivity(
                                  topic: _selectedType!,
                                  duration: _duration,
                                );
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      '$_selectedType $_duration min logged!')),
                            );
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      avatar: Icon(Icons.bolt, color: color, size: 18),
      onPressed: onTap,
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }
}
