import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/bmi_calculator.dart';
import '../data/models/ai_plan_model.dart';
import '../data/repositories/gemini_repository.dart';
import '../data/services/gemini_service.dart';
import 'database_provider.dart';
import 'user_provider.dart';

class AiPlanState {
  const AiPlanState();
}

class AiPlanInitial extends AiPlanState {
  const AiPlanInitial();
}

class AiPlanLoading extends AiPlanState {
  const AiPlanLoading();
}

class AiPlanSuccess extends AiPlanState {
  const AiPlanSuccess(this.plan);

  final AiPlan plan;
}

class AiPlanError extends AiPlanState {
  const AiPlanError(this.message);

  final String message;
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

final geminiRepositoryProvider = Provider<GeminiRepository>((ref) {
  return GeminiRepository(ref.watch(geminiServiceProvider));
});

final aiPlanProvider = StateNotifierProvider<AiPlanNotifier, AiPlanState>((ref) {
  return AiPlanNotifier(ref);
});

class AiPlanNotifier extends StateNotifier<AiPlanState> {
  AiPlanNotifier(this._ref) : super(const AiPlanInitial());

  final Ref _ref;

  Future<void> loadOrGenerate(int recordId) async {
    state = const AiPlanLoading();
    try {
      final db = _ref.read(databaseProvider);
      final cached = await db.getAiPlanByRecordId(recordId);
      if (cached != null) {
        state = AiPlanSuccess(cached);
        return;
      }

      final profile = _ref.read(userProfileProvider);
      if (!profile.isComplete || profile.age == null || profile.gender == null) {
        state = const AiPlanError(
          'Complete your profile to generate an AI plan.',
        );
        return;
      }

      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) {
        state = const AiPlanError(
          'No internet connection. Please check your network.',
        );
        return;
      }

      final record = await db.getRecordById(recordId);
      if (record == null) {
        state = const AiPlanError('BMI record not found.');
        return;
      }

      var bmr = record.bmr;
      var tdee = record.tdee;
      if (bmr == 0 || tdee == 0) {
        bmr = calculateBmr(
          weightKg: record.weightKg,
          heightCm: record.heightCm,
          age: profile.age!,
          gender: profile.gender!,
        );
        tdee = calculateTdee(
          bmr: bmr,
          activityMultiplier: profile.activityMultiplier,
        );
      }

      final plan = await _ref.read(geminiRepositoryProvider).generatePlan(
            record: record,
            bmr: bmr,
            tdee: tdee,
            profile: profile,
            unitPreference: profile.unitPreference,
          );

      final savedId = await db.insertAiPlan(plan);
      state = AiPlanSuccess(plan.copyWith(id: savedId));
    } catch (e) {
      state = AiPlanError(e.toString());
    }
  }

  void reset() {
    state = const AiPlanInitial();
  }
}
