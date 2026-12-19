import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
        title: const Text('Biology'),
        actions: [
          IconButton(
            tooltip: 'Reset zoom',
            onPressed: () {
              HapticFeedback.selectionClick();
              _transformController.value = Matrix4.identity();
            },
            icon: const FaIcon(FontAwesomeIcons.expand, size: 16),
          ),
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
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: _systems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final system = _systems[idx];
                  final selected = system == _selectedSystem;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedSystem = system);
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
                          system,
                          style: TextStyle(
                            fontSize: 13,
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
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                clipBehavior: Clip.antiAlias,
                child: InteractiveViewer(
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
                                  _OrganPin(
                                    organ: organ,
                                    left: organ.hotspot!.x * w,
                                    top: organ.hotspot!.y * h,
                                    highlighted:
                                        _selectedSystem == 'All' ||
                                        organ.system == _selectedSystem,
                                    onTap: () => showOneGoSheet(context, organ),
                                  ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredOrgans.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final organ = filteredOrgans[idx];
                    return GestureDetector(
                      onTap: () => showOneGoSheet(context, organ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SubjectIconTile(
                              icon: resolveAppIcon(organ.iconKey),
                              color: AppColors.subjectTint('biology'),
                              size: 30,
                              iconSize: 13,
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

class _OrganPin extends StatelessWidget {
  const _OrganPin({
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
    final size = highlighted ? 28.0 : 20.0;
    return Positioned(
      left: left - size / 2,
      top: top - size / 2,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: highlighted ? 1.0 : 0.25,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.subjectTint('biology')
                  : AppColors.surfaceActive,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.9),
                width: 1.5,
              ),
            ),
            child: Center(
              child: FaIcon(
                resolveAppIcon(organ.iconKey),
                size: highlighted ? 11 : 9,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
