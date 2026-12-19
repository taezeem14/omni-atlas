import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/latex_block.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../home/global_search_sheet.dart';

/// Filterable Formula & Concept Hub used for Physics, Mathematics, and CS & Languages.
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
            tooltip: 'Search topics',
            onPressed: () => showGlobalSearchSheet(context),
            icon: const Icon(LucideIcons.search, size: 19),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (categories.length > 1)
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = categories[idx];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCategory = cat);
                      },
                      selectedColor: AppColors.accentSoft,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected
                            ? AppColors.accentBorder
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.accentBright
                            : AppColors.textSecondary,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                physics: const BouncingScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final topic = filtered[index];
                  return _FormulaTopicCard(
                    topic: topic,
                    onTap: () => showOneGoSheet(context, topic),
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

class _FormulaTopicCard extends StatelessWidget {
  const _FormulaTopicCard({required this.topic, required this.onTap});

  final TopicItem topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = topic.meta['category']?.toString();
    final primaryLatex = topic.latexFormulas.isNotEmpty
        ? topic.latexFormulas.first
        : null;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: AppColors.border),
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
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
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
                if (category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      category,
                      style: AppText.monoMeta(
                        size: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            if (primaryLatex != null) ...[
              const SizedBox(height: 12),
              LatexBlock(expression: primaryLatex, fontSize: 15),
            ],
            const SizedBox(height: 10),
            Text(
              topic.tldr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '${topic.mcqs.length} MCQs · ${topic.relatedIds.length} links',
                  style: AppText.monoMeta(
                    size: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                const Spacer(),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Open One-Go',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBright,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      LucideIcons.arrowUpRight,
                      size: 13,
                      color: AppColors.accentBright,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
