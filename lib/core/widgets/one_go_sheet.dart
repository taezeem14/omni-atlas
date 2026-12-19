import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/topic_model.dart';
import '../state/app_providers.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'latex_block.dart';
import 'subject_badge.dart';

/// Opens the Universal "One-Go" Topic Sheet for any topic across all subjects.
Future<void> showOneGoSheet(BuildContext context, TopicItem topic) async {
  HapticFeedback.lightImpact();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionAnimationController: AnimationController(
      vsync: Navigator.of(context),
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 220),
    ),
    builder: (_) => OneGoSheet(initialTopic: topic),
  );
}

class OneGoSheet extends ConsumerStatefulWidget {
  const OneGoSheet({super.key, required this.initialTopic});

  final TopicItem initialTopic;

  @override
  ConsumerState<OneGoSheet> createState() => _OneGoSheetState();
}

class _OneGoSheetState extends ConsumerState<OneGoSheet> {
  late TopicItem _topic;
  final Map<int, int> _selectedAnswers = {};
  final ScrollController _scrollResetFallback = ScrollController();

  @override
  void initState() {
    super.initState();
    _topic = widget.initialTopic;
  }

  @override
  void dispose() {
    final speakingId = ref.read(speakingTopicIdProvider);
    if (speakingId == _topic.id) {
      ref.read(ttsServiceProvider).stop();
      // Schedule provider reset safely outside dispose widget lifecycle
      Future.microtask(() {
        try {
          if (ref.read(speakingTopicIdProvider) == _topic.id) {
            ref.read(speakingTopicIdProvider.notifier).state = null;
          }
        } catch (_) {
          // Container may already be disposed in tests.
        }
      });
    }
    _scrollResetFallback.dispose();
    super.dispose();
  }

  void _jumpToTopic(TopicItem next) {
    HapticFeedback.selectionClick();
    final speakingId = ref.read(speakingTopicIdProvider);
    if (speakingId == _topic.id) {
      ref.read(ttsServiceProvider).stop();
      ref.read(speakingTopicIdProvider.notifier).state = null;
    }
    setState(() {
      _topic = next;
      _selectedAnswers.clear();
    });
  }

