import '../../../core/models/trackable_activity.dart';

class AiEducationActivity implements TrackableActivity {
  @override
  final String id;
  @override
  final DateTime date;
  final String topic;
  final int duration;
  final String? notes;

  AiEducationActivity({
    required this.id,
    required this.date,
    required this.topic,
    required this.duration,
    this.notes,
  });

  @override
  String get sectionKey => 'ai_education';

  @override
  String get displayTitle => '$topic - ${duration}min';

  @override
  int? get durationMinutes => duration;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'topic': topic,
      'duration': duration,
      'notes': notes,
    };
  }

  factory AiEducationActivity.fromMap(Map<String, dynamic> map) {
    return AiEducationActivity(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      topic: map['topic'] as String,
      duration: map['duration'] as int,
      notes: map['notes'] as String?,
    );
  }
}
