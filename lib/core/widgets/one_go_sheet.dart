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

/// Opens the Universal "One-Go" reader sheet with Newsreader serif editorial lead,
/// Plus Jakarta Sans titles, JetBrains Mono data, and live reading progress bar.
Future<void> showOneGoSheet(BuildContext context, TopicItem topic) async {
  HapticFeedback.lightImpact();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.74),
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
  double _readProgress = 0.0;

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
      _readProgress = 0.0;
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

    final wikiQuery = _topic.meta['isLiveWiki'] == true
        ? _topic.title
        : _topic.title.replaceAll('Human ', '');
    final wikiAsync = ref.watch(wikiSummaryProvider(wikiQuery));
    final wikiImage =
        _topic.meta['imageUrl']?.toString() ??
        wikiAsync.valueOrNull?.thumbnailUrl;
    final wikiExtract = wikiAsync.valueOrNull?.extract;

    return DraggableScrollableSheet(
      initialChildSize: 0.91,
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
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.7),
            ),
          ),
          child: Column(
            children: [
              // Grab handle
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

              // Sticky Masthead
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
                          const SizedBox(height: 5),
                          Text(
                            _topic.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(
                              size: 23,
                              weight: FontWeight.w800,
                              letterSpacing: -0.65,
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

              // Live thin scroll-reading progress indicator
              Stack(
                children: [
                  Container(height: 1, color: AppColors.border),
                  FractionallySizedBox(
                    widthFactor: _readProgress.clamp(0.0, 1.0),
                    child: Container(
                      height: 1.5,
                      color: AppColors.subjectTint(_topic.subject),
                    ),
                  ),
                ],
              ),

              // Scrollable editorial reading surface
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.maxScrollExtent > 0) {
                      final next = (notification.metrics.pixels /
                              notification.metrics.maxScrollExtent)
                          .clamp(0.0, 1.0);
                      if ((next - _readProgress).abs() > 0.015) {
                        setState(() => _readProgress = next);
                      }
                    }
                    return false;
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: ListView(
                      key: ValueKey(_topic.id),
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 44),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        if (wikiImage != null) ...[
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.borderSubtle,
                                width: 0.7,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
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
                          const SizedBox(height: 18),
                        ],

                        if (_topic.subtitle.isNotEmpty) ...[
                          Text(
                            _topic.subtitle.toUpperCase(),
                            style: AppText.monoMeta(
                              size: 10.5,
                              color: AppColors.textMuted,
                              weight: FontWeight.w600,
                              letterSpacing: 0.65,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Newsreader serif lead — Apple Books editorial polish!
                        Text(
                          _topic.tldr,
                          style: AppText.editorial(
                            size: 18.5,
                            weight: FontWeight.w400,
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),

                        // Element telemetry strip
                        if (_topic.atomicNumber != null) ...[
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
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
                                if (_topic.period != null &&
                                    _topic.group != null)
                                  _StatCell(
                                    label: 'POS',
                                    value:
                                        'P${_topic.period}·G${_topic.group}',
                                  ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 22),

                        // Segmented Depth Switcher
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: AppColors.borderSubtle,
                              width: 0.6,
                            ),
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
                                      vertical: 8.5,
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
                        const SizedBox(height: 16),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Text(
                            _topic.levels.forLevel(depth),
                            key: ValueKey('${_topic.id}_${depth.key}'),
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                              height: 1.66,
                            ),
                          ),
                        ),

                        // Equations & Flow
                        if (_topic.latexFormulas.isNotEmpty ||
                            _topic.flowsOrFormulas.isNotEmpty) ...[
                          const SizedBox(height: 26),
                          const Divider(height: 0.5),
                          const SizedBox(height: 20),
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
                              dividerIndent: 44,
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
                                          width: 24,
                                          child: Text(
                                            '0${i + 1}',
                                            style: AppText.monoMeta(
                                              size: 11.5,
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
                                              height: 1.44,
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
                          const SizedBox(height: 26),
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
                                      height: 1.46,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],

                        // Common Mistakes / Disorders
                        if (_topic.disordersOrMistakes.isNotEmpty) ...[
                          const SizedBox(height: 26),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                            height: 1.44,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],

                        // Live Wikipedia Context Block
                        if (_topic.meta['isLiveWiki'] != true &&
                            wikiExtract != null &&
                            wikiExtract.isNotEmpty) ...[
                          const SizedBox(height: 26),
                          Row(
                            children: [
                              const FaIcon(
                                FontAwesomeIcons.wikipediaW,
                                size: 11.5,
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
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.borderSubtle,
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              wikiExtract,
                              style: AppText.editorial(
                                size: 15,
                                color: AppColors.textSecondary,
                                height: 1.56,
                              ),
                            ),
                          ),
                        ],

                        // Related Topics
                        if (related.isNotEmpty) ...[
                          const SizedBox(height: 26),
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
                                          rel.subjectType.label
                                              .split(' ')
                                              .first,
                                          style: AppText.monoMeta(
                                            size: 11,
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
                          const SizedBox(height: 28),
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
          border: Border.all(
            color: active ? Colors.transparent : AppColors.borderSubtle,
            width: 0.7,
          ),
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
            style: AppText.monoMeta(
              size: 9,
              weight: FontWeight.w600,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.monoMeta(
              size: 13,
              color: AppColors.textPrimary,
              weight: FontWeight.w700,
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderSubtle, width: 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Q0${questionIndex + 1}',
                style: AppText.monoMeta(
                  size: 11,
                  color: AppColors.textMuted,
                  weight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              if (solved)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.check,
                      size: 10,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'SOLVED',
                      style: AppText.monoMeta(
                        size: 10,
                        color: AppColors.success,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            mcq.question,
            style: AppText.display(
              size: 15,
              weight: FontWeight.w700,
              letterSpacing: -0.2,
              height: 1.38,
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
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: answered && i == mcq.correctIndex
                            ? AppColors.success
                            : AppColors.surfaceActive,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: AppText.monoMeta(
                            size: 11,
                            color: answered && i == mcq.correctIndex
                                ? Colors.black
                                : AppColors.textSecondary,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        mcq.options[i],
                        style: TextStyle(
                          fontSize: 13.5,
                          color: answered &&
                                  i != mcq.correctIndex &&
                                  selectedOption != i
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
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  isCorrect ? 'CORRECT' : 'INCORRECT',
                  style: AppText.monoMeta(
                    size: 11,
                    weight: FontWeight.w700,
                    letterSpacing: 0.5,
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
            const SizedBox(height: 4),
            Text(
              mcq.explanation,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.44,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
