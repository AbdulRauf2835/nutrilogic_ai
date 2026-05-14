import '../../core/utils/bmi_calculator.dart';

class BmiRecord {
  const BmiRecord({
    this.id,
    required this.bmi,
    required this.category,
    required this.bmr,
    required this.tdee,
    required this.weightKg,
    required this.heightCm,
    required this.goal,
    required this.timestamp,
  });

  final int? id;
  final double bmi;
  final BmiCategory category;
  final double bmr;
  final double tdee;
  final double weightKg;
  final double heightCm;
  final String goal;
  final DateTime timestamp;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'bmi': bmi,
      'category': bmiCategoryStorage(category),
      'bmr': bmr,
      'tdee': tdee,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'goal': goal,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BmiRecord.fromMap(Map<String, Object?> map) {
    return BmiRecord(
      id: map['id'] as int?,
      bmi: (map['bmi'] as num).toDouble(),
      category: bmiCategoryFromStorage(map['category'] as String),
      bmr: (map['bmr'] as num).toDouble(),
      tdee: (map['tdee'] as num).toDouble(),
      weightKg: (map['weight_kg'] as num).toDouble(),
      heightCm: (map['height_cm'] as num).toDouble(),
      goal: map['goal'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  factory BmiRecord.fromResult({
    required BmiResult result,
    required double weightKg,
    required double heightCm,
    required String goal,
  }) {
    return BmiRecord(
      bmi: result.bmi,
      category: result.category,
      bmr: result.bmr,
      tdee: result.tdee,
      weightKg: weightKg,
      heightCm: heightCm,
      goal: goal,
      timestamp: result.timestamp,
    );
  }
}
