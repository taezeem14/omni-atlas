import 'dart:async';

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

/// Instant hybrid search sheet: offline library + live Wikipedia search.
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
    barrierColor: Colors.black.withValues(alpha: 0.72),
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
  Timer? _debounce;
  List<WikiSearchHit> _wikiHits = const [];
  bool _wikiLoading = false;
  late bool _bookmarksOnly;
  String? _subjectFilter;

  @override
  void initState() {
    super.initState();
    _bookmarksOnly = widget.initialBookmarksOnly;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _wikiHits = const [];
        _wikiLoading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      setState(() => _wikiLoading = true);
      final hits = await ref.read(wikiServiceProvider).searchArticles(value);
      if (!mounted) return;
      setState(() {
        _wikiHits = hits;
        _wikiLoading = false;
      });
    });
  }

  Future<void> _openWikiHit(WikiSearchHit hit) async {
    HapticFeedback.lightImpact();
    final summary = await ref
        .read(wikiServiceProvider)
        .fetchSummary(hit.title);
    if (!mounted) return;
    final topic =
        summary?.toTopicItem() ??
        TopicItem(
          id: 'wiki_${hit.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
          subject: 'humanities',
          title: hit.title,
          subtitle: 'Wikipedia Reference',
          tldr: hit.snippet,
          iconKey: 'globe',
          levels: DepthLevels(
            eli5: hit.snippet,
            ncert: hit.snippet,
            pro: hit.snippet,
          ),
        );
    Navigator.of(context).pop();
    showOneGoSheet(context, topic);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final query = _controller.text;

    var localResults = repo.search(query, subjectFilter: _subjectFilter);
    if (_bookmarksOnly) {
      localResults = localResults
          .where((t) => bookmarks.contains(t.id))
          .toList(growable: false);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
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
          ),
          child: Column(
            children: [
              // Handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              // Spotlight Search Field
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: TextField(
                          controller: _controller,
                          autofocus: !widget.initialBookmarksOnly,
                          onChanged: _onQueryChanged,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search library or any Wikipedia topic…',
                            hintStyle: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14.5,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 12, right: 8),
                              child: FaIcon(
                                FontAwesomeIcons.magnifyingGlass,
                                size: 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _controller.clear();
                                      _onQueryChanged('');
                                    },
                                    icon: const FaIcon(
                                      FontAwesomeIcons.circleXmark,
                                      size: 15,
                                      color: AppColors.textMuted,
                                    ),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.link,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Filter Strip
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _FilterPill(
                      label: 'All',
                      selected: _subjectFilter == null && !_bookmarksOnly,
                      onTap: () => setState(() {
                        _subjectFilter = null;
                        _bookmarksOnly = false;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Saved',
                      selected: _bookmarksOnly,
                      onTap: () =>
                          setState(() => _bookmarksOnly = !_bookmarksOnly),
                    ),
                    for (final s in SubjectType.values) ...[
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: s.label.split(' ').first,
                        selected: _subjectFilter == s.id,
                        onTap: () => setState(
                          () => _subjectFilter = _subjectFilter == s.id
                              ? null
                              : s.id,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 10),
              const Divider(height: 0.5),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Local Offline Matches
                    Text(
                      'LIBRARY (${localResults.length})',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    if (localResults.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'No matching offline topics.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    else
                      GroupedCard(
                        dividerIndent: 58,
                        children: [
                          for (final topic in localResults)
                            InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                showOneGoSheet(context, topic);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 11,
                                ),
                                child: Row(
                                  children: [
                                    SubjectIconTile(
                                      icon: resolveAppIcon(topic.iconKey),
                                      color: AppColors.subjectTint(
                                        topic.subject,
                                      ),
                                      size: 32,
                                      iconSize: 14,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            topic.title,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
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

                    // Live Wikipedia Results
                    if (query.trim().length >= 2) ...[
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            'WIKIPEDIA LIVE',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(width: 8),
                          if (_wikiLoading)
                            const SizedBox(
                              width: 11,
                              height: 11,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (!_wikiLoading && _wikiHits.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'No live Wikipedia hits (or device is offline).',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        )
                      else if (_wikiHits.isNotEmpty)
                        GroupedCard(
                          dividerIndent: 52,
                          children: [
                            for (final hit in _wikiHits)
                              InkWell(
                                onTap: () => _openWikiHit(hit),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  child: Row(
                                    children: [
                                      const SubjectIconTile(
                                        icon: FontAwesomeIcons.wikipediaW,
                                        color: Color(0xFF2C2C30),
                                        size: 30,
                                        iconSize: 13,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              hit.title,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              hit.snippet,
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
                                      const SizedBox(width: 6),
                                      const FaIcon(
                                        FontAwesomeIcons.arrowUpRightFromSquare,
                                        size: 11,
                                        color: AppColors.link,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ],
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.onPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
