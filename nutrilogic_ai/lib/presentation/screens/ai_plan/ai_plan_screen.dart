import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/disclaimer_helper.dart';
import '../../../data/models/ai_plan_model.dart';
import '../../../data/models/bmi_record_model.dart';
import '../../../providers/ai_plan_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../widgets/ai_pulse_loader.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/plan_pillar_card.dart';
import '../../widgets/section_header.dart';

class AiPlanScreen extends ConsumerStatefulWidget {
  const AiPlanScreen({super.key});

  @override
  ConsumerState<AiPlanScreen> createState() => _AiPlanScreenState();
}

class _AiPlanScreenState extends ConsumerState<AiPlanScreen> {
  int? _lastRecordId;
  String? _lastErrorMessage;

  @override
  Widget build(BuildContext context) {
    final recordId = ref.watch(selectedRecordIdProvider);
    final state = ref.watch(aiPlanProvider);

    if (recordId != null && recordId != _lastRecordId) {
      _lastRecordId = recordId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(aiPlanProvider.notifier).loadOrGenerate(recordId);
      });
    }

    if (state is AiPlanError) {
      _showErrorSnackBar(context, state.message);
    } else {
      _lastErrorMessage = null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Plan')),
      body: recordId == null
          ? _buildEmptyState()
          : _buildState(context, state, recordId),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Generate a BMI result to unlock your AI plan.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  ref.read(homeTabProvider.notifier).state = 0,
              child: const Text('Go to Calculator'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildState(BuildContext context, AiPlanState state, int recordId) {
    if (state is AiPlanLoading) {
      return _buildLoading();
    }
    if (state is AiPlanError) {
      return _buildError(state.message, recordId);
    }
    if (state is AiPlanSuccess) {
      return _buildSuccess(state.plan, recordId);
    }
    return _buildLoading();
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/animations/brain_pulse.json',
            height: 160,
            repeat: true,
          ),
          const SizedBox(height: 8),
          const AiPulseLoader(),
        ],
      ),
    );
  }

  Widget _buildError(String message, int recordId) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: AppColors.danger, size: 40),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.read(aiPlanProvider.notifier).loadOrGenerate(recordId),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    if (_lastErrorMessage == message) {
      return;
    }
    _lastErrorMessage = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lastErrorMessage != message) {
        return;
      }
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) {
        return;
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  Widget _buildSuccess(AiPlan plan, int recordId) {
    final caloric = plan.caloricTarget;
    final nutrition = plan.nutritionalFocus;
    final exercise = plan.exercisePlan;
    final schedule = plan.weeklySchedule;

    final calories = _readNumber(caloric, 'daily_calories');
    final deficit = _readString(caloric, 'deficit_or_surplus');
    final distribution = _readString(caloric, 'meal_distribution');

    final primaryMacros = _readString(nutrition, 'primary_macros');
    final protein = _readNumber(nutrition, 'protein_grams');
    final carbs = _readNumber(nutrition, 'carb_grams');
    final fats = _readNumber(nutrition, 'fat_grams');
    final keyFoods = _readList(nutrition, 'key_foods');
    final avoidFoods = _readList(nutrition, 'foods_to_avoid');

    final primaryActivity = _readString(exercise, 'primary_activity');
    final secondaryActivity = _readString(exercise, 'secondary_activity');
    final intensity = _readString(exercise, 'intensity');
    final duration = _readNumber(exercise, 'session_duration_minutes');
    final safetyNote = _readString(exercise, 'safety_note');

    final dayKeys = const [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    return FutureBuilder<BmiRecord?>(
      future: ref.read(databaseProvider).getRecordById(recordId),
      builder: (context, snapshot) {
        final bmi = snapshot.data?.bmi ?? 0;
        final showSafety = bmi > 25 && safetyNote.isNotEmpty;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const SectionHeader(
              title: 'Your AI Wellness Plan',
              subtitle: 'Four pillars personalized to your body metrics.',
            ),
            const SizedBox(height: 16),
            PlanPillarCard(
              title: 'Caloric Target',
              icon: Icons.local_fire_department,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    calories <= 0 ? '--' : calories.toStringAsFixed(0),
                    style: AppTypography.numericLarge,
                  ),
                  Text(
                    'kcal/day',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(deficit, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text(
                    distribution,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 16),
            PlanPillarCard(
              title: 'Nutritional Focus',
              icon: Icons.restaurant_menu,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(primaryMacros, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  _macroBar('Protein', protein, protein + carbs + fats),
                  const SizedBox(height: 6),
                  _macroBar('Carbs', carbs, protein + carbs + fats),
                  const SizedBox(height: 6),
                  _macroBar('Fat', fats, protein + carbs + fats),
                  const SizedBox(height: 12),
                  _chipWrap(context, 'Key foods', keyFoods, AppColors.primary),
                  const SizedBox(height: 8),
                  _chipWrap(context, 'Foods to avoid', avoidFoods, AppColors.danger),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: 150.ms)
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 16),
            PlanPillarCard(
              title: 'Exercise Plan',
              icon: Icons.fitness_center,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(primaryActivity, style: Theme.of(context).textTheme.bodyMedium),
                  if (secondaryActivity.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      secondaryActivity,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _badge(context, intensity),
                      const SizedBox(width: 12),
                      Text(
                        '${duration <= 0 ? '--' : duration.toStringAsFixed(0)} min/session',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (showSafety) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC857).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFC857)),
                      ),
                      child: Text(
                        safetyNote,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: 300.ms)
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 16),
            PlanPillarCard(
              title: 'Weekly Schedule',
              icon: Icons.calendar_today,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: dayKeys.map((day) {
                  final label = _capitalize(day);
                  final value = schedule[day]?.toString() ?? 'Rest';
                  final isActive = value.toLowerCase().contains('rest') == false;
                  return Container(
                    width: 140,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primary.withOpacity(0.12)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive ? AppColors.primary : AppColors.surface,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            )
              .animate()
              .fadeIn(duration: 300.ms, delay: 450.ms)
              .slideY(begin: 0.2, end: 0),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_quote, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Motivational Insight',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.motivationalInsight,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            DisclaimerHelper.buildAiDisclaimer(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (plan.id == null) {
                        await ref.read(databaseProvider).insertAiPlan(plan);
                      }
                      if (!mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Plan saved.')),
                      );
                    },
                    child: const Text('Save Plan'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(homeTabProvider.notifier).state = 0;
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                    ),
                    child: const Text('Recalculate'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _readString(Map<String, dynamic> map, String key) {
    return map[key]?.toString() ?? '';
  }

  double _readNumber(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  List<String> _readList(Map<String, dynamic> map, String key) {
    final raw = map[key];
    if (raw is List) {
      return raw.map((item) => item.toString()).toList();
    }
    return [];
  }

  Widget _macroBar(String label, double value, double total) {
    final percent = total <= 0
        ? 0.0
        : (value / total).clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('${value.toStringAsFixed(0)}g'),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percent,
          minHeight: 6,
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
        ),
      ],
    );
  }

  Widget _chipWrap(
    BuildContext context,
    String label,
    List<String> items,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: items
              .map(
                (item) => Chip(
                  label: Text(item),
                  backgroundColor: color.withOpacity(0.15),
                  labelStyle: TextStyle(color: color),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _badge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.6)),
      ),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: AppColors.primary),
      ),
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value.substring(0, 1).toUpperCase() + value.substring(1);
  }
}
