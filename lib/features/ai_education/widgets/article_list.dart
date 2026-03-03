import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/ai_article.dart';
import '../providers/ai_education_provider.dart';
import '../screens/article_detail_screen.dart';

class ArticleList extends ConsumerWidget {
  const ArticleList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiEducationProvider).valueOrNull;
    if (aiState == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final articles = aiState.articles;
    if (articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.article, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text('No articles saved yet',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _showAddArticleDialog(context, ref, aiState.topics),
                icon: const Icon(Icons.add),
                label: const Text('Add Article'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('Articles (${articles.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () =>
                    _showAddArticleDialog(context, ref, aiState.topics),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return _ArticleTile(article: article);
            },
          ),
        ),
      ],
    );
  }

  void _showAddArticleDialog(
      BuildContext context, WidgetRef ref, List<String> topics) {
    final urlController = TextEditingController();
    final titleController = TextEditingController();
    final summaryController = TextEditingController();
    String? selectedTopic = topics.isNotEmpty ? topics.first : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Article'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Topic',
                    border: OutlineInputBorder(),
                  ),
                  value: selectedTopic,
                  items: topics
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedTopic = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: summaryController,
                  decoration: const InputDecoration(
                    labelText: 'Summary (optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty &&
                    urlController.text.isNotEmpty &&
                    selectedTopic != null) {
                  await ref.read(aiEducationProvider.notifier).addArticle(
                        url: urlController.text,
                        title: titleController.text,
                        summary: summaryController.text,
                        topic: selectedTopic!,
                      );
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  final AiArticle article;

  const _ArticleTile({required this.article});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.purple.withValues(alpha: 0.15),
        child: const Icon(Icons.article, color: Colors.purple, size: 20),
      ),
      title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Row(
        children: [
          Chip(
            label: Text(article.topic, style: const TextStyle(fontSize: 11)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          const SizedBox(width: 8),
          Text(DateFormat('MMM d').format(article.dateAdded),
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ArticleDetailScreen(articleId: article.id),
          ),
        );
      },
    );
  }
}
