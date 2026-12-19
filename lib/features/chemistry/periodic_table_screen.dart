import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../home/global_search_sheet.dart';

class PeriodicTableScreen extends ConsumerStatefulWidget {
  const PeriodicTableScreen({super.key});

  @override
  ConsumerState<PeriodicTableScreen> createState() =>
      _PeriodicTableScreenState();
}

class _PeriodicTableScreenState extends ConsumerState<PeriodicTableScreen> {
  static const List<String> _categories = [
    'all',
    'alkali',
    'alkaline',
    'nonmetal',
    'metalloid',
    'post_transition',
    'halogen',
    'noble_gas',
  ];

  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final chemTopics = repo.getBySubject(SubjectType.chemistry.id);

    final elements =
        chemTopics.where((t) => t.atomicNumber != null).toList()
          ..sort((a, b) => a.atomicNumber!.compareTo(b.atomicNumber!));
    final concepts = chemTopics
        .where((t) => t.atomicNumber == null)
        .toList(growable: false);

    // Map period-group coordinates to element for an authentic 18-column grid.
    final gridMap = <String, TopicItem>{
      for (final el in elements)
        if (el.period != null && el.group != null)
          '${el.period}_${el.group}': el,
    };

    final filteredElements = _selectedCategory == 'all'
        ? elements
        : elements
              .where((e) => e.category == _selectedCategory)
              .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemistry Lab'),
        actions: [
          IconButton(
            tooltip: 'Search topics',
            onPressed: () => showGlobalSearchSheet(context),
            icon: const Icon(LucideIcons.search, size: 19),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          physics: const BouncingScrollPhysics(),
          children: [
            // Category filter strip
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = _categories[idx];
                  final selected = cat == _selectedCategory;
                  final dotColor = cat == 'all'
                      ? AppColors.accentBright
                      : AppColors.elementCategoryColor(cat);
                  final label = cat == 'all'
                      ? 'All Elements'
                      : AppColors.elementCategoryLabel(cat);

                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(label),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCategory = cat);
                    },
                    selectedColor: AppColors.surfaceElevated,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected
                          ? dotColor.withValues(alpha: 0.7)
                          : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Authentic Scrollable 18-Column Periodic Table (Periods 1–4, H–Ca)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'PERIODIC TABLE · H TO CA (1–20)',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const Spacer(),
                  const Text(
                    'Scroll ↔',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Group headers 1..18
                    Row(
                      children: List.generate(18, (colIdx) {
                        return Container(
                          width: 52,
                          margin: const EdgeInsets.only(right: 4, bottom: 6),
                          child: Text(
                            '${colIdx + 1}',
                            textAlign: TextAlign.center,
                            style: AppText.monoMeta(
                              size: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        );
                      }),
                    ),
                    // Periods 1..4
                    for (var period = 1; period <= 4; period++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: List.generate(18, (colIdx) {
                            final group = colIdx + 1;
                            final el = gridMap['${period}_$group'];
                            if (el == null) {
                              return const SizedBox(width: 56, height: 60);
                            }
                            final matches =
                                _selectedCategory == 'all' ||
                                el.category == _selectedCategory;
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: _PeriodicTile(
                                element: el,
                                highlighted: matches,
                                onTap: () => showOneGoSheet(context, el),
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Core Reaction Concepts
            if (concepts.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'CORE REACTION CONCEPTS',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < concepts.length; i++) ...[
                      _ConceptCard(
                        topic: concepts[i],
                        onTap: () => showOneGoSheet(context, concepts[i]),
                      ),
                      if (i < concepts.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
            ],

            // Quick Element Index Grid (Filtered)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'ELEMENT INDEX (${filteredElements.length})',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.35,
                ),
                itemCount: filteredElements.length,
                itemBuilder: (context, idx) {
                  final el = filteredElements[idx];
                  final tint = AppColors.elementCategoryColor(el.category);
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => showOneGoSheet(context, el),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: tint.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: tint.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                el.elementSymbol ?? '',
                                style: AppText.monoMeta(
                                  size: 13.5,
                                  color: tint,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  el.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '#${el.atomicNumber} · ${el.atomicMass ?? ''} u',
                                  style: AppText.monoMeta(
                                    size: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodicTile extends StatelessWidget {
  const _PeriodicTile({
    required this.element,
    required this.highlighted,
    required this.onTap,
  });

  final TopicItem element;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = AppColors.elementCategoryColor(element.category);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: highlighted ? 1.0 : 0.22,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xs + 2),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 60,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: highlighted
                ? tint.withValues(alpha: 0.11)
                : AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.xs + 2),
            border: Border.all(
              color: highlighted
                  ? tint.withValues(alpha: 0.48)
                  : AppColors.border,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${element.atomicNumber}',
                style: AppText.monoMeta(
                  size: 9,
                  color: AppColors.textSecondary,
                ),
              ),
              Center(
                child: Text(
                  element.elementSymbol ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.0,
                    fontFeatures: AppText.tabular,
                  ),
                ),
              ),
              Center(
                child: Text(
                  element.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 7.5,
                    color: AppColors.textMuted,
                    height: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConceptCard extends StatelessWidget {
  const _ConceptCard({required this.topic, required this.onTap});

  final TopicItem topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.accentBorder),
              ),
              child: Icon(
                resolveAppIcon(topic.iconKey),
                size: 18,
                color: AppColors.accentBright,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    topic.tldr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
