import 'dart:convert';

class AiPlan {
  const AiPlan({
    this.id,
    required this.recordId,
    required this.caloricTarget,
    required this.nutritionalFocus,
    required this.exercisePlan,
    required this.weeklySchedule,
    required this.motivationalInsight,
    required this.generatedAt,
  });

  final int? id;
  final int recordId;
  final Map<String, dynamic> caloricTarget;
  final Map<String, dynamic> nutritionalFocus;
  final Map<String, dynamic> exercisePlan;
  final Map<String, dynamic> weeklySchedule;
  final String motivationalInsight;
  final DateTime generatedAt;

  AiPlan copyWith({
    int? id,
    int? recordId,
    Map<String, dynamic>? caloricTarget,
    Map<String, dynamic>? nutritionalFocus,
    Map<String, dynamic>? exercisePlan,
    Map<String, dynamic>? weeklySchedule,
    String? motivationalInsight,
    DateTime? generatedAt,
  }) {
    return AiPlan(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      caloricTarget: caloricTarget ?? this.caloricTarget,
      nutritionalFocus: nutritionalFocus ?? this.nutritionalFocus,
      exercisePlan: exercisePlan ?? this.exercisePlan,
      weeklySchedule: weeklySchedule ?? this.weeklySchedule,
      motivationalInsight: motivationalInsight ?? this.motivationalInsight,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'record_id': recordId,
      'caloric_target': jsonEncode(caloricTarget),
      'nutritional_focus': jsonEncode(nutritionalFocus),
      'exercise_plan': jsonEncode(exercisePlan),
      'weekly_schedule': jsonEncode(weeklySchedule),
      'motivational_insight': motivationalInsight,
      'generated_at': generatedAt.toIso8601String(),
    };
  }

  factory AiPlan.fromMap(Map<String, Object?> map) {
    return AiPlan(
      id: map['id'] as int?,
      recordId: map['record_id'] as int,
      caloricTarget:
          jsonDecode(map['caloric_target'] as String) as Map<String, dynamic>,
      nutritionalFocus:
          jsonDecode(map['nutritional_focus'] as String) as Map<String, dynamic>,
      exercisePlan:
          jsonDecode(map['exercise_plan'] as String) as Map<String, dynamic>,
      weeklySchedule:
          jsonDecode(map['weekly_schedule'] as String) as Map<String, dynamic>,
      motivationalInsight: (map['motivational_insight'] as String?) ?? '',
      generatedAt: DateTime.parse(map['generated_at'] as String),
    );
  }

  factory AiPlan.fromJson(
    Map<String, dynamic> json, {
    required int recordId,
    DateTime? generatedAt,
  }) {
    return AiPlan(
      recordId: recordId,
      caloricTarget:
          (json['caloric_target'] as Map?)?.cast<String, dynamic>() ?? {},
      nutritionalFocus:
          (json['nutritional_focus'] as Map?)?.cast<String, dynamic>() ?? {},
      exercisePlan:
          (json['exercise_plan'] as Map?)?.cast<String, dynamic>() ?? {},
      weeklySchedule:
          (json['weekly_schedule'] as Map?)?.cast<String, dynamic>() ?? {},
      motivationalInsight: (json['motivational_insight'] as String?) ?? '',
      generatedAt: generatedAt ?? DateTime.now(),
    );
  }
}
