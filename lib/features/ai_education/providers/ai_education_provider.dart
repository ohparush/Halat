import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/database_service.dart';
import '../models/ai_education_activity.dart';
import '../models/ai_article.dart';
import '../models/ai_education_goal.dart';

class AiEducationState {
  final List<AiEducationActivity> activities;
  final List<AiArticle> articles;
  final AiEducationGoal? goal;
  final List<String> topics;

  const AiEducationState({
    this.activities = const [],
    this.articles = const [],
    this.goal,
    this.topics = const [],
  });

  AiEducationState copyWith({
    List<AiEducationActivity>? activities,
    List<AiArticle>? articles,
    AiEducationGoal? goal,
    List<String>? topics,
  }) {
    return AiEducationState(
      activities: activities ?? this.activities,
      articles: articles ?? this.articles,
      goal: goal ?? this.goal,
      topics: topics ?? this.topics,
    );
  }

  List<AiEducationActivity> get thisWeekActivities {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return activities.where((a) => a.date.isAfter(start) || a.date.isAtSameMomentAs(start)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  int get weeklySessionCount => thisWeekActivities.length;

  double get weeklyHours =>
      thisWeekActivities.fold(0, (sum, a) => sum + a.duration) / 60.0;

  List<AiEducationActivity> activitiesForDate(DateTime date) {
    return activities
        .where((a) =>
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .toList();
  }

  bool hasActivityOnDate(DateTime date) => activitiesForDate(date).isNotEmpty;
}

class AiEducationNotifier extends AsyncNotifier<AiEducationState> {
  @override
  Future<AiEducationState> build() async {
    final db = await ref.watch(databaseProvider.future);
    final activityMaps =
        await db.query('ai_education_activities', orderBy: 'date DESC');
    final articleMaps = await db.query('ai_articles', orderBy: 'dateAdded DESC');
    final goalMaps = await db.query('ai_education_goals');
    final topicMaps = await db.query('ai_topics');

    return AiEducationState(
      activities:
          activityMaps.map((m) => AiEducationActivity.fromMap(m)).toList(),
      articles: articleMaps.map((m) => AiArticle.fromMap(m)).toList(),
      goal: goalMaps.isNotEmpty ? AiEducationGoal.fromMap(goalMaps.first) : null,
      topics: topicMaps.map((m) => m['name'] as String).toList(),
    );
  }

  Future<void> addActivity({
    required String topic,
    required int duration,
    String? notes,
    DateTime? date,
  }) async {
    final db = await ref.read(databaseProvider.future);
    final activity = AiEducationActivity(
      id: const Uuid().v4(),
      date: date ?? DateTime.now(),
      topic: topic,
      duration: duration,
      notes: notes,
    );
    await db.insert('ai_education_activities', activity.toMap());
    ref.invalidateSelf();
  }

  Future<void> deleteActivity(String id) async {
    final db = await ref.read(databaseProvider.future);
    await db.delete('ai_education_activities', where: 'id = ?', whereArgs: [id]);
    ref.invalidateSelf();
  }

  Future<void> addArticle({
    required String url,
    required String title,
    String summary = '',
    String? personalNotes,
    required String topic,
  }) async {
    final db = await ref.read(databaseProvider.future);
    final article = AiArticle(
      id: const Uuid().v4(),
      url: url,
      title: title,
      summary: summary,
      personalNotes: personalNotes,
      dateAdded: DateTime.now(),
      topic: topic,
    );
    await db.insert('ai_articles', article.toMap());
    ref.invalidateSelf();
  }

  Future<void> updateArticle(AiArticle article) async {
    final db = await ref.read(databaseProvider.future);
    await db.update(
      'ai_articles',
      article.toMap(),
      where: 'id = ?',
      whereArgs: [article.id],
    );
    ref.invalidateSelf();
  }

  Future<void> deleteArticle(String id) async {
    final db = await ref.read(databaseProvider.future);
    await db.delete('ai_articles', where: 'id = ?', whereArgs: [id]);
    ref.invalidateSelf();
  }

  Future<void> setGoal(double targetHoursPerWeek) async {
    final db = await ref.read(databaseProvider.future);
    final currentState = state.valueOrNull;
    if (currentState?.goal != null) {
      await db.update(
        'ai_education_goals',
        {'targetHoursPerWeek': targetHoursPerWeek},
        where: 'id = ?',
        whereArgs: [currentState!.goal!.id],
      );
    } else {
      final goal = AiEducationGoal(
        id: const Uuid().v4(),
        targetHoursPerWeek: targetHoursPerWeek,
      );
      await db.insert('ai_education_goals', goal.toMap());
    }
    ref.invalidateSelf();
  }

  Future<void> addTopic(String name) async {
    final db = await ref.read(databaseProvider.future);
    await db.insert('ai_topics', {'name': name});
    ref.invalidateSelf();
  }
}

final aiEducationProvider =
    AsyncNotifierProvider<AiEducationNotifier, AiEducationState>(
        AiEducationNotifier.new);
