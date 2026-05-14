import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class MetricImperialToggle extends StatelessWidget {
  const MetricImperialToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildOption(context, 'Metric', 'metric'),
          _buildOption(context, 'Imperial', 'imperial'),
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, String label, String optionValue) {
    final isSelected = value == optionValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(optionValue),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
