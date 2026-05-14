import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class BmiGaugeWidget extends StatefulWidget {
  const BmiGaugeWidget({super.key, required this.bmi});

  final double bmi;

  @override
  State<BmiGaugeWidget> createState() => _BmiGaugeWidgetState();
}

class _BmiGaugeWidgetState extends State<BmiGaugeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _needleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _needleAnimation = Tween<double>(
      begin: _startAngle,
      end: _targetAngle(widget.bmi),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant BmiGaugeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bmi != widget.bmi) {
      _needleAnimation = Tween<double>(
        begin: _needleAnimation.value,
        end: _targetAngle(widget.bmi),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final paintSize = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _needleAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    size: paintSize,
                    painter: _BmiGaugePainter(
                      needleAngle: _needleAnimation.value,
                    ),
                  );
                },
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.bmi.toStringAsFixed(1),
                    style: AppTypography.numericLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'BMI',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BmiGaugePainter extends CustomPainter {
  _BmiGaugePainter({required this.needleAngle});

  final double needleAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.36;
    const strokeWidth = 16.0;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final segments = <_GaugeSegment>[
      _GaugeSegment(10, 18.5, const Color(0xFF4F8EF7)),
      _GaugeSegment(18.5, 24.9, const Color(0xFF00C6A2)),
      _GaugeSegment(24.9, 29.9, const Color(0xFFFFC857)),
      _GaugeSegment(29.9, 34.9, const Color(0xFFFF9F43)),
      _GaugeSegment(34.9, 39.9, const Color(0xFFFF5C5C)),
      _GaugeSegment(39.9, 45, const Color(0xFFB00020)),
    ];

    for (final segment in segments) {
      arcPaint.color = segment.color;
      final startAngle = _mapBmiToAngle(segment.start);
      final sweep = _mapBmiToAngle(segment.end) - startAngle;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        arcPaint,
      );
    }

    final needlePaint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = 3;

    final needleEnd = Offset(
      center.dx + cos(needleAngle) * (radius - 6),
      center.dy + sin(needleAngle) * (radius - 6),
    );

    canvas.drawLine(center, needleEnd, needlePaint);
    canvas.drawCircle(center, 6, Paint()..color = AppColors.primary);
  }

  double _mapBmiToAngle(double bmi) {
    const minBmi = 10.0;
    const maxBmi = 45.0;
    final clamped = bmi.clamp(minBmi, maxBmi);
    final normalized = (clamped - minBmi) / (maxBmi - minBmi);
    return _startAngle + _sweepAngle * normalized;
  }

  @override
  bool shouldRepaint(covariant _BmiGaugePainter oldDelegate) {
    return oldDelegate.needleAngle != needleAngle;
  }
}

class _GaugeSegment {
  const _GaugeSegment(this.start, this.end, this.color);

  final double start;
  final double end;
  final Color color;
}

const double _startAngle = pi;
const double _sweepAngle = pi;

double _targetAngle(double bmi) {
  const minBmi = 10.0;
  const maxBmi = 45.0;
  final clamped = bmi.clamp(minBmi, maxBmi);
  final normalized = (clamped - minBmi) / (maxBmi - minBmi);
  return _startAngle + _sweepAngle * normalized;
}
