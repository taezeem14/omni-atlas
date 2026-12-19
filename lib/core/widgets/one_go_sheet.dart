import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/topic_model.dart';
import '../state/app_providers.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'latex_block.dart';
import 'subject_badge.dart';

/// Opens the redesigned Universal "One-Go" reader sheet (Apple Books / Linear style).
Future<void> showOneGoSheet(BuildContext context, TopicItem topic) async {
  HapticFeedback.lightImpact();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.72),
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
      Future.microtask(() {
        try {
          if (ref.read(speakingTopicIdProvider) == _topic.id) {
            ref.read(speakingTopicIdProvider.notifier).state = null;
          }
        } catch (_) {
          // Ignore if provider container already disposed.
        }
      });
    }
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
    final text = [
      _topic.title,
      _topic.subtitle,
      _topic.tldr,
      _topic.levels.forLevel(depth),
    ].join('. ');

    await tts.speak(
      text,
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

    // Enrich any topic live from Wikipedia REST API v1 (with local cache!).
    final wikiQuery = _topic.meta['isLiveWiki'] == true
        ? _topic.title
        : _topic.title.replaceAll('Human ', '');
    final wikiAsync = ref.watch(wikiSummaryProvider(wikiQuery));
    final wikiImage =
        _topic.meta['imageUrl']?.toString() ??
        wikiAsync.valueOrNull?.thumbnailUrl;
    final wikiExtract = wikiAsync.valueOrNull?.extract;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.55,
      maxChildSize: 0.97,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: Column(
            children: [
              // Minimal grab handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),

              // Clean sticky top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SubjectBadge(
                            subject: _topic.subjectType,
                            labelOverride:
                                _topic.system ??
                                _topic.era ??
                                (_topic.atomicNumber != null
                                    ? 'Element ${_topic.atomicNumber}'
                                    : null),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _topic.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _ReaderActionButton(
                      icon: isSpeaking
                          ? FontAwesomeIcons.stop
                          : FontAwesomeIcons.volumeHigh,
                      active: isSpeaking,
                      onTap: () => _toggleTts(depth),
                    ),
                    const SizedBox(width: 8),
                    if (_topic.meta['isLiveWiki'] != true) ...[
                      _ReaderActionButton(
                        icon: isBookmarked
                            ? FontAwesomeIcons.solidBookmark
                            : FontAwesomeIcons.bookmark,
                        active: isBookmarked,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(bookmarksProvider.notifier)
                              .toggle(_topic.id);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                    _ReaderActionButton(
                      icon: FontAwesomeIcons.xmark,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const Divider(height: 0.5),

              // Scrollable editorial content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: ListView(
                    key: ValueKey(_topic.id),
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Real Wikipedia lead image (when online/cached)
                      if (wikiImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.network(
                              wikiImage,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Subtitle & TL;DR editorial lead
                      if (_topic.subtitle.isNotEmpty) ...[
                        Text(
                          _topic.subtitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        _topic.tldr,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                          height: 1.48,
                          letterSpacing: -0.15,
                        ),
                      ),

                      // Element telemetry row (flat single surface)
                      if (_topic.atomicNumber != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            children: [
                              _StatCell(
                                label: 'ATOMIC',
                                value: '${_topic.atomicNumber}',
                              ),
                              _StatCell(
                                label: 'MASS',
                                value: '${_topic.atomicMass ?? '—'} u',
                              ),
                              _StatCell(
                                label: 'CONFIG',
                                value: _topic.electronConfig ?? '—',
                              ),
                              if (_topic.period != null && _topic.group != null)
                                _StatCell(
                                  label: 'POSITION',
                                  value: 'P${_topic.period} · G${_topic.group}',
                                ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Classic iOS/Linear Segmented Depth Switcher
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: DepthLevel.values.map((level) {
                            final selected = level == depth;
                            return Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  ref
                                      .read(depthLevelProvider.notifier)
                                      .setLevel(level);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.surfaceActive
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    level.label,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.textPrimary
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          _topic.levels.forLevel(depth),
                          key: ValueKey('${_topic.id}_${depth.key}'),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.62,
                          ),
                        ),
                      ),

                      // Key Equations & Flow
                      if (_topic.latexFormulas.isNotEmpty ||
                          _topic.flowsOrFormulas.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Divider(height: 0.5),
                        const SizedBox(height: 18),
                        Text(
                          _topic.latexFormulas.isNotEmpty
                              ? 'EQUATIONS & FLOW'
                              : 'STEP-BY-STEP FLOW',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 12),
                        for (final expr in _topic.latexFormulas) ...[
                          LatexBlock(expression: expr),
                          const SizedBox(height: 8),
                        ],
                        if (_topic.flowsOrFormulas.isNotEmpty)
                          GroupedCard(
                            dividerIndent: 42,
                            children: [
                              for (
                                var i = 0;
                                i < _topic.flowsOrFormulas.length;
                                i++
                              )
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        child: Text(
                                          '${i + 1}.',
                                          style: AppText.monoMeta(
                                            size: 13,
                                            color: AppColors.textMuted,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          _topic.flowsOrFormulas[i],
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                            height: 1.42,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                      ],

                      // Key Facts
                      if (_topic.keyFacts.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'KEY FACTS',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 10),
                        GroupedCard(
                          dividerIndent: 14,
                          children: [
                            for (final fact in _topic.keyFacts)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Text(
                                  fact,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],

                      // Common Mistakes / Disorders
                      if (_topic.disordersOrMistakes.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          _topic.subject == 'biology'
                              ? 'CLINICAL NOTES & DISORDERS'
                              : 'EXAM TRAPS & MISTAKES',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 10),
                        GroupedCard(
                          dividerIndent: 14,
                          children: [
                            for (final note in _topic.disordersOrMistakes)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 3),
                                      child: FaIcon(
                                        FontAwesomeIcons.triangleExclamation,
                                        size: 13,
                                        color: AppColors.warning,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        note,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                          height: 1.42,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],

                      // Live Wikipedia Context Block (for offline bundled topics)
                      if (_topic.meta['isLiveWiki'] != true &&
                          wikiExtract != null &&
                          wikiExtract.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            const FaIcon(
                              FontAwesomeIcons.wikipediaW,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'WIKIPEDIA SUMMARY',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Text(
                            wikiExtract,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],

                      // Related Topics
                      if (related.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'RELATED TOPICS',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 10),
                        GroupedCard(
                          dividerIndent: 56,
                          children: [
                            for (final rel in related)
                              InkWell(
                                onTap: () => _jumpToTopic(rel),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  child: Row(
                                    children: [
                                      SubjectIconTile(
                                        icon: resolveAppIcon(rel.iconKey),
                                        color: AppColors.subjectTint(
                                          rel.subject,
                                        ),
                                        size: 28,
                                        iconSize: 13,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          rel.title,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        rel.subjectType.label.split(' ').first,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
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
                              ),
                          ],
                        ),
                      ],

                      // Quick-Fire MCQs
                      if (_topic.mcqs.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        Text(
                          'CHECK UNDERSTANDING',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < _topic.mcqs.length; i++) ...[
                          _McqBlock(
                            topicId: _topic.id,
                            questionIndex: i,
                            mcq: _topic.mcqs[i],
                            selectedOption: _selectedAnswers[i],
                            onSelect: (opt) {
                              if (_selectedAnswers.containsKey(i)) return;
                              final isCorrect =
                                  opt == _topic.mcqs[i].correctIndex;
                              if (isCorrect) {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(mcqProgressProvider.notifier)
                                    .markSolved(_topic.id, i);
                              } else {
                                HapticFeedback.heavyImpact();
                              }
                              setState(() => _selectedAnswers[i] = opt);
                            },
                            onRetry: () =>
                                setState(() => _selectedAnswers.remove(i)),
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

class _ReaderActionButton extends StatelessWidget {
  const _ReaderActionButton({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceElevated,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: FaIcon(
            icon,
            size: 13,
            color: active ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.monoMeta(
              size: 13,
              color: AppColors.textPrimary,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _McqBlock extends ConsumerWidget {
  const _McqBlock({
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
    final solved = ref
        .watch(mcqProgressProvider)
        .contains(McqProgressNotifier.keyFor(topicId, questionIndex));
    final answered = selectedOption != null;
    final isCorrect = answered && selectedOption == mcq.correctIndex;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Q${questionIndex + 1}',
                style: AppText.monoMeta(
                  size: 11.5,
                  color: AppColors.textMuted,
                  weight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (solved)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.check,
                      size: 11,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Solved',
                      style: TextStyle(
                        fontSize: 11.5,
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
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < mcq.options.length; i++) ...[
            GestureDetector(
              onTap: answered ? null : () => onSelect(i),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: answered && i == mcq.correctIndex
                      ? AppColors.successSoft
                      : answered && selectedOption == i
                      ? AppColors.dangerSoft
                      : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + i),
                      style: AppText.monoMeta(
                        size: 12,
                        color: answered && i == mcq.correctIndex
                            ? AppColors.success
                            : AppColors.textMuted,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        mcq.options[i],
                        style: TextStyle(
                          fontSize: 13.5,
                          color: answered && i != mcq.correctIndex && selectedOption != i
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < mcq.options.length - 1) const SizedBox(height: 6),
          ],
          if (answered) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  isCorrect ? 'Correct' : 'Incorrect',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isCorrect ? AppColors.success : AppColors.danger,
                  ),
                ),
                const Spacer(),
                if (!isCorrect)
                  GestureDetector(
                    onTap: onRetry,
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.link,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              mcq.explanation,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
