import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/bmi_calculator.dart';

final unitPreferenceProvider = StateProvider<String>((ref) => 'metric');

class BmiInputState {
  const BmiInputState({
    this.heightCm,
    this.weightKg,
    this.heightFeet,
    this.heightInches,
    this.goal = 'maintain',
  });

  final double? heightCm;
  final double? weightKg;
  final int? heightFeet;
  final int? heightInches;
  final String goal;

  BmiInputState copyWith({
    double? heightCm,
    double? weightKg,
    int? heightFeet,
    int? heightInches,
    String? goal,
  }) {
    return BmiInputState(
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      heightFeet: heightFeet ?? this.heightFeet,
      heightInches: heightInches ?? this.heightInches,
      goal: goal ?? this.goal,
    );
  }
}

class BmiInputNotifier extends StateNotifier<BmiInputState> {
  BmiInputNotifier() : super(const BmiInputState());

  void setMetricHeight(double? value) {
    state = state.copyWith(heightCm: value);
  }

  void setMetricWeight(double? value) {
    state = state.copyWith(weightKg: value);
  }

  void setImperialHeight({int? feet, int? inches}) {
    state = state.copyWith(
      heightFeet: feet ?? state.heightFeet,
      heightInches: inches ?? state.heightInches,
    );
  }

  void setGoal(String goal) {
    state = state.copyWith(goal: goal);
  }

  void reset() {
    state = const BmiInputState();
  }
}

final bmiInputProvider =
    StateNotifierProvider<BmiInputNotifier, BmiInputState>(
  (ref) => BmiInputNotifier(),
);

class BmiResultNotifier extends StateNotifier<BmiResult?> {
  BmiResultNotifier() : super(null);

  void calculate({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required double activityMultiplier,
  }) {
    state = computeBmiResult(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
      activityMultiplier: activityMultiplier,
    );
  }

  void clear() {
    state = null;
  }

  void setResult(BmiResult result) {
    state = result;
  }
}

final bmiResultProvider =
    StateNotifierProvider<BmiResultNotifier, BmiResult?>(
  (ref) => BmiResultNotifier(),
);