  Future<void> _toggleTts(DepthLevel depth) async {
    HapticFeedback.lightImpact();
    final tts = ref.read(ttsServiceProvider);
    final speakingNotifier = ref.read(speakingTopicIdProvider.notifier);

    if (ref.read(speakingTopicIdProvider) == _topic.id) {
      await tts.stop();
      if (mounted) speakingNotifier.state = null;
      return;
    }

    speakingNotifier.state = _topic.id;
    final speechText = [
      _topic.title,
      _topic.subtitle,
      _topic.tldr,
      _topic.levels.forLevel(depth),
    ].join('. ');

    await tts.speak(
      speechText,
      onFinished: () {
        if (mounted && ref.read(speakingTopicIdProvider) == _topic.id) {
          speakingNotifier.state = null;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final depth = ref.watch(depthLevelProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final isBookmarked = bookmarks.contains(_topic.id);
    final isSpeaking = ref.watch(speakingTopicIdProvider) == _topic.id;
    final repo = ref.watch(topicRepositoryProvider);
    final related = repo.getRelated(_topic.relatedIds);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.52,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            border: Border(
              top: BorderSide(color: AppColors.borderStrong, width: 1),
              left: BorderSide(color: AppColors.border, width: 1),
              right: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Column(
            children: [
              // Grab handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),

              // Sticky Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: _topic.elementSymbol != null
                            ? Text(
                                _topic.elementSymbol!,
                                style: AppText.monoMeta(
                                  size: 16,
                                  color: AppColors.elementCategoryColor(
                                    _topic.category,
                                  ),
                                  weight: FontWeight.w700,
                                ),
                              )
                            : Icon(
                                resolveAppIcon(_topic.iconKey),
                                size: 20,
                                color: AppColors.accentBright,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SubjectBadge(
                                subject: _topic.subjectType,
                                labelOverride:
                                    _topic.system ??
                                    _topic.era ??
                                    (_topic.atomicNumber != null
                                        ? 'Atomic #${_topic.atomicNumber}'
                                        : null),
                              ),
                              if (_topic.yearLabel != null) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _topic.yearLabel!,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.monoMeta(
                                      size: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _topic.title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (_topic.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              _topic.subtitle,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // TTS Play / Stop
                    _HeaderIconButton(
                      icon: isSpeaking
                          ? LucideIcons.square
                          : LucideIcons.volume2,
                      tooltip: isSpeaking ? 'Stop reading' : 'Read aloud',
                      active: isSpeaking,
                      onPressed: () => _toggleTts(depth),
                    ),
                    const SizedBox(width: 4),
                    // Bookmark toggle
                    _HeaderIconButton(
                      icon: isBookmarked
                          ? LucideIcons.bookmarkCheck
                          : LucideIcons.bookmark,
                      tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                      active: isBookmarked,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(bookmarksProvider.notifier)
                            .toggle(_topic.id);
                      },
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Scrollable Content Body
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: ListView(
                    key: ValueKey(_topic.id),
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // TL;DR Card
                      _SectionCard(
                        icon: LucideIcons.sparkles,
                        title: 'TL;DR',
                        accent: true,
                        child: Text(
                          _topic.tldr,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.textPrimary,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      if (_topic.electronConfig != null ||
                          _topic.atomicMass != null) ...[
                        const SizedBox(height: 12),
                        _ElementStatsStrip(topic: _topic),
                      ],

                      const SizedBox(height: 14),

                      // 3-Level Depth Switcher
                      _DepthSegmentedBar(
                        selected: depth,
                        onSelected: (level) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(depthLevelProvider.notifier)
                              .setLevel(level);
                        },
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Text(
                            _topic.levels.forLevel(depth),
                            key: ValueKey('${_topic.id}_${depth.key}'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                              height: 1.62,
                            ),
                          ),
                        ),
                      ),

                      // LaTeX Equations + Step-by-Step Flows
                      if (_topic.latexFormulas.isNotEmpty ||
                          _topic.flowsOrFormulas.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _SectionCard(
                          icon: LucideIcons.workflow,
                          title: _topic.latexFormulas.isNotEmpty
                              ? 'Key Equations & Flow'
                              : 'Step-by-Step Flow',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (
                                var i = 0;
                                i < _topic.latexFormulas.length;
                                i++
                              ) ...[
                                LatexBlock(expression: _topic.latexFormulas[i]),
                                if (i < _topic.latexFormulas.length - 1 ||
                                    _topic.flowsOrFormulas.isNotEmpty)
                                  const SizedBox(height: 8),
                              ],
                              for (
                                var i = 0;
                                i < _topic.flowsOrFormulas.length;
                                i++
                              ) ...[
                                _BulletRow(
                                  index: i + 1,
                                  text: _topic.flowsOrFormulas[i],
                                  numbered: true,
                                ),
                                if (i < _topic.flowsOrFormulas.length - 1)
                                  const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // Quick Facts & Exam One-Liners
                      if (_topic.keyFacts.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _SectionCard(
                          icon: LucideIcons.lightbulb,
                          title: 'Quick Facts & Exam One-Liners',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (
                                var i = 0;
                                i < _topic.keyFacts.length;
                                i++
                              ) ...[
                                _BulletRow(text: _topic.keyFacts[i]),
                                if (i < _topic.keyFacts.length - 1)
                                  const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // Disorders / Common Mistakes
                      if (_topic.disordersOrMistakes.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _SectionCard(
                          icon: LucideIcons.triangleAlert,
                          title: _topic.subject == 'biology'
                              ? 'Common Disorders & Clinical Notes'
                              : 'Common Mistakes & Exam Traps',
                          iconColor: AppColors.warning,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (
                                var i = 0;
                                i < _topic.disordersOrMistakes.length;
                                i++
                              ) ...[
                                _BulletRow(
                                  text: _topic.disordersOrMistakes[i],
                                  dotColor: AppColors.warning,
                                ),
                                if (i < _topic.disordersOrMistakes.length - 1)
                                  const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // Cross-Subject Connected Topics
                      if (related.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.gitBranch,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'CONNECTED TOPICS',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: related.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, idx) {
                              final rel = related[idx];
                              return InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                onTap: () => _jumpToTopic(rel),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        resolveAppIcon(rel.iconKey),
                                        size: 14,
                                        color: AppColors.accentBright,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        rel.title,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        rel.subjectType.label.split(' ').first,
                                        style: AppText.monoMeta(
                                          size: 10.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        LucideIcons.arrowUpRight,
                                        size: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      // Quick-Fire MCQs
                      if (_topic.mcqs.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.circleCheck,
                              size: 14,
                              color: AppColors.accentBright,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'QUICK-FIRE MCQ',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.accentBright),
                            ),
                            const Spacer(),
                            Text(
                              '${_topic.mcqs.length} questions',
                              style: AppText.monoMeta(
                                size: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < _topic.mcqs.length; i++) ...[
                          _McqCard(
                            topicId: _topic.id,
                            questionIndex: i,
                            mcq: _topic.mcqs[i],
                            selectedOption: _selectedAnswers[i],
                            onSelect: (optionIdx) {
                              if (_selectedAnswers.containsKey(i)) return;
                              final isCorrect =
                                  optionIdx == _topic.mcqs[i].correctIndex;
                              if (isCorrect) {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(mcqProgressProvider.notifier)
                                    .markSolved(_topic.id, i);
                              } else {
                                HapticFeedback.heavyImpact();
                              }
                              setState(() {
                                _selectedAnswers[i] = optionIdx;
                              });
                            },
                            onRetry: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedAnswers.remove(i);
                              });
                            },
                          ),
                          if (i < _topic.mcqs.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: active ? AppColors.accentBorder : AppColors.border,
            ),
          ),
          child: Icon(
            icon,
            size: 17,
            color: active ? AppColors.accentBright : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DepthSegmentedBar extends StatelessWidget {
  const _DepthSegmentedBar({required this.selected, required this.onSelected});

  final DepthLevel selected;
  final ValueChanged<DepthLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: DepthLevel.values.map((level) {
          final isSelected = level == selected;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentSoft
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accentBorder
                        : Colors.transparent,
                  ),
                ),
                child: Text(
                  level.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.accentBright
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ElementStatsStrip extends StatelessWidget {
  const _ElementStatsStrip({required this.topic});

  final TopicItem topic;

  @override
  Widget build(BuildContext context) {
    final items = <({String label, String value})>[
      if (topic.atomicNumber != null)
        (label: 'ATOMIC NO.', value: '${topic.atomicNumber}'),
      if (topic.atomicMass != null)
        (label: 'MASS (u)', value: topic.atomicMass!),
      if (topic.electronConfig != null)
        (label: 'CONFIG', value: topic.electronConfig!),
      if (topic.period != null && topic.group != null)
        (label: 'POS', value: 'P${topic.period} · G${topic.group}'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: items
            .map(
              (entry) => Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.label,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.monoMeta(
                        size: 12.5,
                        color: AppColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.accent = false,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final bool accent;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent ? AppColors.accentSoft : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: accent ? AppColors.accentBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 14,
                color:
                    iconColor ??
                    (accent ? AppColors.accentBright : AppColors.textSecondary),
              ),
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color:
                      iconColor ??
                      (accent
                          ? AppColors.accentBright
                          : AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.text,
    this.index,
    this.numbered = false,
    this.dotColor,
  });

  final String text;
  final int? index;
  final bool numbered;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (numbered && index != null)
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(top: 1, right: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                '$index',
                style: AppText.monoMeta(
                  size: 10.5,
                  color: AppColors.accentBright,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          )
        else
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: 8, right: 10, left: 4),
            decoration: BoxDecoration(
              color: dotColor ?? AppColors.accentBright,
              shape: BoxShape.circle,
            ),
          ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textPrimary,
              height: 1.48,
            ),
          ),
        ),
      ],
    );
  }
}

class _McqCard extends ConsumerWidget {
  const _McqCard({
    required this.topicId,
    required this.questionIndex,
    required this.mcq,
    required this.selectedOption,
    required this.onSelect,
    required this.onRetry,
  });

  final String topicId;
  final int questionIndex;
  final McqQuestion mcq;
  final int? selectedOption;
  final ValueChanged<int> onSelect;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final solvedKeys = ref.watch(mcqProgressProvider);
    final isPreviouslySolved = solvedKeys.contains(
      McqProgressNotifier.keyFor(topicId, questionIndex),
    );
    final answered = selectedOption != null;
    final isCorrect = answered && selectedOption == mcq.correctIndex;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: answered
              ? (isCorrect
                    ? AppColors.success.withValues(alpha: 0.45)
                    : AppColors.danger.withValues(alpha: 0.45))
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Q${questionIndex + 1}',
                style: AppText.monoMeta(
                  size: 11,
                  color: AppColors.accentBright,
                  weight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (isPreviouslySolved)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      LucideIcons.check,
                      size: 12,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Solved',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            mcq.question,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < mcq.options.length; i++) ...[
            _McqOptionTile(
              label: mcq.options[i],
              letter: String.fromCharCode(65 + i),
              isSelected: selectedOption == i,
              isCorrect: i == mcq.correctIndex,
              revealResult: answered,
              onTap: () => onSelect(i),
            ),
            if (i < mcq.options.length - 1) const SizedBox(height: 6),
          ],
          if (answered) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCorrect ? AppColors.successSoft : AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect ? LucideIcons.circleCheck : LucideIcons.x,
                        size: 14,
                        color: isCorrect ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isCorrect ? 'Correct!' : 'Not quite',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isCorrect
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                      if (!isCorrect) ...[
                        const Spacer(),
                        GestureDetector(
                          onTap: onRetry,
                          child: const Text(
                            'Try again',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mcq.explanation,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                      height: 1.42,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _McqOptionTile extends StatelessWidget {
  const _McqOptionTile({
    required this.label,
    required this.letter,
    required this.isSelected,
    required this.isCorrect,
    required this.revealResult,
    required this.onTap,
  });

  final String label;
  final String letter;
  final bool isSelected;
  final bool isCorrect;
  final bool revealResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surface;
    Color border = AppColors.border;
    Color textColor = AppColors.textPrimary;

    if (revealResult) {
      if (isCorrect) {
        bg = AppColors.successSoft;
        border = AppColors.success.withValues(alpha: 0.6);
      } else if (isSelected && !isCorrect) {
        bg = AppColors.dangerSoft;
        border = AppColors.danger.withValues(alpha: 0.6);
      } else {
        textColor = AppColors.textMuted;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: revealResult ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Text(
              letter,
              style: AppText.monoMeta(
                size: 11.5,
                color: revealResult && isCorrect
                    ? AppColors.success
                    : AppColors.textMuted,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 13.5, color: textColor, height: 1.3),
              ),
            ),
            if (revealResult && isCorrect)
              const Icon(
                LucideIcons.check,
                size: 14,
                color: AppColors.success,
              ),
          ],
        ),
      ),
    );
  }
}
