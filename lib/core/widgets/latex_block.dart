import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../theme/app_theme.dart';

/// Offline native LaTeX renderer with graceful fallback and horizontal scroll.
class LatexBlock extends StatelessWidget {
  const LatexBlock({
    super.key,
    required this.expression,
    this.fontSize = 16,
    this.color = AppColors.textPrimary,
    this.compact = false,
  });

  final String expression;
  final double fontSize;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mathWidget = Math.tex(
      expression,
      textStyle: TextStyle(fontSize: fontSize, color: color),
      mathStyle: compact ? MathStyle.text : MathStyle.display,
      onErrorFallback: (_) => Text(
        expression,
        style: AppText.monoMeta(size: fontSize - 2, color: color),
      ),
    );

    if (compact) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: mathWidget,
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: mathWidget,
      ),
    );
  }
}
