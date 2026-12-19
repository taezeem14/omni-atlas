import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/models/topic_model.dart';
import '../../core/services/wiki_service.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../biology/biology_canvas_screen.dart';
import '../chemistry/periodic_table_screen.dart';
import '../humanities/timeline_screen.dart';
import '../stem/formula_hub_screen.dart';
import 'global_search_sheet.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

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
    final onThisDayAsync = ref.watch(onThisDayProvider);
    final solvedMcqs = ref.watch(mcqProgressProvider);
    final totalMcqs = repo.totalMcqCount;

    final featuredIds = [
      'bio_heart',
      'chem_c',
      'phy_ohms_law',
      'math_quadratic',
      'cs_algorithms_bigo',
    ];
    final featuredTopics = featuredIds
        .map(repo.getById)
        .whereType<TopicItem>()
        .toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Apple Books–style Editorial Header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'OmniAtlas',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const Spacer(),
                    _CircleIconButton(
                      icon: FontAwesomeIcons.magnifyingGlass,
                      onTap: () => showGlobalSearchSheet(context),
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar (iOS Spotlight style)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverToBoxAdapter(
                child: GestureDetector(
                  onTap: () => showGlobalSearchSheet(context),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      children: [
                        FaIcon(
                          FontAwesomeIcons.magnifyingGlass,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search library & Wikipedia…',
                            style: TextStyle(
                              fontSize: 15,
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

            // Live Editorial Hero Card ("On This Day" from Wikipedia REST API)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverToBoxAdapter(
                child: onThisDayAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return _OfflineSpotlightCard(
                        topic: repo.getById('hum_scientific_revolution') ??
                            repo.allTopics.first,
                      );
                    }
                    return _OnThisDayHeroCard(event: events.first);
                  },
                  loading: () => const _HeroSkeleton(),
                  error: (_, _) => _OfflineSpotlightCard(
                    topic: repo.getById('hum_scientific_revolution') ??
                        repo.allTopics.first,
                  ),
                ),
              ),
            ),

            // Section: Quick Reference Strip
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      'Essential Topics',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '$totalMcqs MCQs',
                      style: AppText.monoMeta(
                        size: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: featuredTopics.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) =>
                      _QuickTopicCard(topic: featuredTopics[i]),
                ),
              ),
            ),

            // Section: Subject Canvases (Linear / iOS Inset Grouped List)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      'Canvases',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => ref.read(navIndexProvider.notifier).state = 1,
                      child: const Text(
                        'See all',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.link,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverToBoxAdapter(
                child: GroupedCard(
                  dividerIndent: 64,
                  children: [
                    for (final subject in SubjectType.values)
                      _SubjectRow(
                        subject: subject,
                        count: repo.countForSubject(subject.id),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _destinationFor(subject),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            // Progress Footnote Row
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverToBoxAdapter(
                child: GestureDetector(
                  onTap: () => ref.read(navIndexProvider.notifier).state = 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        const SubjectIconTile(
                          icon: FontAwesomeIcons.bolt,
                          color: AppColors.link,
                          size: 30,
                          iconSize: 14,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Practice with Live Trivia',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${solvedMcqs.length} of $totalMcqs offline questions mastered',
                                style: AppText.monoMeta(
                                  size: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const FaIcon(
                          FontAwesomeIcons.chevronRight,
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: AppColors.surfaceElevated,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: FaIcon(icon, size: 14, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _OnThisDayHeroCard extends ConsumerWidget {
  const _OnThisDayHeroCard({required this.event});

  final OnThisDayEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        final summary = await ref
            .read(wikiServiceProvider)
            .fetchSummary(event.articleTitle);
        if (!context.mounted) return;
        final item =
            summary?.toTopicItem(
              subject: 'humanities',
              yearLabel: '${event.year}',
            ) ??
            TopicItem(
              id: 'otd_${event.year}',
              subject: 'humanities',
              title: event.articleTitle.isNotEmpty
                  ? event.articleTitle
                  : 'On This Day · ${event.year}',
              subtitle: 'Historical Event · ${event.year}',
              tldr: event.text,
              iconKey: 'landmark',
              levels: DepthLevels(
                eli5: event.text,
                ncert: event.text,
                pro: event.text,
              ),
              meta: {'yearLabel': '${event.year}'},
            );
        showOneGoSheet(context, item);
      },
      child: Container(
        height: 186,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (event.thumbnailUrl != null)
              Image.network(
                event.thumbnailUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'ON THIS DAY · ${event.year}',
                        style: AppText.monoMeta(
                          size: 11,
                          color: AppColors.textPrimary.withValues(alpha: 0.85),
                          weight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.articleTitle.isNotEmpty
                        ? event.articleTitle
                        : 'Historical Milestone',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.82),
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineSpotlightCard extends StatelessWidget {
  const _OfflineSpotlightCard({required this.topic});

  final TopicItem topic;

  @override
  Widget build(BuildContext context) {
    final tint = AppColors.subjectTint(topic.subject);
    return GestureDetector(
      onTap: () => showOneGoSheet(context, topic),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(topic.iconKey),
              color: tint,
              size: 36,
              iconSize: 17,
            ),
            const SizedBox(height: 14),
            Text(
              'FEATURED REFERENCE',
              style: AppText.monoMeta(
                size: 11,
                color: AppColors.textMuted,
                weight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              topic.title,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              topic.tldr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 186,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'LOADING TODAY IN HISTORY…',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.textMuted,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Fetching live Wikipedia feed',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTopicCard extends StatelessWidget {
  const _QuickTopicCard({required this.topic});

  final TopicItem topic;

  @override
  Widget build(BuildContext context) {
    final tint = AppColors.subjectTint(topic.subject);
    return GestureDetector(
      onTap: () => showOneGoSheet(context, topic),
      child: Container(
        width: 162,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(topic.iconKey),
              color: tint,
              size: 28,
              iconSize: 13,
            ),
            const Spacer(),
            Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              topic.subjectType.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.subject,
    required this.count,
    required this.onTap,
  });

  final SubjectType subject;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(subject.iconKey),
              color: AppColors.subjectTint(subject.id),
              size: 32,
              iconSize: 15,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.label,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subject.tagline,
                    style: const TextStyle(
                      fontSize: 12.5,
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
