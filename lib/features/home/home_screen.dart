import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../biology/biology_canvas_screen.dart';
import '../chemistry/periodic_table_screen.dart';
import '../humanities/timeline_screen.dart';
import '../stem/formula_hub_screen.dart';
import 'global_search_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(topicRepositoryProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final solvedMcqs = ref.watch(mcqProgressProvider);
    final totalMcqs = repo.totalMcqCount;
    final depth = ref.watch(depthLevelProvider);

    final masteryFraction = totalMcqs == 0
        ? 0.0
        : (solvedMcqs.length / totalMcqs).clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Minimal Top Bar
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.accentBorder),
                      ),
                      child: const Icon(
                        LucideIcons.compass,
                        size: 18,
                        color: AppColors.accentBright,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'OmniAtlas',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${repo.totalCount} offline topics',
                          style: AppText.monoMeta(
                            size: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Mastery pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.flame,
                            size: 13,
                            color: AppColors.accentBright,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${solvedMcqs.length}/$totalMcqs',
                            style: AppText.monoMeta(
                              size: 12,
                              color: AppColors.textPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Bookmark filter button
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      onTap: () => showGlobalSearchSheet(
                        context,
                        initialBookmarksOnly: true,
                      ),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              LucideIcons.bookmark,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            if (bookmarks.isNotEmpty)
                              Positioned(
                                top: 7,
                                right: 7,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Global Search Bar (Ctrl+K style)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              sliver: SliverToBoxAdapter(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => showGlobalSearchSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.search,
                          size: 17,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Jump to any organ, element, formula, era…',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '⌘K',
                            style: AppText.monoMeta(
                              size: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Compact Mastery & Mode Strip
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'ONE GO, ONE PLACE',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.accentBright),
                          ),
                          const Spacer(),
                          Text(
                            'Default: ${depth.label}',
                            style: AppText.monoMeta(
                              size: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(masteryFraction * 100).round()}% MCQ mastery across ${SubjectType.values.length} offline canvases',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: LinearProgressIndicator(
                          value: masteryFraction == 0 ? 0.02 : masteryFraction,
                          minHeight: 5,
                          backgroundColor: AppColors.background,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Section Title
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      'SUBJECT CANVASES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const Spacer(),
                    const Text(
                      '100% Offline',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Subject Grid
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.06,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final subject = SubjectType.values[index];
                  final count = repo.countForSubject(subject.id);
                  return _SubjectCanvasCard(
                    subject: subject,
                    topicCount: count,
                    destinationBuilder: () => _destinationFor(subject),
                  );
                }, childCount: SubjectType.values.length),
              ),
            ),

            // Saved Bookmarks Quick Strip (if any)
            if (bookmarks.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'BOOKMARKED',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: bookmarks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final id = bookmarks.elementAt(idx);
                        final topic = repo.getById(id);
                        if (topic == null) return const SizedBox.shrink();
                        return InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          onTap: () => showOneGoSheet(context, topic),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  resolveAppIcon(topic.iconKey),
                                  size: 13,
                                  color: AppColors.accentBright,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  topic.title,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SubjectCanvasCard extends StatelessWidget {
  const _SubjectCanvasCard({
    required this.subject,
    required this.topicCount,
    required this.destinationBuilder,
  });

  final SubjectType subject;
  final int topicCount;
  final Widget Function() destinationBuilder;

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 340),
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: AppColors.surface,
      openColor: AppColors.background,
      middleColor: AppColors.background,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      openBuilder: (_, _) => destinationBuilder(),
      closedBuilder: (context, openContainer) => InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          openContainer();
        },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      resolveAppIcon(subject.iconKey),
                      size: 19,
                      color: AppColors.accentBright,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '$topicCount',
                      style: AppText.monoMeta(
                        size: 11,
                        color: AppColors.textSecondary,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                subject.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subject.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
