import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/latex_block.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../home/global_search_sheet.dart';

class FormulaHubScreen extends ConsumerStatefulWidget {
  const FormulaHubScreen({super.key, required this.subject});

  final SubjectType subject;

  @override
  ConsumerState<FormulaHubScreen> createState() => _FormulaHubScreenState();
}

class _FormulaHubScreenState extends ConsumerState<FormulaHubScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final topics = repo.getBySubject(widget.subject.id);
    final tint = AppColors.subjectTint(widget.subject.id);

    final categories = <String>{
      'All',
      for (final topic in topics)
        if (topic.meta['category'] != null) topic.meta['category'].toString(),
    }.toList(growable: false);

    final filtered = _selectedCategory == 'All'
        ? topics
        : topics
              .where((t) => t.meta['category']?.toString() == _selectedCategory)
              .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.label),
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
        child: Column(
          children: [
            if (categories.length > 1)
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    final selected = cat == _selectedCategory;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCategory = cat);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                physics: const BouncingScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final topic = filtered[i];
                  return GestureDetector(
                    onTap: () => showOneGoSheet(context, topic),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SubjectIconTile(
                                icon: resolveAppIcon(topic.iconKey),
                                color: tint,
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
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.2,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      topic.subtitle,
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
                              const FaIcon(
                                FontAwesomeIcons.chevronRight,
                                size: 11,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                          if (topic.latexFormulas.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            LatexBlock(
                              expression: topic.latexFormulas.first,
                              fontSize: 15,
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            topic.tldr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.42,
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
