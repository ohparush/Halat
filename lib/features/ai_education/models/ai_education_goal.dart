class AiEducationGoal {
  final String id;
  final double targetHoursPerWeek;

  AiEducationGoal({
    required this.id,
    this.targetHoursPerWeek = 5.0,
  });

  String get displayText => '${targetHoursPerWeek.toStringAsFixed(1)} hours/week';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetHoursPerWeek': targetHoursPerWeek,
    };
  }

  factory AiEducationGoal.fromMap(Map<String, dynamic> map) {
    return AiEducationGoal(
      id: map['id'] as String,
      targetHoursPerWeek: (map['targetHoursPerWeek'] as num).toDouble(),
    );
  }
}
