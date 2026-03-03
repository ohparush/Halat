class ExerciseGoal {
  final String id;
  final String? exerciseType;
  final int? targetCount;
  final int? targetDuration;
  final String period;

  ExerciseGoal({
    required this.id,
    this.exerciseType,
    this.targetCount,
    this.targetDuration,
    this.period = 'weekly',
  });

  String get displayText {
    final parts = <String>[];
    if (exerciseType != null) {
      parts.add(exerciseType!);
    } else {
      parts.add('All exercises');
    }
    if (targetCount != null) {
      parts.add('$targetCount sessions/week');
    }
    if (targetDuration != null) {
      parts.add('${targetDuration}min/week');
    }
    return parts.join(' - ');
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseType': exerciseType,
      'targetCount': targetCount,
      'targetDuration': targetDuration,
      'period': period,
    };
  }

  factory ExerciseGoal.fromMap(Map<String, dynamic> map) {
    return ExerciseGoal(
      id: map['id'] as String,
      exerciseType: map['exerciseType'] as String?,
      targetCount: map['targetCount'] as int?,
      targetDuration: map['targetDuration'] as int?,
      period: map['period'] as String? ?? 'weekly',
    );
  }
}
