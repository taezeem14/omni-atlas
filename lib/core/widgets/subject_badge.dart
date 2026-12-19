import 'package:flutter/material.dart';

import '../models/topic_model.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Restrained monochromatic pill identifying a topic's subject.
class SubjectBadge extends StatelessWidget {
  const SubjectBadge({super.key, required this.subject, this.labelOverride});

  final SubjectType subject;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.accentBorder, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            resolveAppIcon(subject.iconKey),
            size: 12,
            color: AppColors.accentBright,
          ),
          const SizedBox(width: 5),
          Text(
            (labelOverride ?? subject.label).toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.accentBright,
            ),
          ),
        ],
      ),
    );
  }
}
