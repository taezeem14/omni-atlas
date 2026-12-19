import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/topic_model.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icons.dart';
import '../../core/widgets/one_go_sheet.dart';
import '../home/global_search_sheet.dart';

class BiologyCanvasScreen extends ConsumerStatefulWidget {
  const BiologyCanvasScreen({super.key});

  @override
  ConsumerState<BiologyCanvasScreen> createState() =>
      _BiologyCanvasScreenState();
}

class _BiologyCanvasScreenState extends ConsumerState<BiologyCanvasScreen> {
  static const List<String> _systems = [
    'All',
    'Nervous',
    'Circulatory',
    'Respiratory',
    'Digestive',
    'Excretory',
  ];

  final TransformationController _transformController =
      TransformationController();
  String _selectedSystem = 'All';

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    HapticFeedback.selectionClick();
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(topicRepositoryProvider);
    final organs = repo.getBySubject(SubjectType.biology.id);
    final filteredOrgans = _selectedSystem == 'All'
        ? organs
        : organs
              .where((item) => item.system == _selectedSystem)
              .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biology Atlas'),
        actions: [
          IconButton(
            tooltip: 'Reset zoom',
            onPressed: _resetZoom,
            icon: const Icon(LucideIcons.scan, size: 19),
          ),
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
            // System Layer Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: _systems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final system = _systems[idx];
                  final selected = system == _selectedSystem;
                  return ChoiceChip(
                    label: Text(system),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedSystem = system);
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
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.accentBright
                          : AppColors.textSecondary,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Interactive Zoomable SVG Anatomy Canvas
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    InteractiveViewer(
                      transformationController: _transformController,
                      minScale: 1.0,
                      maxScale: 3.4,
                      boundaryMargin: const EdgeInsets.all(60),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 360 / 640,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth;
                              final h = constraints.maxHeight;
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  SvgPicture.asset(
                                    'assets/svg/human_body.svg',
                                    width: w,
                                    height: h,
                                    fit: BoxFit.contain,
                                  ),
                                  for (final organ in organs)
                                    if (organ.hotspot != null)
                                      _OrganHotspotPin(
                                        organ: organ,
                                        left: organ.hotspot!.x * w,
                                        top: organ.hotspot!.y * h,
                                        highlighted:
                                            _selectedSystem == 'All' ||
                                            organ.system == _selectedSystem,
                                        onTap: () =>
                                            showOneGoSheet(context, organ),
                                      ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.move,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Pinch to zoom · Tap any pin',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick-Access Organ Selector Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredOrgans.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final organ = filteredOrgans[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => showOneGoSheet(context, organ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              resolveAppIcon(organ.iconKey),
                              size: 18,
                              color: AppColors.accentBright,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  organ.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (organ.system != null)
                                  Text(
                                    organ.system!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrganHotspotPin extends StatelessWidget {
  const _OrganHotspotPin({
    required this.organ,
    required this.left,
    required this.top,
    required this.highlighted,
    required this.onTap,
  });

  final TopicItem organ;
  final double left;
  final double top;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pinSize = highlighted ? 28.0 : 20.0;
    return Positioned(
      left: left - (pinSize / 2),
      top: top - (pinSize / 2),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: highlighted ? 1.0 : 0.25,
          child: Tooltip(
            message: organ.title,
            child: Container(
              width: pinSize,
              height: pinSize,
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.85),
                shape: BoxShape.circle,
                border: Border.all(
                  color: highlighted
                      ? AppColors.accentBright
                      : AppColors.borderStrong,
                  width: highlighted ? 1.8 : 1.0,
                ),
                boxShadow: highlighted
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.35),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  resolveAppIcon(organ.iconKey),
                  size: highlighted ? 13 : 10,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
