import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../biology/biology_canvas_screen.dart';
import '../chemistry/periodic_table_screen.dart';
import '../home/global_search_sheet.dart';
import '../humanities/timeline_screen.dart';
import '../stem/formula_hub_screen.dart';

class CanvasesScreen extends ConsumerWidget {
  const CanvasesScreen({super.key});

  Widget _destinationFor(SubjectType subject) => switch (subject) {
    SubjectType.biology => const BiologyCanvasScreen(),
    SubjectType.chemistry => const PeriodicTableScreen(),
    SubjectType.physics => const FormulaHubScreen(subject: SubjectType.physics),
    SubjectType.math => const FormulaHubScreen(subject: SubjectType.math),
    SubjectType.humanities => const TimelineScreen(),
    SubjectType.csLanguages => const FormulaHubScreen(
      subject: SubjectType.csLanguages,
    ),
  };

  void _open(BuildContext context, SubjectType subject) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _destinationFor(subject)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(topicRepositoryProvider);

    const visualSubjects = [
      SubjectType.biology,
      SubjectType.chemistry,
      SubjectType.humanities,
    ];
    const referenceSubjects = [
      SubjectType.physics,
      SubjectType.math,
      SubjectType.csLanguages,
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                Text(
                  'Canvases',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => showGlobalSearchSheet(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: FaIcon(
                        FontAwesomeIcons.magnifyingGlass,
                        size: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${repo.totalCount} curated topics across 6 subjects, enriched live via Wikipedia.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            Text(
              'INTERACTIVE VISUALS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 10),
            GroupedCard(
              dividerIndent: 68,
              children: [
                for (final subject in visualSubjects)
                  _CanvasRow(
                    subject: subject,
                    count: repo.countForSubject(subject.id),
                    detail: switch (subject) {
                      SubjectType.biology => 'Zoomable SVG body map & hotspots',
                      SubjectType.chemistry => 'Periodic table (H–Ca) & reactions',
                      _ => 'Vertical era-filtered world timeline',
                    },
                    onTap: () => _open(context, subject),
                  ),
              ],
            ),

            const SizedBox(height: 26),
            Text(
              'FORMULA & CONCEPT HUBS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 10),
            GroupedCard(
              dividerIndent: 68,
              children: [
                for (final subject in referenceSubjects)
                  _CanvasRow(
                    subject: subject,
                    count: repo.countForSubject(subject.id),
                    detail: switch (subject) {
                      SubjectType.physics => 'LaTeX laws, optics & mechanics',
                      SubjectType.math => 'Algebra, trig & geometry identities',
                      _ => 'Big-O, binary, HTTP & rhetoric',
                    },
                    onTap: () => _open(context, subject),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CanvasRow extends StatelessWidget {
  const _CanvasRow({
    required this.subject,
    required this.count,
    required this.detail,
    required this.onTap,
  });

  final SubjectType subject;
  final int count;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(subject.iconKey),
              color: AppColors.subjectTint(subject.id),
              size: 40,
              iconSize: 18,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$count',
              style: AppText.monoMeta(size: 13, color: AppColors.textMuted),
            ),
            const SizedBox(width: 8),
            const FaIcon(
              FontAwesomeIcons.chevronRight,
              size: 12,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
