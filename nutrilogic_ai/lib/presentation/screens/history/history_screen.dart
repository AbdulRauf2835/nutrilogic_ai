import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/bmi_calculator.dart';
import '../../../data/models/ai_plan_model.dart';
import '../../../data/models/bmi_record_model.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/history_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/history_chart_widget.dart';
import '../../widgets/section_header.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final Map<int, GlobalKey> _recordKeys = {};

  GlobalKey _recordKey(BmiRecord record) {
    final keyId = record.id ?? record.timestamp.millisecondsSinceEpoch;
    return _recordKeys.putIfAbsent(keyId, () => GlobalKey());
  }

  void _scrollToIndex(List<BmiRecord> records, int index) {
    if (index < 0 || index >= records.length) {
      return;
    }
    final key = _recordKey(records[index]);
    final itemContext = key.currentContext;
    if (itemContext == null) {
      return;
    }
    Scrollable.ensureVisible(
      itemContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.12,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: recordsAsync.when(
        data: (records) {
          if (records.isEmpty) {
            return _buildEmptyState();
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'BMI Trend',
                  subtitle: 'Tap a point to jump to that record.',
                ),
                const SizedBox(height: 12),
                HistoryChartWidget(
                  records: records.take(30).toList(),
                  onSelected: (index) => _scrollToIndex(records, index),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Records'),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return Padding(
                      key: _recordKey(record),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RecordCard(record: record),
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            'Failed to load history: $error',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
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
              Icons.insights_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'No records yet. Calculate your first BMI!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(homeTabProvider.notifier).state = 0;
              },
              child: const Text('Go to Calculator'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordCard extends ConsumerWidget {
  const _RecordCard({required this.record});

  final BmiRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(databaseProvider);
    final date = DateFormat('dd MMM yyyy').format(record.timestamp);
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  record.bmi.toStringAsFixed(1),
                  style: AppTypography.numericMedium.copyWith(
                    color: _categoryColor(record.category),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _goalLabel(record.goal),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          FutureBuilder<AiPlan?>(
            future: repository.getAiPlanByRecordId(record.id ?? 0),
            builder: (context, snapshot) {
              final hasPlan = snapshot.data != null;
              if (!hasPlan) {
                return const SizedBox(width: 40);
              }
              return IconButton(
                icon: const Icon(Icons.auto_awesome),
                color: AppColors.primary,
                onPressed: () {
                  ref.read(selectedRecordIdProvider.notifier).state = record.id;
                  ref.read(homeTabProvider.notifier).state = 1;
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: AppColors.danger,
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Record'),
                      content: const Text(
                        'Are you sure you want to delete this record?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ) ??
                  false;
              if (!confirmed) {
                return;
              }
              await repository.deleteRecord(record.id ?? 0);
              if (ref.read(selectedRecordIdProvider) == record.id) {
                ref.read(selectedRecordIdProvider.notifier).state = null;
              }
              ref.invalidate(historyProvider);
            },
          ),
        ],
      ),
    );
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
