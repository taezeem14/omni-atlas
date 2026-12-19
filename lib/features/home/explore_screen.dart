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

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final PageController _heroController = PageController(viewportFraction: 1.0);
  int _heroPage = 0;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  String _formattedDate() {
    final now = DateTime.now();
    return '${_weekdays[now.weekday - 1].toUpperCase()} · ${now.day} ${_months[now.month - 1].toUpperCase()}';
  }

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
  Widget build(BuildContext context) {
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
            // Editorial Date + Masthead Header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formattedDate(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.monoMeta(
                              size: 10.5,
                              weight: FontWeight.w600,
                              letterSpacing: 0.7,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'OmniAtlas',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.displaySmall?.copyWith(fontSize: 28),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _MasteryPill(solved: solvedMcqs.length, total: totalMcqs),
                    const SizedBox(width: 8),
                    _CircleIconButton(
                      icon: FontAwesomeIcons.magnifyingGlass,
                      onTap: () => showGlobalSearchSheet(context),
                    ),
                  ],
                ),
              ),
            ),

            // Spotlight Search Bar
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
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderSubtle,
                        width: 0.7,
                      ),
                    ),
                    child: Row(
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.magnifyingGlass,
                          size: 13.5,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Search library & Wikipedia…',
                            style: TextStyle(
                              fontSize: 14.5,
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
                            color: AppColors.surfaceActive,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '⌘K',
                            style: AppText.monoMeta(
                              size: 10,
                              color: AppColors.textSecondary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Swipeable Live Wikipedia "On This Day" Carousel
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverToBoxAdapter(
                child: onThisDayAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return _OfflineSpotlightCard(
                        topic:
                            repo.getById('hum_scientific_revolution') ??
                            repo.allTopics.first,
                      );
                    }
                    final slides = events.take(4).toList(growable: false);
                    return Column(
                      children: [
                        SizedBox(
                          height: 204,
                          child: PageView.builder(
                            controller: _heroController,
                            itemCount: slides.length,
                            onPageChanged: (i) =>
                                setState(() => _heroPage = i),
                            itemBuilder: (_, idx) =>
                                _OnThisDayHeroCard(event: slides[idx]),
                          ),
                        ),
                        if (slides.length > 1) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(slides.length, (i) {
                              final active = i == _heroPage;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: active ? 16 : 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted.withValues(
                                          alpha: 0.45,
                                        ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ],
                    );
                  },
                  loading: () => const _HeroSkeleton(),
                  error: (_, _) => _OfflineSpotlightCard(
                    topic:
                        repo.getById('hum_scientific_revolution') ??
                        repo.allTopics.first,
                  ),
                ),
              ),
            ),

            // Section: Essential Topics Strip
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      'Essential Reading',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '$totalMcqs MCQs',
                      style: AppText.monoMeta(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 132,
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

            // Section: Subject Canvases
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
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
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Browse all',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.link,
                            ),
                          ),
                          SizedBox(width: 4),
                          FaIcon(
                            FontAwesomeIcons.chevronRight,
                            size: 10,
                            color: AppColors.link,
                          ),
                        ],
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
                  dividerIndent: 62,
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

            // Practice CTA Row
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverToBoxAdapter(
                child: GestureDetector(
                  onTap: () => ref.read(navIndexProvider.notifier).state = 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.borderSubtle,
                        width: 0.7,
                      ),
                    ),
                    child: Row(
                      children: [
                        const SubjectIconTile(
                          icon: FontAwesomeIcons.bolt,
                          color: Color(0xFF2563EB),
                          size: 32,
                          iconSize: 14,
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Daily Live Trivia',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Open Trivia DB · ${solvedMcqs.length}/$totalMcqs offline mastered',
                                style: AppText.monoMeta(
                                  size: 11.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const FaIcon(
                          FontAwesomeIcons.chevronRight,
                          size: 11,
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

class _MasteryPill extends StatelessWidget {
  const _MasteryPill({required this.solved, required this.total});

  final int solved;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.borderSubtle, width: 0.7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(
            FontAwesomeIcons.fire,
            size: 12,
            color: AppColors.warning,
          ),
          const SizedBox(width: 6),
          Text(
            '$solved/$total',
            style: AppText.monoMeta(
              size: 11.5,
              color: AppColors.textPrimary,
              weight: FontWeight.w600,
            ),
          ),
        ],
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
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderSubtle, width: 0.7),
        ),
        child: Center(
          child: FaIcon(icon, size: 13.5, color: AppColors.textPrimary),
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
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderSubtle, width: 0.8),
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
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.42, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.16),
                    Colors.black.withValues(alpha: 0.56),
                    Colors.black.withValues(alpha: 0.93),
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
                          size: 10.5,
                          color: Colors.white.withValues(alpha: 0.88),
                          weight: FontWeight.w600,
                          letterSpacing: 0.7,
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
                    style: AppText.display(
                      size: 22,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    event.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.editorial(
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.86),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Read summary',
                        style: AppText.monoMeta(
                          size: 11,
                          color: AppColors.link,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const FaIcon(
                        FontAwesomeIcons.arrowRight,
                        size: 10,
                        color: AppColors.link,
                      ),
                    ],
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
          border: Border.all(color: AppColors.borderSubtle, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(topic.iconKey),
              color: tint,
              size: 36,
              iconSize: 16,
            ),
            const SizedBox(height: 14),
            Text(
              'FEATURED REFERENCE',
              style: AppText.monoMeta(
                size: 10.5,
                color: AppColors.textMuted,
                weight: FontWeight.w600,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              topic.title,
              style: AppText.display(
                size: 22,
                weight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              topic.tldr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.editorial(
                size: 14.5,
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
      height: 204,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'SYNCING WIKIPEDIA FEED',
            style: AppText.monoMeta(
              size: 10.5,
              weight: FontWeight.w600,
              letterSpacing: 0.7,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'On This Day in History',
            style: AppText.display(
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTopicCard extends ConsumerWidget {
  const _QuickTopicCard({required this.topic});

  final TopicItem topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tint = AppColors.subjectTint(topic.subject);
    final wikiQuery = topic.title.replaceAll('Human ', '');
    final thumbUrl = ref.watch(wikiSummaryProvider(wikiQuery)).valueOrNull?.thumbnailUrl;

    return GestureDetector(
      onTap: () => showOneGoSheet(context, topic),
      child: Container(
        width: 174,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderSubtle, width: 0.7),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbUrl != null)
              Opacity(
                opacity: 0.28,
                child: Image.network(
                  thumbUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surface.withValues(alpha: 0.35),
                    AppColors.surface.withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SubjectIconTile(
                        icon: resolveAppIcon(topic.iconKey),
                        color: tint,
                        size: 28,
                        iconSize: 12.5,
                      ),
                      const Spacer(),
                      Text(
                        '${topic.mcqs.length}Q',
                        style: AppText.monoMeta(
                          size: 10.5,
                          color: AppColors.textMuted,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    topic.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(
                      size: 14.5,
                      weight: FontWeight.w700,
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    topic.subjectType.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.monoMeta(
                      size: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 0.5,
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            SubjectIconTile(
              icon: resolveAppIcon(subject.iconKey),
              color: AppColors.subjectTint(subject.id),
              size: 34,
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
                      fontSize: 15,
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
              style: AppText.monoMeta(
                size: 12.5,
                color: AppColors.textMuted,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const FaIcon(
              FontAwesomeIcons.chevronRight,
              size: 11,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
