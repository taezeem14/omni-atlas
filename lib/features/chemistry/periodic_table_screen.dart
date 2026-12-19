import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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

    final elements = chemTopics.where((t) => t.atomicNumber != null).toList()
      ..sort((a, b) => a.atomicNumber!.compareTo(b.atomicNumber!));
    final concepts = chemTopics
        .where((t) => t.atomicNumber == null)
        .toList(growable: false);

    final gridMap = <String, TopicItem>{
      for (final el in elements)
        if (el.period != null && el.group != null)
          '${el.period}_${el.group}': el,
    };

    final filtered = _selectedCategory == 'all'
        ? elements
        : elements
              .where((e) => e.category == _selectedCategory)
              .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chemistry'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => showGlobalSearchSheet(context),
            icon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 16),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          physics: const BouncingScrollPhysics(),
          children: [
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = _categories[idx];
                  final selected = cat == _selectedCategory;
                  final label = cat == 'all'
                      ? 'All'
                      : AppColors.elementCategoryLabel(cat);
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCategory = cat);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cat != 'all') ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: AppColors.elementCategoryColor(cat),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 12.5,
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

            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'PERIODIC TABLE · H TO CA',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(18, (col) {
                        return Container(
                          width: 52,
                          margin: const EdgeInsets.only(right: 4, bottom: 6),
                          child: Text(
                            '${col + 1}',
                            textAlign: TextAlign.center,
                            style: AppText.monoMeta(
                              size: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        );
                      }),
                    ),
                    for (var period = 1; period <= 4; period++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: List.generate(18, (col) {
                            final el = gridMap['${period}_${col + 1}'];
                            if (el == null) {
                              return const SizedBox(width: 56, height: 60);
                            }
                            final matches =
                                _selectedCategory == 'all' ||
                                el.category == _selectedCategory;
                            final tint = AppColors.elementCategoryColor(
                              el.category,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 160),
                                opacity: matches ? 1 : 0.2,
                                child: GestureDetector(
                                  onTap: () => showOneGoSheet(context, el),
                                  child: Container(
                                    width: 52,
                                    height: 60,
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: tint.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${el.atomicNumber}',
                                          style: AppText.monoMeta(
                                            size: 9,
                                            color: tint,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        Center(
                                          child: Text(
                                            el.elementSymbol ?? '',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                              height: 1.0,
                                            ),
                                          ),
                                        ),
                                        Center(
                                          child: Text(
                                            el.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 7.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            if (concepts.isNotEmpty) ...[
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'CORE CONCEPTS',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GroupedCard(
                  dividerIndent: 58,
                  children: [
                    for (final c in concepts)
                      InkWell(
                        onTap: () => showOneGoSheet(context, c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              SubjectIconTile(
                                icon: resolveAppIcon(c.iconKey),
                                color: AppColors.subjectTint('chemistry'),
                                size: 32,
                                iconSize: 14,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      c.tldr,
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
              ),
            ],

            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'ELEMENTS (${filtered.length})',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GroupedCard(
                dividerIndent: 58,
                children: [
                  for (final el in filtered)
                    InkWell(
                      onTap: () => showOneGoSheet(context, el),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.elementCategoryColor(
                                  el.category,
                                ).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  el.elementSymbol ?? '',
                                  style: AppText.monoMeta(
                                    size: 13.5,
                                    color: AppColors.elementCategoryColor(
                                      el.category,
                                    ),
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                el.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '#${el.atomicNumber} · ${el.atomicMass ?? ''} u',
                              style: AppText.monoMeta(
                                size: 12.5,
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
            ),
          ],
        ),
      ),
    );
  }
}
