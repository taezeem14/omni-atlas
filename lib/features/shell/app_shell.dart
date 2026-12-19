import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../home/canvases_screen.dart';
import '../home/explore_screen.dart';
import '../quiz/live_quiz_screen.dart';
import '../saved/saved_screen.dart';

/// Native 4-tab OLED app shell inspired by Apple Books & Linear Mobile.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _tabs = [
    (label: 'Explore', icon: FontAwesomeIcons.compass),
    (label: 'Canvases', icon: FontAwesomeIcons.layerGroup),
    (label: 'Quiz', icon: FontAwesomeIcons.bolt),
    (label: 'Saved', icon: FontAwesomeIcons.bookmark),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const [
          ExploreScreen(),
          CanvasesScreen(),
          LiveQuizScreen(),
          SavedScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0A0A0C),
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final tab = _tabs[i];
                final selected = i == index;
                final color = selected
                    ? AppColors.textPrimary
                    : AppColors.textMuted;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i != index) {
                        HapticFeedback.selectionClick();
                        ref.read(navIndexProvider.notifier).state = i;
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(tab.icon, size: 18, color: color),
                        const SizedBox(height: 5),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: color,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
