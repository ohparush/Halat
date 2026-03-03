import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ai_education_provider.dart';

class AiLogForm extends ConsumerStatefulWidget {
  const AiLogForm({super.key});

  @override
  ConsumerState<AiLogForm> createState() => _AiLogFormState();
}

class _AiLogFormState extends ConsumerState<AiLogForm> {
  String? _selectedTopic;
  int _duration = 60;
  final _notesController = TextEditingController();
  final _customTopicController = TextEditingController();
  bool _showCustomTopic = false;

  @override
  void dispose() {
    _notesController.dispose();
    _customTopicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiEducationProvider).valueOrNull;
    if (aiState == null) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Log Session',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Topic',
                border: OutlineInputBorder(),
              ),
              value: _selectedTopic,
              items: [
                ...aiState.topics
                    .map((t) => DropdownMenuItem(value: t, child: Text(t))),
                const DropdownMenuItem(
                  value: '__custom__',
                  child: Text('+ Add Custom Topic'),
                ),
              ],
              onChanged: (v) {
                if (v == '__custom__') {
                  setState(() {
                    _showCustomTopic = true;
                    _selectedTopic = null;
                  });
                } else {
                  setState(() {
                    _showCustomTopic = false;
                    _selectedTopic = v;
                  });
                }
              },
            ),
            if (_showCustomTopic) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customTopicController,
                      decoration: const InputDecoration(
                        labelText: 'Custom Topic Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: () async {
                      final name = _customTopicController.text.trim();
                      if (name.isNotEmpty) {
                        await ref
                            .read(aiEducationProvider.notifier)
                            .addTopic(name);
                        setState(() {
                          _selectedTopic = name;
                          _showCustomTopic = false;
                          _customTopicController.clear();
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
                    max: 240,
                    divisions: 47,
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
              onPressed: _selectedTopic == null
                  ? null
                  : () async {
                      await ref.read(aiEducationProvider.notifier).addActivity(
                            topic: _selectedTopic!,
                            duration: _duration,
                            notes: _notesController.text.isEmpty
                                ? null
                                : _notesController.text,
                          );
                      if (context.mounted) {
                        _notesController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  '$_selectedTopic $_duration min logged!')),
                        );
                      }
                    },
              icon: const Icon(Icons.save),
              label: const Text('Save Session'),
            ),
          ],
        ),
      ),
    );
  }
}
