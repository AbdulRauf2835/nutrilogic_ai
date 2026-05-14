import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DisclaimerHelper {
  static Widget buildAiDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.12),
        ),
      ),
      child: Text(
        'This plan is AI-generated for educational purposes only and is not a '
        'substitute for professional medical advice. Consult a healthcare '
        'provider before making significant dietary or exercise changes.',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
    );
  }
}
