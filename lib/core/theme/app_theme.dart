import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// OmniAtlas v2.1 Design System — Apple Books / Linear / Raycast Dark OLED.
/// Typography pairing:
///   • Display & UI Titles : Plus Jakarta Sans
///   • Body Copy           : Inter
///   • Editorial Prose     : Newsreader
///   • Data / Meta / Codes : JetBrains Mono (tabular-nums)
abstract final class AppColors {
  // Pure neutral dark surfaces (OLED-friendly)
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF101012);
  static const Color surfaceElevated = Color(0xFF18181B);
  static const Color surfaceActive = Color(0xFF242429);

  // Subtle machined rim highlights & hairlines
  static const Color border = Color(0x1CFFFFFF); // ~11% white
  static const Color borderSubtle = Color(0x12FFFFFF); // ~7% white
  static const Color borderStrong = Color(0x2EFFFFFF); // ~18% white

  // Typography hierarchy
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF6B6B73);

  // Crisp monochrome primary + restrained Apple/Linear link blue
  static const Color primary = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFF000000);
  static const Color link = Color(0xFF60A5FA);
  static const Color linkSoft = Color(0x1F3B82F6);

  // Semantic feedback states
  static const Color success = Color(0xFF30D158);
  static const Color successSoft = Color(0x1F30D158);
  static const Color danger = Color(0xFFFF453A);
  static const Color dangerSoft = Color(0x1FFF453A);
  static const Color warning = Color(0xFFFFD60A);
  static const Color warningSoft = Color(0x1FFFD60A);

  // Subtle iOS Settings–style icon tile colors per subject
  static Color subjectTint(String subjectId) => switch (subjectId) {
    'biology' => const Color(0xFFE11D48),
    'chemistry' => const Color(0xFF0284C7),
    'physics' => const Color(0xFFD97706),
    'math' => const Color(0xFF4F46E5),
    'humanities' => const Color(0xFF9333EA),
    'cs_languages' => const Color(0xFF059669),
    _ => const Color(0xFF52525B),
  };

  // Periodic table chemical family colors (muted, readable on OLED black)
  static Color elementCategoryColor(String category) => switch (category) {
    'alkali' => const Color(0xFFFF6B6B),
    'alkaline' => const Color(0xFFF59E0B),
    'nonmetal' => const Color(0xFF38BDF8),
    'metalloid' => const Color(0xFF2DD4BF),
    'post_transition' => const Color(0xFFA1A1AA),
    'halogen' => const Color(0xFF34D399),
    'noble_gas' => const Color(0xFFA78BFA),
    'concept' => const Color(0xFF60A5FA),
    _ => const Color(0xFF71717A),
  };

  static String elementCategoryLabel(String category) => switch (category) {
    'alkali' => 'Alkali',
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

abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 9;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppText {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// Sharp geometric headings (Plus Jakarta Sans).
  static TextStyle display({
    double size = 30,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double letterSpacing = -0.9,
    double height = 1.12,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Refined editorial serif prose for reading TL;DRs & Wikipedia extracts.
  static TextStyle editorial({
    double size = 16.5,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double height = 1.52,
    FontStyle style = FontStyle.normal,
  }) => GoogleFonts.newsreader(
    fontSize: size,
    fontWeight: weight,
    fontStyle: style,
    color: color,
    height: height,
    letterSpacing: -0.1,
  );

  /// Crisp technical monospace for atomic numbers, years, telemetry & tags.
  static TextStyle monoMeta({
    double size = 12,
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0.0,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: size,
    color: color,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    fontFeatures: tabular,
    height: 1.25,
  );
}

abstract final class AppTheme {
  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.link,
      onSecondary: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceElevated,
      surfaceContainerHigh: AppColors.surfaceActive,
      outline: AppColors.border,
      outlineVariant: AppColors.borderSubtle,
      error: AppColors.danger,
      onError: AppColors.textPrimary,
    );

    final interBase = GoogleFonts.interTextTheme(
      Typography.material2021().white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      dividerColor: AppColors.border,
      splashFactory: InkSparkle.splashFactory,
      textTheme: interBase.copyWith(
        displaySmall: AppText.display(
          size: 31,
          weight: FontWeight.w800,
          letterSpacing: -1.0,
        ),
        headlineMedium: AppText.display(
          size: 24,
          weight: FontWeight.w700,
          letterSpacing: -0.65,
        ),
        headlineSmall: AppText.display(
          size: 20,
          weight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
        titleLarge: AppText.display(
          size: 17.5,
          weight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
          height: 1.56,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
          height: 1.35,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        labelSmall: AppText.monoMeta(
          size: 10.5,
          weight: FontWeight.w600,
          letterSpacing: 0.7,
          color: AppColors.textMuted,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: AppText.display(
          size: 19,
          weight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 0.5,
        space: 0.5,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
    );
  }
}

/// Crisp iOS Settings / Linear style rounded-square icon tile using Font Awesome.
class SubjectIconTile extends StatelessWidget {
  const SubjectIconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 32,
    this.iconSize = 15,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.14)!,
            color,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.27),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 0.5,
        ),
      ),
      child: Center(
        child: Icon(icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}

/// Reusable machined dark aluminum grouped inset card with 0.5px rim highlight.
class GroupedCard extends StatelessWidget {
  const GroupedCard({
    super.key,
    required this.children,
    this.dividerIndent = 56,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;
  final double dividerIndent;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderSubtle, width: 0.7),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 0.5,
                thickness: 0.5,
                indent: dividerIndent,
                color: AppColors.border,
              ),
          ],
        ],
      ),
    );
  }
}
