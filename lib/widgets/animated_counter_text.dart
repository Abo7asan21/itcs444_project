import 'package:flutter/material.dart';

/// Smoothly animates numeric values (BHD revenue, cup counts, KPIs) from 0 to targetValue.
class AnimatedCounterText extends StatelessWidget {
  final double targetValue;
  final int decimalPlaces;
  final bool formatWithCommas;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCounterText({
    super.key,
    required this.targetValue,
    this.decimalPlaces = 0,
    this.formatWithCommas = false,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 1200),
  });

  String _formatNumber(double val) {
    final fixed = decimalPlaces > 0 ? val.toStringAsFixed(decimalPlaces) : val.round().toString();
    if (!formatWithCommas) return fixed;

    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetValue),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(
          '$prefix${_formatNumber(value)}$suffix',
          style: style,
        );
      },
    );
  }
}
