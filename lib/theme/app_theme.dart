import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Monolith Precision design system tokens for Lazy Games.
///
/// Matte obsidian-slate neutrals, crisp hairlines, a single muted amber accent
/// (saturation < 70%), and tabular monospace telemetry. Zero neon, zero pure
/// black, zero glow halos.
class AppTheme {
  // ─── Neutral Surface Ramp (Monolith Obsidian Slate) ────────────────────────
  static const Color obsidianCanvas = Color(0xFF0E1012);
  static const Color graphitePanel = Color(0xFF14171B);
  static const Color anodizedCard = Color(0xFF1A1E23);
  static const Color elevatedSlate = Color(0xFF22272E);
  static const Color skeletonHighlight = Color(0xFF262C34);

  static const Color borderHairline = Color(0xFF2A3038);
  static const Color borderStrong = Color(0xFF3A424D);
  static const Color modalBarrier = Color(0xB808090B); // rgba(8,9,11,0.72)

  // ─── Text Roles (WCAG AA >= 4.5:1) ─────────────────────────────────────────
  static const Color textPrimary = Color(0xFFECEEF0); // Ceramic primary
  static const Color textSecondary = Color(0xFF9BA3AC); // Brushed pewter
  static const Color textMuted = Color(0xFF767F8A); // Slate ash

  // ─── Singular Accent & Semantic Roles ──────────────────────────────────────
  /// Muted aerospace signal amber (HSL 27°, S 68%, L 54%)
  static const Color accent = Color(0xFFD9823B);
  static const Color accentSoft = Color(0x1FD9823B); // 12% tint

  /// Semantic status tones calibrated to the matte slate palette
  static const Color success = Color(0xFF5FA882); // Toned sage
  static const Color successSoft = Color(0x1F5FA882);
  static const Color danger = Color(0xFFC95B55); // Toned rust
  static const Color dangerSoft = Color(0x1FC95B55);
  static const Color warning = Color(0xFFD49A4A); // Toned ochre
  static const Color warningSoft = Color(0x1FD49A4A);
  static const Color info = Color(0xFF6E92AC); // Glacier steel
  static const Color infoSoft = Color(0x1F6E92AC);

  // ─── Two-Player High-Contrast Pair (Colorblind-Safe) ───────────────────────
  static const Color playerA = Color(0xFFE6EAEE); // Ceramic ice
  static const Color playerB = Color(0xFFD9823B); // Signal amber

  // ─── Industrial Matte Palette for Patchable Pieces ─────────────────────────
  static const List<Color> piecePalette = [
    Color(0xFF5D82A0), // Slate blue
    Color(0xFFD9823B), // Signal amber
    Color(0xFF5FA882), // Toned sage
    Color(0xFFC26D5E), // Dusty terracotta
    Color(0xFF529294), // Steel teal
    Color(0xFFB99B6B), // Warm sand
    Color(0xFF8B7391), // Muted mauve
    Color(0xFF7B8894), // Cool pewter
  ];

  // ─── Legacy Aliases (mapped cleanly to matte non-neon tokens) ──────────────
  static const Color darkBackground = obsidianCanvas;
  static const Color cardBackground = anodizedCard;
  static const Color neonCyan = accent;
  static const Color neonViolet = info;
  static const Color neonGreen = success;
  static const Color neonOrange = warning;
  static const Color neonPink = danger;

  // ─── Radii & Spacing Scale (4px grid) ──────────────────────────────────────
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusChip = 10.0;
  static const double radiusControl = 12.0;
  static const double radiusCard = 16.0;
  static const double radiusSheet = 20.0;

  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double space2xl = 32.0;

  static const Curve calmCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration motionFast = Duration(milliseconds: 120);
  static const Duration motionMedium = Duration(milliseconds: 220);

  // ─── Typography (Space Grotesk / Plus Jakarta Sans / JetBrains Mono) ───────
  static TextStyle get displayLg => GoogleFonts.spaceGrotesk(
    fontSize: 36,
    height: 40 / 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.9,
    color: textPrimary,
  );

  static TextStyle get displayLgMobile => GoogleFonts.spaceGrotesk(
    fontSize: 30,
    height: 34 / 30,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.75,
    color: textPrimary,
  );

  static TextStyle get headlineMd => GoogleFonts.spaceGrotesk(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: textPrimary,
  );

  static TextStyle get titleCard => GoogleFonts.spaceGrotesk(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.0,
    color: textPrimary,
  );

  static TextStyle get bodyLg => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w500,
    color: textPrimary,
  );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );

  static TextStyle get bodySm => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );

  static TextStyle get buttonLabel => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.0,
    color: textPrimary,
  );

  /// Clean sentence-case label style (replaces shouted uppercase tracked caps)
  static TextStyle get labelCaps => GoogleFonts.jetBrainsMono(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: textSecondary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Tabular monospace telemetry for moves, scores, timers, ratios & room codes
  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color color = textSecondary,
    double letterSpacing = 0.2,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      height: 1.3,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  // ─── Surface Decoration Helpers ────────────────────────────────────────────
  static BoxDecoration panelDecoration({
    Color color = anodizedCard,
    Color borderColor = borderHairline,
    double borderRadius = radiusCard,
    double borderWidth = 1.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  static BoxDecoration keycapDecoration({
    Color color = elevatedSlate,
    Color borderColor = borderHairline,
    double borderRadius = radiusSm,
    double borderWidth = 1.0,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  // ─── ThemeData (Material 3 Dark) ───────────────────────────────────────────
  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidianCanvas,
      colorScheme: const ColorScheme.dark(
        primary: textPrimary,
        onPrimary: obsidianCanvas,
        secondary: accent,
        onSecondary: obsidianCanvas,
        tertiary: info,
        surface: graphitePanel,
        onSurface: textPrimary,
        onSurfaceVariant: textSecondary,
        outline: borderStrong,
        outlineVariant: borderHairline,
        error: danger,
        onError: textPrimary,
        surfaceContainerLowest: obsidianCanvas,
        surfaceContainerLow: graphitePanel,
        surfaceContainer: anodizedCard,
        surfaceContainerHigh: elevatedSlate,
        surfaceContainerHighest: Color(0xFF2B313A),
      ),
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
        displayLarge: displayLg,
        headlineMedium: headlineMd,
        titleLarge: titleCard,
        titleMedium: bodyLg,
        bodyLarge: bodyLg,
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelLarge: buttonLabel,
        labelMedium: labelCaps,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: graphitePanel,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: headlineMd.copyWith(fontSize: 17),
        iconTheme: const IconThemeData(color: textSecondary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: anodizedCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: borderHairline, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderHairline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: elevatedSlate,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(2),
        stopIndicatorColor: Colors.transparent,
        trackGap: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevatedSlate,
        hintStyle: bodyMd.copyWith(color: textMuted),
        labelStyle: bodySm.copyWith(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceLg,
          vertical: spaceMd + 2,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: borderHairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondary,
          textStyle: buttonLabel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: graphitePanel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSheet),
          side: const BorderSide(color: borderHairline, width: 1),
        ),
      ),
    );
  }
}
