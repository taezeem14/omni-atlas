import 'package:flutter/material.dart';

import '../models/topic_model.dart';
import '../theme/app_theme.dart';

/// Clean editorial category tag (dot + uppercase label — no loud pills).
class SubjectBadge extends StatelessWidget {
  const SubjectBadge({super.key, required this.subject, this.labelOverride});

  final SubjectType subject;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final tint = AppColors.subjectTint(subject.id);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          (labelOverride ?? subject.label).toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
