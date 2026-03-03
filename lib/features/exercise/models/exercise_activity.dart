import '../../../core/models/trackable_activity.dart';

class ExerciseActivity implements TrackableActivity {
  @override
  final String id;
  @override
  final DateTime date;
  final String exerciseType;
  final int duration;
  final String? notes;

  ExerciseActivity({
    required this.id,
    required this.date,
    required this.exerciseType,
    required this.duration,
    this.notes,
  });

  @override
  String get sectionKey => 'exercise';

  @override
  String get displayTitle => '$exerciseType - ${duration}min';

  @override
  int? get durationMinutes => duration;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'exerciseType': exerciseType,
      'duration': duration,
      'notes': notes,
    };
  }

  factory ExerciseActivity.fromMap(Map<String, dynamic> map) {
    return ExerciseActivity(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      exerciseType: map['exerciseType'] as String,
      duration: map['duration'] as int,
      notes: map['notes'] as String?,
    );
  }
}
