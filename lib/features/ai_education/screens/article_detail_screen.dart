import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/ai_education_provider.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final String articleId;

  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  ConsumerState<ArticleDetailScreen> createState() =>
      _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _urlController;
  late TextEditingController _summaryController;
  late TextEditingController _notesController;
  bool _isEditing = false;
  bool _initialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _summaryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initControllers() {
    if (_initialized) return;
    final state = ref.read(aiEducationProvider).valueOrNull;
    if (state == null) return;
    final article = state.articles.where((a) => a.id == widget.articleId).firstOrNull;
    if (article == null) return;
    _titleController = TextEditingController(text: article.title);
    _urlController = TextEditingController(text: article.url);
    _summaryController = TextEditingController(text: article.summary);
    _notesController = TextEditingController(text: article.personalNotes ?? '');
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final aiAsync = ref.watch(aiEducationProvider);

    return aiAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (state) {
        final article =
            state.articles.where((a) => a.id == widget.articleId).firstOrNull;
        if (article == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Article not found')),
          );
        }

        _initControllers();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Article Detail'),
            actions: [
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.save),
                  onPressed: () async {
                    final updated = article.copyWith(
                      title: _titleController.text,
                      url: _urlController.text,
                      summary: _summaryController.text,
                      personalNotes: _notesController.text,
                    );
                    await ref
                        .read(aiEducationProvider.notifier)
                        .updateArticle(updated);
                    setState(() => _isEditing = false);
                  },
                )
              else
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => setState(() => _isEditing = true),
                ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Article'),
                      content: const Text('Are you sure?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await ref
                        .read(aiEducationProvider.notifier)
                        .deleteArticle(widget.articleId);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_isEditing) ...[
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _summaryController,
                  decoration: const InputDecoration(
                    labelText: 'Summary',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Personal Notes',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
              ] else ...[
                Text(article.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Chip(label: Text(article.topic)),
                    const SizedBox(width: 8),
                    Text(DateFormat('MMM d, yyyy').format(article.dateAdded),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 12),
                if (article.url.isNotEmpty) ...[
                  Text('URL', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(article.url,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 16),
                ],
                if (article.summary.isNotEmpty) ...[
                  Text('Summary',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(article.summary),
                  const SizedBox(height: 16),
                ],
                Text('Personal Notes',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(article.personalNotes?.isNotEmpty == true
                    ? article.personalNotes!
                    : 'No notes yet. Tap edit to add.'),
              ],
            ],
          ),
        );
      },
    );
  }
}
