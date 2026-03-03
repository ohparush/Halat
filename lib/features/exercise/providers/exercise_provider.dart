import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/database_service.dart';
import '../models/exercise_activity.dart';
import '../models/exercise_goal.dart';

class ExerciseState {
  final List<ExerciseActivity> activities;
  final List<ExerciseGoal> goals;
  final List<String> exerciseTypes;

  const ExerciseState({
    this.activities = const [],
    this.goals = const [],
    this.exerciseTypes = const [],
  });

  ExerciseState copyWith({
    List<ExerciseActivity>? activities,
    List<ExerciseGoal>? goals,
    List<String>? exerciseTypes,
  }) {
    return ExerciseState(
      activities: activities ?? this.activities,
      goals: goals ?? this.goals,
      exerciseTypes: exerciseTypes ?? this.exerciseTypes,
    );
  }

  List<ExerciseActivity> get thisWeekActivities {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return activities.where((a) => a.date.isAfter(start) || a.date.isAtSameMomentAs(start)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  int get weeklySessionCount => thisWeekActivities.length;

  int get weeklyDurationMinutes =>
      thisWeekActivities.fold(0, (sum, a) => sum + a.duration);

  List<ExerciseActivity> activitiesForDate(DateTime date) {
    return activities
        .where((a) =>
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .toList();
  }

  bool hasActivityOnDate(DateTime date) => activitiesForDate(date).isNotEmpty;
}

class ExerciseNotifier extends AsyncNotifier<ExerciseState> {
  @override
  Future<ExerciseState> build() async {
    final db = await ref.watch(databaseProvider.future);
    final activityMaps = await db.query('exercise_activities', orderBy: 'date DESC');
    final goalMaps = await db.query('exercise_goals');
    final typeMaps = await db.query('exercise_types');

    return ExerciseState(
      activities: activityMaps.map((m) => ExerciseActivity.fromMap(m)).toList(),
      goals: goalMaps.map((m) => ExerciseGoal.fromMap(m)).toList(),
      exerciseTypes: typeMaps.map((m) => m['name'] as String).toList(),
    );
  }

  Future<void> addActivity({
    required String exerciseType,
    required int duration,
    String? notes,
    DateTime? date,
  }) async {
    final db = await ref.read(databaseProvider.future);
    final activity = ExerciseActivity(
      id: const Uuid().v4(),
      date: date ?? DateTime.now(),
      exerciseType: exerciseType,
      duration: duration,
      notes: notes,
    );
    await db.insert('exercise_activities', activity.toMap());
    ref.invalidateSelf();
  }

  Future<void> deleteActivity(String id) async {
    final db = await ref.read(databaseProvider.future);
    await db.delete('exercise_activities', where: 'id = ?', whereArgs: [id]);
    ref.invalidateSelf();
  }

  Future<void> addGoal({
    String? exerciseType,
    int? targetCount,
    int? targetDuration,
  }) async {
    final db = await ref.read(databaseProvider.future);
    final goal = ExerciseGoal(
      id: const Uuid().v4(),
      exerciseType: exerciseType,
      targetCount: targetCount,
      targetDuration: targetDuration,
    );
    await db.insert('exercise_goals', goal.toMap());
    ref.invalidateSelf();
  }

  Future<void> updateGoal(ExerciseGoal goal) async {
    final db = await ref.read(databaseProvider.future);
    await db.update(
      'exercise_goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
    ref.invalidateSelf();
  }

  Future<void> deleteGoal(String id) async {
    final db = await ref.read(databaseProvider.future);
    await db.delete('exercise_goals', where: 'id = ?', whereArgs: [id]);
    ref.invalidateSelf();
  }

  Future<void> addExerciseType(String name) async {
    final db = await ref.read(databaseProvider.future);
    await db.insert('exercise_types', {'name': name});
    ref.invalidateSelf();
  }
}

final exerciseProvider =
    AsyncNotifierProvider<ExerciseNotifier, ExerciseState>(ExerciseNotifier.new);
