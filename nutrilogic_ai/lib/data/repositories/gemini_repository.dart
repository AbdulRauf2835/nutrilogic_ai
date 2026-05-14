import '../../core/utils/bmi_calculator.dart';
import '../../data/models/ai_plan_model.dart';
import '../../data/models/bmi_record_model.dart';
import '../../data/models/user_profile_model.dart';
import '../services/gemini_service.dart';

class GeminiRepository {
  GeminiRepository(this._service);

  final GeminiService _service;

  Future<AiPlan> generatePlan({
    required BmiRecord record,
    required double bmr,
    required double tdee,
    required UserProfile profile,
    required String unitPreference,
  }) async {
    final prompt = _buildPrompt(
      record: record,
      bmr: bmr,
      tdee: tdee,
      profile: profile,
      unitPreference: unitPreference,
    );
    final json = await _service.generatePlan(prompt);
    return AiPlan.fromJson(
      json,
      recordId: record.id ?? 0,
      generatedAt: DateTime.now(),
    );
  }

  String _buildPrompt({
    required BmiRecord record,
    required double bmr,
    required double tdee,
    required UserProfile profile,
    required String unitPreference,
  }) {
    return '''You are NutriLogic AI, an expert clinical nutritionist and certified personal trainer.
A user has provided their biometric data. Generate a precise, safe, and personalized 4-pillar wellness plan.

USER BIOMETRIC DATA:
- BMI: ${record.bmi} (${bmiCategoryLabel(record.category)})
- BMR: ${bmr.toStringAsFixed(0)} kcal/day
- TDEE: ${tdee.toStringAsFixed(0)} kcal/day
- Goal: ${_goalLabel(record.goal)}
- Age: ${profile.age}
- Gender: ${profile.gender}
- Activity Level: ${profile.activityLevel}
- Unit Preference: $unitPreference

CRITICAL SAFETY RULE: If BMI > 30, recommend ONLY low-impact exercises (walking, swimming, cycling, chair yoga). Never suggest running or high-impact activities for obese users.

Respond ONLY in the following valid JSON format with no extra text:
{
  "caloric_target": {
    "daily_calories": NUMBER,
    "deficit_or_surplus": "string explaining adjustment",
    "meal_distribution": "string e.g. 30% breakfast, 35% lunch, 35% dinner"
  },
  "nutritional_focus": {
    "primary_macros": "string",
    "protein_grams": NUMBER,
    "carb_grams": NUMBER,
    "fat_grams": NUMBER,
    "key_foods": ["food1", "food2", "food3", "food4", "food5"],
    "foods_to_avoid": ["food1", "food2", "food3"]
  },
  "exercise_plan": {
    "primary_activity": "string",
    "secondary_activity": "string",
    "session_duration_minutes": NUMBER,
    "intensity": "Low/Moderate/High",
    "safety_note": "string specific to their BMI category"
  },
  "weekly_schedule": {
    "monday": "string",
    "tuesday": "string",
    "wednesday": "string",
    "thursday": "string",
    "friday": "string",
    "saturday": "string",
    "sunday": "string"
  },
  "motivational_insight": "string - one powerful, personalized sentence"
}''';
  }

  String _goalLabel(String goal) {
    switch (goal) {
      case 'lose':
        return 'Lose Weight';
      case 'gain':
        return 'Gain Muscle';
      default:
        return 'Maintain';
    }
  }
}
