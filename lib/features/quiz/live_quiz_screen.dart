import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/services/trivia_service.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';

/// Brilliant-style live quiz tab backed by Open Trivia DB API with offline fallback.
class LiveQuizScreen extends ConsumerStatefulWidget {
  const LiveQuizScreen({super.key});

  @override
  ConsumerState<LiveQuizScreen> createState() => _LiveQuizScreenState();
}

class _LiveQuizScreenState extends ConsumerState<LiveQuizScreen> {
  QuizCategory _category = TriviaService.categories.first;
  List<LiveQuizQuestion> _questions = const [];
  bool _loading = true;
  bool _usingOfflineFallback = false;
  int _index = 0;
  int? _selectedOption;
  int _score = 0;
  int _streak = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _loadRound();
  }

  Future<void> _loadRound() async {
    setState(() {
      _loading = true;
      _completed = false;
      _index = 0;
      _selectedOption = null;
      _score = 0;
      _streak = 0;
    });

    final live = await ref
        .read(triviaServiceProvider)
        .fetchQuestions(categoryId: _category.openTdbId, amount: 8);

    if (!mounted) return;

    if (live.isNotEmpty) {
      setState(() {
        _questions = live;
        _usingOfflineFallback = false;
        _loading = false;
      });
      return;
    }

    // Seamless fallback to bundled offline MCQs.
    final repo = ref.read(topicRepositoryProvider);
    final source = _category.subjectFallback != null
        ? repo.getBySubject(_category.subjectFallback!)
        : repo.allTopics;
    final pool = <LiveQuizQuestion>[
      for (final topic in source)
        for (final mcq in topic.mcqs)
          LiveQuizQuestion(
            question: mcq.question,
            category: topic.subjectType.label,
            difficulty: 'exam',
            options: mcq.options,
            correctIndex: mcq.correctIndex,
            explanation: mcq.explanation,
            isLive: false,
          ),
    ]..shuffle(Random());

    setState(() {
      _questions = pool.take(8).toList(growable: false);
      _usingOfflineFallback = true;
      _loading = false;
    });
  }

  void _answer(int optionIndex) {
    if (_selectedOption != null) return;
    final q = _questions[_index];
    final correct = optionIndex == q.correctIndex;
    if (correct) {
      HapticFeedback.lightImpact();
      _score++;
      _streak++;
    } else {
      HapticFeedback.heavyImpact();
      _streak = 0;
    }
    setState(() => _selectedOption = optionIndex);
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_index + 1 >= _questions.length) {
      setState(() => _completed = true);
    } else {
      setState(() {
        _index++;
        _selectedOption = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                children: [
                  Text('Quiz', style: Theme.of(context).textTheme.displaySmall),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _usingOfflineFallback
                                ? AppColors.warning
                                : AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _usingOfflineFallback ? 'Offline Bank' : 'Live API',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Category Pills (solid crisp white active pill)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const BouncingScrollPhysics(),
                itemCount: TriviaService.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = TriviaService.categories[idx];
                  final selected = cat.label == _category.label;
                  return GestureDetector(
                    onTap: () {
                      if (selected) return;
                      HapticFeedback.selectionClick();
                      setState(() => _category = cat);
                      _loadRound();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FaIcon(
                            resolveAppIcon(cat.iconKey),
                            size: 12,
                            color: selected
                                ? AppColors.onPrimary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Body
            Expanded(
              child: _loading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 14),
                          Text(
                            'Loading fresh questions…',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _questions.isEmpty
                  ? const Center(
                      child: Text(
                        'No questions available.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  : _completed
                  ? _ScoreSummary(
                      score: _score,
                      total: _questions.length,
                      onRestart: _loadRound,
                    )
                  : _buildQuestionView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionView() {
    final q = _questions[_index];
    final answered = _selectedOption != null;
    final progress = (_index + 1) / _questions.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress bar + counter
          Row(
            children: [
              Text(
                '${_index + 1} of ${_questions.length}',
                style: AppText.monoMeta(
                  size: 12.5,
                  color: AppColors.textSecondary,
                  weight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_streak >= 2)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.fire,
                      size: 12,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_streak streak',
                      style: AppText.monoMeta(
                        size: 12,
                        color: AppColors.warning,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppColors.surfaceElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 22),

          Text(
            '${q.category.toUpperCase()} · ${q.difficulty.toUpperCase()}',
            style: AppText.monoMeta(
              size: 11,
              color: AppColors.textMuted,
              weight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            q.question,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppColors.textPrimary,
              height: 1.32,
            ),
          ),

          const SizedBox(height: 22),

          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              itemCount: q.options.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final isSelected = _selectedOption == i;
                final isCorrect = i == q.correctIndex;

                Color bg = AppColors.surface;
                Color border = AppColors.border;
                Color labelColor = AppColors.textPrimary;

                if (answered) {
                  if (isCorrect) {
                    bg = AppColors.successSoft;
                    border = AppColors.success;
                  } else if (isSelected) {
                    bg = AppColors.dangerSoft;
                    border = AppColors.danger;
                  } else {
                    labelColor = AppColors.textMuted;
                  }
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: answered ? null : () => _answer(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: border,
                        width: answered && (isCorrect || isSelected) ? 1.4 : 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          String.fromCharCode(65 + i),
                          style: AppText.monoMeta(
                            size: 13,
                            color: answered && isCorrect
                                ? AppColors.success
                                : AppColors.textMuted,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            q.options[i],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: labelColor,
                              height: 1.32,
                            ),
                          ),
                        ),
                        if (answered && isCorrect)
                          const FaIcon(
                            FontAwesomeIcons.check,
                            size: 14,
                            color: AppColors.success,
                          )
                        else if (answered && isSelected && !isCorrect)
                          const FaIcon(
                            FontAwesomeIcons.xmark,
                            size: 14,
                            color: AppColors.danger,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          if (answered && q.explanation != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                q.explanation!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],

          if (answered)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: _next,
                child: Text(
                  _index + 1 >= _questions.length
                      ? 'View Score'
                      : 'Next Question',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScoreSummary extends StatelessWidget {
  const _ScoreSummary({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : ((score / total) * 100).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: FaIcon(
                  pct >= 70
                      ? FontAwesomeIcons.trophy
                      : FontAwesomeIcons.rotateRight,
                  size: 26,
                  color: pct >= 70 ? AppColors.warning : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '$score / $total',
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                color: AppColors.textPrimary,
                fontFeatures: AppText.tabular,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$pct% accuracy',
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: onRestart,
                child: const Text(
                  'Play Another Round',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
