import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/exercise_provider.dart';

class ExerciseLogForm extends ConsumerStatefulWidget {
  const ExerciseLogForm({super.key});

  @override
  ConsumerState<ExerciseLogForm> createState() => _ExerciseLogFormState();
}

class _ExerciseLogFormState extends ConsumerState<ExerciseLogForm> {
  String? _selectedType;
  int _duration = 45;
  final _notesController = TextEditingController();
  final _customTypeController = TextEditingController();
  bool _showCustomType = false;

  @override
  void dispose() {
    _notesController.dispose();
    _customTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exerciseState = ref.watch(exerciseProvider).valueOrNull;
    if (exerciseState == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Log Activity',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Exercise Type',
                border: OutlineInputBorder(),
              ),
              value: _selectedType,
              items: [
                ...exerciseState.exerciseTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t))),
                const DropdownMenuItem(
                  value: '__custom__',
                  child: Text('+ Add Custom Type'),
                ),
              ],
              onChanged: (v) {
                if (v == '__custom__') {
                  setState(() {
                    _showCustomType = true;
                    _selectedType = null;
                  });
                } else {
                  setState(() {
                    _showCustomType = false;
                    _selectedType = v;
                  });
                }
              },
            ),
            if (_showCustomType) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customTypeController,
                      decoration: const InputDecoration(
                        labelText: 'Custom Type Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: () async {
                      final name = _customTypeController.text.trim();
                      if (name.isNotEmpty) {
                        await ref
                            .read(exerciseProvider.notifier)
                            .addExerciseType(name);
                        setState(() {
                          _selectedType = name;
                          _showCustomType = false;
                          _customTypeController.clear();
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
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
                SizedBox(
                  width: 60,
                  child: Text('$_duration min',
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _selectedType == null
                  ? null
                  : () async {
                      await ref.read(exerciseProvider.notifier).addActivity(
                            exerciseType: _selectedType!,
                            duration: _duration,
                            notes: _notesController.text.isEmpty
                                ? null
                                : _notesController.text,
                          );
                      if (context.mounted) {
                        _notesController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('$_selectedType $_duration min logged!')),
                        );
                      }
                    },
              icon: const Icon(Icons.save),
              label: const Text('Save Activity'),
            ),
          ],
        ),
      ),
    );
  }
}
