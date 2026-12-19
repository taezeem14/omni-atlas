import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// OmniAtlas Design System — Dark Monochromatic Material 3.
abstract final class AppColors {
  // Core surfaces
  static const Color background = Color(0xFF09090B);
  static const Color surface = Color(0xFF121216);
  static const Color surfaceElevated = Color(0xFF18181D);
  static const Color surfacePressed = Color(0xFF202027);

  // Borders & hairlines
  static const Color border = Color(0xFF27272A);
  static const Color borderStrong = Color(0xFF3F3F46);

  // Typography
  static const Color textPrimary = Color(0xFFFAFAFA);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF71717A);

  // Single electric accent
  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentSoft = Color(0x248B5CF6);
  static const Color accentBorder = Color(0x668B5CF6);
  static const Color accentBright = Color(0xFFA78BFA);

  // Restrained semantic colors (feedback & subtle canvas categorization)
  static const Color success = Color(0xFF34D399);
  static const Color successSoft = Color(0x1F34D399);
  static const Color danger = Color(0xFFFB7185);
  static const Color dangerSoft = Color(0x1FFB7185);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningSoft = Color(0x1FFBBF24);
  static const Color info = Color(0xFF38BDF8);
  static const Color infoSoft = Color(0x1F38BDF8);

  // Muted monochrome-friendly periodic table category tints
  static Color elementCategoryColor(String category) => switch (category) {
    'alkali' => const Color(0xFFFB7185),
    'alkaline' => const Color(0xFFFBBF24),
    'nonmetal' => const Color(0xFF8B5CF6),
    'metalloid' => const Color(0xFF38BDF8),
    'post_transition' => const Color(0xFFA1A1AA),
    'halogen' => const Color(0xFF34D399),
    'noble_gas' => const Color(0xFFC084FC),
    'concept' => const Color(0xFFA78BFA),
    _ => const Color(0xFF71717A),
  };

  static String elementCategoryLabel(String category) => switch (category) {
    'alkali' => 'Alkali Metal',
    'alkaline' => 'Alkaline Earth',
    'nonmetal' => 'Nonmetal',
    'metalloid' => 'Metalloid',
    'post_transition' => 'Post-Transition',
    'halogen' => 'Halogen',
    'noble_gas' => 'Noble Gas',
    'concept' => 'Core Concept',
    _ => 'Other',
  };
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppText {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle monoMeta({
    double size = 12,
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0.2,
  }) => TextStyle(
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    fontFeatures: tabular,
    height: 1.3,
  );
}

abstract final class AppTheme {
  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: AppColors.textPrimary,
      primaryContainer: AppColors.accentSoft,
      onPrimaryContainer: AppColors.accentBright,
      secondary: AppColors.textSecondary,
      onSecondary: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceElevated,
      surfaceContainerHigh: AppColors.surfacePressed,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.danger,
      onError: AppColors.background,
    );

    final baseText = Typography.material2021().white.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      dividerColor: AppColors.border,
      splashFactory: InkSparkle.splashFactory,
      textTheme: baseText.copyWith(
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: AppColors.textPrimary,
          height: 1.2,
        ),
        headlineSmall: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: AppColors.textPrimary,
          height: 1.25,
        ),
        titleLarge: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
        titleMedium: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
        bodyLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
          height: 1.55,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        bodySmall: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: AppColors.textPrimary,
        ),
        labelMedium: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: AppColors.textSecondary,
        ),
        labelSmall: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.textMuted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.accentSoft,
        side: const BorderSide(color: AppColors.border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.accentBright,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
