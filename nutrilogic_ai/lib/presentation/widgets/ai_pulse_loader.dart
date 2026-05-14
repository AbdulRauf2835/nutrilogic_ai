import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AiPulseLoader extends StatefulWidget {
  const AiPulseLoader({super.key, this.label = 'NutriLogic AI is analyzing...'});

  final String label;

  @override
  State<AiPulseLoader> createState() => _AiPulseLoaderState();
}

class _AiPulseLoaderState extends State<AiPulseLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              size: const Size(160, 160),
              painter: _PulsePainter(progress: _controller.value),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          widget.label,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.2;
    final paint = Paint()..style = PaintingStyle.stroke;

    for (var i = 0; i < 3; i++) {
      final t = (progress + (i * 0.25)) % 1.0;
      final radius = baseRadius + (t * size.width * 0.3);
      paint
        ..color = AppColors.primary.withOpacity(1 - t)
        ..strokeWidth = max(1, 6 * (1 - t));
      canvas.drawCircle(center, radius, paint);
    }

    canvas.drawCircle(
      center,
      baseRadius * 0.55,
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant _PulsePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
