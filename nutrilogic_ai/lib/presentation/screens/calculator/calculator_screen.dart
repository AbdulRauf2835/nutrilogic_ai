import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/bmi_calculator.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/bmi_record_model.dart';
import '../../../providers/bmi_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/history_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/user_provider.dart';
import '../../widgets/bmi_gauge_widget.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/metric_imperial_toggle.dart';
import '../../widgets/section_header.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _heightCmController = TextEditingController();
  final _weightKgController = TextEditingController();
  final _heightFtController = TextEditingController();
  final _heightInController = TextEditingController();
  final _weightLbsController = TextEditingController();

  String? _heightCmError;
  String? _weightKgError;
  String? _heightFtError;
  String? _heightInError;
  String? _weightLbsError;

  @override
  void initState() {
    super.initState();
    _loadUnitPreference();
  }

  @override
  void dispose() {
    _heightCmController.dispose();
    _weightKgController.dispose();
    _heightFtController.dispose();
    _heightInController.dispose();
    _weightLbsController.dispose();
    super.dispose();
  }

  Future<void> _loadUnitPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final unit = prefs.getString('unit_preference') ?? 'metric';
    ref.read(unitPreferenceProvider.notifier).state = unit;
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _setUnitPreference(String value) async {
    ref.read(unitPreferenceProvider.notifier).state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit_preference', value);
    ref.read(userProfileProvider.notifier).updateUnitPreference(value);
  }

  void _onUnitChanged(String value) {
    final current = ref.read(unitPreferenceProvider);
    if (current == value) {
      return;
    }
    if (current == 'metric') {
      _convertMetricToImperial();
    } else {
      _convertImperialToMetric();
    }
    _setUnitPreference(value);
  }

  void _convertMetricToImperial() {
    final heightCm = double.tryParse(_heightCmController.text);
    if (heightCm != null) {
      final totalInches = heightCm / 2.54;
      var feet = totalInches ~/ 12;
      var inches = (totalInches - (feet * 12)).round();
      if (inches == 12) {
        feet += 1;
        inches = 0;
      }
      _heightFtController.text = feet.toString();
      _heightInController.text = inches.toString();
    }
    final weightKg = double.tryParse(_weightKgController.text);
    if (weightKg != null) {
      _weightLbsController.text = (weightKg * 2.20462).toStringAsFixed(1);
    }
  }

  void _convertImperialToMetric() {
    final feet = int.tryParse(_heightFtController.text);
    final inches = int.tryParse(_heightInController.text);
    if (feet != null && inches != null) {
      final totalInches = (feet * 12) + inches;
      final heightCm = totalInches * 2.54;
      _heightCmController.text = heightCm.toStringAsFixed(1);
    }
    final weightLbs = double.tryParse(_weightLbsController.text);
    if (weightLbs != null) {
      _weightKgController.text = (weightLbs / 2.20462).toStringAsFixed(1);
    }
  }

  void _onHeightCmChanged(String value) {
    setState(() => _heightCmError = validateHeightCm(value));
    final parsed = double.tryParse(value);
    ref.read(bmiInputProvider.notifier).setMetricHeight(parsed);
  }

  void _onWeightKgChanged(String value) {
    setState(() => _weightKgError = validateWeightKg(value));
    final parsed = double.tryParse(value);
    ref.read(bmiInputProvider.notifier).setMetricWeight(parsed);
  }

  void _onHeightFeetChanged(String value) {
    setState(() => _heightFtError = validateHeightFeet(value));
    _syncImperialHeight();
  }

  void _onHeightInchesChanged(String value) {
    setState(() => _heightInError = validateHeightInches(value));
    _syncImperialHeight();
  }

  void _syncImperialHeight() {
    final feet = int.tryParse(_heightFtController.text);
    final inches = int.tryParse(_heightInController.text);
    ref.read(bmiInputProvider.notifier).setImperialHeight(
          feet: feet,
          inches: inches,
        );
    if (_heightFtError == null && _heightInError == null) {
      if (feet != null && inches != null) {
        final totalInches = (feet * 12) + inches;
        final heightCm = totalInches * 2.54;
        ref
            .read(bmiInputProvider.notifier)
            .setMetricHeight(double.parse(heightCm.toStringAsFixed(1)));
      }
    }
  }

  void _onWeightLbsChanged(String value) {
    setState(() => _weightLbsError = validateWeightLbs(value));
    final lbs = double.tryParse(value);
    if (lbs != null && _weightLbsError == null) {
      ref
          .read(bmiInputProvider.notifier)
          .setMetricWeight(double.parse((lbs / 2.20462).toStringAsFixed(1)));
    }
  }

  void _onGoalSelected(String goal) {
    ref.read(bmiInputProvider.notifier).setGoal(goal);
    setState(() {});
  }

  bool _canCalculate(String unit) {
    if (unit == 'metric') {
      return _heightCmController.text.isNotEmpty &&
          _weightKgController.text.isNotEmpty &&
          _heightCmError == null &&
          _weightKgError == null;
    }
    return _heightFtController.text.isNotEmpty &&
        _heightInController.text.isNotEmpty &&
        _weightLbsController.text.isNotEmpty &&
        _heightFtError == null &&
        _heightInError == null &&
        _weightLbsError == null;
  }

  double? _currentHeightCm(String unit) {
    if (unit == 'metric') {
      return double.tryParse(_heightCmController.text);
    }
    final feet = int.tryParse(_heightFtController.text);
    final inches = int.tryParse(_heightInController.text);
    if (feet == null || inches == null) {
      return null;
    }
    final totalInches = (feet * 12) + inches;
    return double.parse((totalInches * 2.54).toStringAsFixed(1));
  }

  double? _currentWeightKg(String unit) {
    if (unit == 'metric') {
      return double.tryParse(_weightKgController.text);
    }
    final weightLbs = double.tryParse(_weightLbsController.text);
    if (weightLbs == null) {
      return null;
    }
    return double.parse((weightLbs / 2.20462).toStringAsFixed(1));
  }

  Future<void> _handleCalculate() async {
    final unit = ref.read(unitPreferenceProvider);
    final heightCm = _currentHeightCm(unit);
    final weightKg = _currentWeightKg(unit);
    if (heightCm == null || weightKg == null) {
      return;
    }
    final profile = ref.read(userProfileProvider);
    final notifier = ref.read(bmiResultProvider.notifier);
    final BmiResult result;
    if (profile.isComplete && profile.age != null && profile.gender != null) {
      result = computeBmiResult(
        weightKg: weightKg,
        heightCm: heightCm,
        age: profile.age!,
        gender: profile.gender!,
        activityMultiplier: profile.activityMultiplier,
      );
    } else {
      final bmi = calculateBmi(weightKg: weightKg, heightCm: heightCm);
      final category = classifyBmi(bmi);
      result = BmiResult(
        bmi: bmi,
        category: category,
        bmr: 0,
        tdee: 0,
        timestamp: DateTime.now(),
      );
    }
    notifier.setResult(result);

    final record = BmiRecord.fromResult(
      result: result,
      weightKg: weightKg,
      heightCm: heightCm,
      goal: ref.read(bmiInputProvider).goal,
    );
    final repository = ref.read(databaseProvider);
    final recordId = await repository.insertBmiRecord(record);
    ref.read(selectedRecordIdProvider.notifier).state = recordId;
    ref.invalidate(historyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(unitPreferenceProvider);
    final input = ref.watch(bmiInputProvider);
    final result = ref.watch(bmiResultProvider);
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Calculate')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Body Metrics',
              subtitle: 'Switch units to match how you measure.',
            ),
            const SizedBox(height: 12),
            MetricImperialToggle(
              value: unit,
              onChanged: _onUnitChanged,
            ),
            const SizedBox(height: 16),
            if (unit == 'metric') _buildMetricInputs() else _buildImperialInputs(),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Goal Focus',
              subtitle: 'Choose your current priority.',
            ),
            const SizedBox(height: 12),
            _buildGoalSelector(input.goal),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Analyze My Body',
                onPressed: _canCalculate(unit) ? _handleCalculate : null,
              ),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: result == null
                  ? const SizedBox.shrink()
                  : _buildResultsSection(
                      result: result,
                      heightCm: _currentHeightCm(unit),
                      profileComplete: profile.isComplete,
                      recordId: ref.watch(selectedRecordIdProvider),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricInputs() {
    return Column(
      children: [
        TextField(
          controller: _heightCmController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Height',
            suffixText: 'cm',
            errorText: _heightCmError,
          ),
          onChanged: _onHeightCmChanged,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _weightKgController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Weight',
            suffixText: 'kg',
            errorText: _weightKgError,
          ),
          onChanged: _onWeightKgChanged,
        ),
      ],
    );
  }

  Widget _buildImperialInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _heightFtController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Height',
                  suffixText: 'ft',
                  errorText: _heightFtError,
                ),
                onChanged: _onHeightFeetChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _heightInController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Height',
                  suffixText: 'in',
                  errorText: _heightInError,
                ),
                onChanged: _onHeightInchesChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _weightLbsController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Weight',
            suffixText: 'lbs',
            errorText: _weightLbsError,
          ),
          onChanged: _onWeightLbsChanged,
        ),
      ],
    );
  }

  Widget _buildGoalSelector(String selected) {
    final options = [
      _GoalOption('Lose Weight', 'lose'),
      _GoalOption('Maintain', 'maintain'),
      _GoalOption('Gain Muscle', 'gain'),
    ];
    return Row(
      children: options
          .map(
            (option) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => _onGoalSelected(option.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: option.value == selected
                          ? AppColors.primary.withOpacity(0.12)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: option.value == selected
                            ? AppColors.primary
                            : AppColors.surface,
                      ),
                      boxShadow: option.value == selected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        option.label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: option.value == selected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildResultsSection({
    required BmiResult result,
    required double? heightCm,
    required bool profileComplete,
    required int? recordId,
  }) {
    final range = heightCm == null ? null : _healthyWeightRange(heightCm);
    final bmrValue = profileComplete ? result.bmr.toStringAsFixed(0) : '--';
    final tdeeValue = profileComplete ? result.tdee.toStringAsFixed(0) : '--';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Results'),
        const SizedBox(height: 12),
        BmiGaugeWidget(bmi: result.bmi),
        const SizedBox(height: 12),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _categoryColor(result.category).withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _categoryColor(result.category)),
            ),
            child: Text(
              bmiCategoryLabel(result.category),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _categoryColor(result.category),
                  ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GlassCard(
                child: _statBlock('BMR', bmrValue, 'kcal/day'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlassCard(
                child: _statBlock('TDEE', tdeeValue, 'kcal/day'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: _statBlock(
            'Healthy Weight Range',
            range ?? '--',
            'kg',
          ),
        ),
        if (!profileComplete) ...[
          const SizedBox(height: 12),
          Text(
            'Complete your profile to unlock accurate BMR and TDEE.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: GradientButton(
            label: 'Generate AI Plan',
            onPressed: recordId == null
                ? null
                : () {
                    if (!profileComplete) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Complete your profile before generating a plan.',
                          ),
                        ),
                      );
                      ref.read(homeTabProvider.notifier).state = 3;
                      return;
                    }
                    ref.read(homeTabProvider.notifier).state = 1;
                  },
            gradient: const LinearGradient(
              colors: [AppColors.secondary, AppColors.primary],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statBlock(String label, String value, String unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTypography.numericMedium,
        ),
        const SizedBox(height: 2),
        Text(
          unit,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  String _healthyWeightRange(double heightCm) {
    final heightM = heightCm / 100;
    final minWeight = 18.5 * pow(heightM, 2);
    final maxWeight = 24.9 * pow(heightM, 2);
    return '${minWeight.toStringAsFixed(1)} - ${maxWeight.toStringAsFixed(1)}';
  }

  Color _categoryColor(BmiCategory category) {
    switch (category) {
      case BmiCategory.underweight:
        return AppColors.secondary;
      case BmiCategory.normalWeight:
        return AppColors.primary;
      case BmiCategory.overweight:
        return const Color(0xFFFFC857);
      case BmiCategory.obeseClassI:
        return const Color(0xFFFF9F43);
      case BmiCategory.obeseClassII:
        return AppColors.danger;
      case BmiCategory.obeseClassIII:
        return const Color(0xFFB00020);
    }
  }
}

class _GoalOption {
  const _GoalOption(this.label, this.value);

  final String label;
  final String value;
}
