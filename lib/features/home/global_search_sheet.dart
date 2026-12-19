import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';

/// Opens the instant Ctrl+K style multi-subject search overlay.
Future<void> showGlobalSearchSheet(
  BuildContext context, {
  bool initialBookmarksOnly = false,
}) async {
  HapticFeedback.lightImpact();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    builder: (_) =>
        GlobalSearchSheet(initialBookmarksOnly: initialBookmarksOnly),
  );
}

class GlobalSearchSheet extends ConsumerStatefulWidget {
  const GlobalSearchSheet({super.key, this.initialBookmarksOnly = false});

  final bool initialBookmarksOnly;

  @override
  ConsumerState<GlobalSearchSheet> createState() => _GlobalSearchSheetState();
}

class _GlobalSearchSheetState extends ConsumerState<GlobalSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  late bool _bookmarksOnly;
  String? _subjectFilter;

  @override
  void initState() {
    super.initState();
    _bookmarksOnly = widget.initialBookmarksOnly;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final query = _controller.text;

    var results = repo.search(query, subjectFilter: _subjectFilter);
    if (_bookmarksOnly) {
      results = results
          .where((topic) => bookmarks.contains(topic.id))
          .toList(growable: false);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            border: Border(
              top: BorderSide(color: AppColors.borderStrong),
              left: BorderSide(color: AppColors.border),
              right: BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(
            children: [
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.borderStrong),
                  ),
                  child: TextField(
                    controller: _controller,
                    autofocus: !widget.initialBookmarksOnly,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search organs, elements, formulas, eras…',
                      hintStyle: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        LucideIcons.search,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                              },
                              icon: const Icon(
                                LucideIcons.x,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),

              // Filter chips row
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _FilterPill(
                      label: 'Saved (${bookmarks.length})',
                      icon: LucideIcons.bookmark,
                      selected: _bookmarksOnly,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _bookmarksOnly = !_bookmarksOnly);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'All',
                      selected: _subjectFilter == null && !_bookmarksOnly,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _subjectFilter = null;
                          _bookmarksOnly = false;
                        });
                      },
                    ),
                    for (final s in SubjectType.values) ...[
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: s.label.split(' ').first,
                        selected: _subjectFilter == s.id,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _subjectFilter = _subjectFilter == s.id
                                ? null
                                : s.id;
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      '${results.length} ${results.length == 1 ? 'RESULT' : 'RESULTS'}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),

              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _bookmarksOnly
                                    ? LucideIcons.bookmark
                                    : LucideIcons.searchX,
                                size: 32,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _bookmarksOnly
                                    ? 'No bookmarked topics yet'
                                    : 'No matches found',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _bookmarksOnly
                                    ? 'Tap the bookmark icon inside any topic sheet to pin it here for offline revision.'
                                    : 'Try searching by symbol (Fe, Na, O), organ, formula, or year.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        physics: const BouncingScrollPhysics(),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final topic = results[index];
                          final isSaved = bookmarks.contains(topic.id);
                          return _SearchResultRow(
                            topic: topic,
                            isSaved: isSaved,
                            onTap: () {
                              Navigator.of(context).pop();
                              showOneGoSheet(context, topic);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.accentBorder : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 12,
                color: selected
                    ? AppColors.accentBright
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? AppColors.accentBright
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    required this.topic,
    required this.isSaved,
    required this.onTap,
  });

  final TopicItem topic;
  final bool isSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: topic.elementSymbol != null
                    ? Text(
                        topic.elementSymbol!,
                        style: AppText.monoMeta(
                          size: 14,
                          color: AppColors.elementCategoryColor(topic.category),
                          weight: FontWeight.w700,
                        ),
                      )
                    : Icon(
                        resolveAppIcon(topic.iconKey),
                        size: 18,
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
                      Flexible(
                        child: Text(
                          topic.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isSaved) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          LucideIcons.bookmarkCheck,
                          size: 13,
                          color: AppColors.accentBright,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    topic.tldr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                topic.subjectType.label.split(' ').first,
                style: AppText.monoMeta(
                  size: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
