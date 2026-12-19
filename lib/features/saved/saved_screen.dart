import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final depth = ref.watch(depthLevelProvider);
    final solved = ref.watch(mcqProgressProvider);
    final wikiService = ref.watch(wikiServiceProvider);
    final totalMcqs = repo.totalMcqCount;
    final pct = totalMcqs == 0
        ? 0.0
        : (solved.length / totalMcqs).clamp(0.0, 1.0);

    final savedTopics = bookmarks
        .map(repo.getById)
        .whereType<TopicItem>()
        .toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'YOUR LIBRARY',
              style: AppText.monoMeta(
                size: 10.5,
                weight: FontWeight.w600,
                letterSpacing: 0.7,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text('Saved', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 18),

            // Mastery Progress Card
            Container(
              padding: const EdgeInsets.all(16),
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
                        'MCQ MASTERY',
                        style: AppText.monoMeta(
                          size: 10.5,
                          weight: FontWeight.w600,
                          letterSpacing: 0.65,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(pct * 100).round()}%',
                        style: AppText.monoMeta(
                          size: 13,
                          weight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: pct == 0 ? 0.015 : pct,
                      minHeight: 5,
                      backgroundColor: AppColors.surfaceElevated,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${solved.length} of $totalMcqs offline exam questions completed',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Bookmarks
            Text(
              'BOOKMARKED (${savedTopics.length})',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 10),
            if (savedTopics.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.borderSubtle, width: 0.7),
                ),
                child: Column(
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.bookmark,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No bookmarks yet',
                      style: AppText.display(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap the bookmark button in any reader sheet to save topics for quick revision.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              GroupedCard(
                dividerIndent: 62,
                children: [
                  for (final topic in savedTopics)
                    InkWell(
                      onTap: () => showOneGoSheet(context, topic),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            SubjectIconTile(
                              icon: resolveAppIcon(topic.iconKey),
                              color: AppColors.subjectTint(topic.subject),
                              size: 32,
                              iconSize: 14,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    topic.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    topic.subjectType.label,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(bookmarksProvider.notifier)
                                    .toggle(topic.id);
                              },
                              icon: const FaIcon(
                                FontAwesomeIcons.solidBookmark,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

            const SizedBox(height: 28),

            Text('PREFERENCES', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 10),
            GroupedCard(
              dividerIndent: 16,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Default Reading Depth',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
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
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Typography',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Jakarta · Inter · Newsreader',
                        style: AppText.monoMeta(
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    await wikiService.clearCache();
                    if (!context.mounted) return;
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cleared cached Wikipedia articles.'),
                        backgroundColor: AppColors.surfaceElevated,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Clear Wikipedia Cache',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${wikiService.cachedEntryCount} saved',
                          style: AppText.monoMeta(
                            size: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            Center(
              child: Text(
                'OmniAtlas v2.1 · Offline + Wikipedia + Open Trivia DB',
                style: AppText.monoMeta(size: 11, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
