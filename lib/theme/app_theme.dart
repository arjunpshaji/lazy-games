import 'package:flutter/material.dart';

/// Semantic color tokens for Lazy Games — Tabletop Arcade Edition.
/// Deep warm charcoal cabinet canvas, tactile matte board-game cover colors,
/// brass-amber highlights, and crisp archival paper light mode. Zero neon.
@immutable
class GalleryColors extends ThemeExtension<GalleryColors> {
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color bone; // Primary high-contrast ink / pill fill
  final Color boneInk; // Ink rendered on top of `bone`
  final Color bodyText;
  final Color mutedText;
  final Color border;
  final Color borderStrong;
  final Color borderOnBone;
  final Color accent; // Brass-amber token accent
  final Color accentSoft;
  final Color success; // Matte tabletop sage
  final Color successSoft;
  final Color warning; // Warm ochre
  final Color warningSoft;
  final Color info; // Slate cobalt
  final Color infoSoft;
  final Color playerA; // Chalk white / charcoal ink
  final Color playerB; // Arcade terracotta-coral
  final Color modalBarrier;

  const GalleryColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.bone,
    required this.boneInk,
    required this.bodyText,
    required this.mutedText,
    required this.border,
    required this.borderStrong,
    required this.borderOnBone,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.infoSoft,
    required this.playerA,
    required this.playerB,
    required this.modalBarrier,
  });

  /// Dark mode: Warm Charcoal Arcade Cabinet + Brass-Amber
  static const GalleryColors obsidian = GalleryColors(
    background: Color(0xFF101114),
    surface: Color(0xFF181A1F),
    surfaceRaised: Color(0xFF22252C),
    bone: Color(0xFFF5F3EE),
    boneInk: Color(0xFF121316),
    bodyText: Color(0xFFD7DAE0),
    mutedText: Color(0xFF969BA8),
    border: Color(0x16F5F3EE),
    borderStrong: Color(0x32F5F3EE),
    borderOnBone: Color(0x22121316),
    accent: Color(0xFFE8B04B), // Brass arcade token
    accentSoft: Color(0x24E8B04B),
    success: Color(0xFF4DA674),
    successSoft: Color(0x224DA674),
    warning: Color(0xFFE59D42),
    warningSoft: Color(0x22E59D42),
    info: Color(0xFF5E8FB8),
    infoSoft: Color(0x225E8FB8),
    playerA: Color(0xFFF5F3EE),
    playerB: Color(0xFFD9574A), // Terracotta coral
    modalBarrier: Color(0xC608090C),
  );

  /// Light mode: Warm Archival Paper-Stone + Deep Brass
  static const GalleryColors boneLight = GalleryColors(
    background: Color(0xFFF4F2EC),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFEAE6DC),
    bone: Color(0xFF141518),
    boneInk: Color(0xFFF8F6F1),
    bodyText: Color(0xFF2E3138),
    mutedText: Color(0xFF5F6470),
    border: Color(0x19141518),
    borderStrong: Color(0x36141518),
    borderOnBone: Color(0x24FFFFFF),
    accent: Color(0xFFB87A14), // Deep brass
    accentSoft: Color(0x1CB87A14),
    success: Color(0xFF28734A),
    successSoft: Color(0x1A28734A),
    warning: Color(0xFFA66817),
    warningSoft: Color(0x1AA66817),
    info: Color(0xFF2F5E85),
    infoSoft: Color(0x1A2F5E85),
    playerA: Color(0xFF141518),
    playerB: Color(0xFFC23E32),
    modalBarrier: Color(0x9A101114),
  );

  @override
  GalleryColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? bone,
    Color? boneInk,
    Color? bodyText,
    Color? mutedText,
    Color? border,
    Color? borderStrong,
    Color? borderOnBone,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? info,
    Color? infoSoft,
    Color? playerA,
    Color? playerB,
    Color? modalBarrier,
  }) {
    return GalleryColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      bone: bone ?? this.bone,
      boneInk: boneInk ?? this.boneInk,
      bodyText: bodyText ?? this.bodyText,
      mutedText: mutedText ?? this.mutedText,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderOnBone: borderOnBone ?? this.borderOnBone,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      playerA: playerA ?? this.playerA,
      playerB: playerB ?? this.playerB,
      modalBarrier: modalBarrier ?? this.modalBarrier,
    );
  }

  @override
  GalleryColors lerp(ThemeExtension<GalleryColors>? other, double t) {
    if (other is! GalleryColors) return this;
    return GalleryColors(
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceRaised:
          Color.lerp(surfaceRaised, other.surfaceRaised, t) ?? surfaceRaised,
      bone: Color.lerp(bone, other.bone, t) ?? bone,
      boneInk: Color.lerp(boneInk, other.boneInk, t) ?? boneInk,
      bodyText: Color.lerp(bodyText, other.bodyText, t) ?? bodyText,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      borderOnBone:
          Color.lerp(borderOnBone, other.borderOnBone, t) ?? borderOnBone,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      success: Color.lerp(success, other.success, t) ?? success,
      successSoft: Color.lerp(successSoft, other.successSoft, t) ?? successSoft,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t) ?? warningSoft,
      info: Color.lerp(info, other.info, t) ?? info,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t) ?? infoSoft,
      playerA: Color.lerp(playerA, other.playerA, t) ?? playerA,
      playerB: Color.lerp(playerB, other.playerB, t) ?? playerB,
      modalBarrier:
          Color.lerp(modalBarrier, other.modalBarrier, t) ?? modalBarrier,
    );
  }
}

class ThemeController extends ChangeNotifier {
  ThemeMode _mode;

  ThemeController({ThemeMode initialMode = ThemeMode.dark})
      : _mode = initialMode;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void toggle() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

GalleryColors galleryColors(BuildContext context) {
  return Theme.of(context).extension<GalleryColors>() ?? GalleryColors.obsidian;
}

/// Signature matte tabletop box cover color per game — rich & tactile, zero neon.
Color gameCoverColor(String gameId) {
  switch (gameId) {
    case 'sudoku':
      return const Color(0xFF295645); // Forest sage
    case 'mini_sudoku':
      return const Color(0xFF3A6B5C); // Moss teal
    case 'tic_tac_toe':
      return const Color(0xFFA94335); // Terracotta clay
    case '2048':
      return const Color(0xFFB87B22); // Warm ochre-amber
    case 'connect_four':
      return const Color(0xFF2A4E73); // Cobalt slate
    case 'memory_match':
      return const Color(0xFF683F5E); // Plum dusk
    case 'minesweeper':
      return const Color(0xFF3F4842); // Graphite olive
    case 'word_search':
      return const Color(0xFF235D66); // Teal ink
    case 'sliding_puzzle':
      return const Color(0xFF8F4B2F); // Burnt sienna
    case 'checkers':
      return const Color(0xFF4F382D); // Walnut espresso
    case 'zip':
      return const Color(0xFF37406E); // Deep indigo-slate
    case 'tango':
      return const Color(0xFF845B1E); // Bronze-gold
    case 'patchable':
      return const Color(0xFF315759); // Pine slate
    default:
      return const Color(0xFF333742);
  }
}

/// Display voice: Punchy Sofia Sans Extra Condensed for arcade titles & posters.
TextStyle displayStyle(
  BuildContext context, {
  double fontSize = 30,
  Color? color,
  double height = 0.96,
  double letterSpacing = 0.1,
  double weightValue = 800,
}) {
  final c = galleryColors(context);
  return TextStyle(
    fontFamily: 'SofiaSansExtraCondensed',
    fontFamilyFallback: const ['Manrope', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', weightValue)],
    color: color ?? c.bone,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Body voice: Manrope (clean, legible modern interface copy).
TextStyle bodyStyle(
  BuildContext context, {
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double height = 1.48,
  double letterSpacing = -0.05,
}) {
  final c = galleryColors(context);
  return TextStyle(
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['-apple-system', 'BlinkMacSystemFont', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? c.bodyText,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Telemetry voice: Martian Mono (tabular numbers, ratios, codes & timers).
TextStyle monoStyle(
  BuildContext context, {
  double fontSize = 11.5,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
  double letterSpacing = 0.15,
  double height = 1.35,
}) {
  final c = galleryColors(context);
  return TextStyle(
    fontFamily: 'MartianMono',
    fontFamilyFallback: const ['SF Mono', 'Menlo', 'Consolas', 'monospace'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontVariations: [
      FontVariation(
        'wght',
        fontWeight == FontWeight.w500 || fontWeight == FontWeight.w600 ? 500 : 400,
      ),
    ],
    color: color ?? c.mutedText,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

class AppTheme {
  static const Color obsidianCanvas = Color(0xFF101114);
  static const Color graphitePanel = Color(0xFF181A1F);
  static const Color anodizedCard = Color(0xFF181A1F);
  static const Color elevatedSlate = Color(0xFF22252C);
  static const Color skeletonHighlight = Color(0xFF2C3039);

  static const Color borderHairline = Color(0x16F5F3EE);
  static const Color borderStrong = Color(0x32F5F3EE);
  static const Color modalBarrier = Color(0xC608090C);

  static const Color textPrimary = Color(0xFFF5F3EE);
  static const Color textSecondary = Color(0xFFD7DAE0);
  static const Color textMuted = Color(0xFF969BA8);

  static const Color accent = Color(0xFFE8B04B);
  static const Color accentSoft = Color(0x24E8B04B);

  static const Color success = Color(0xFF4DA674);
  static const Color successSoft = Color(0x224DA674);
  static const Color danger = Color(0xFFD9574A);
  static const Color dangerSoft = Color(0x22D9574A);
  static const Color warning = Color(0xFFE59D42);
  static const Color warningSoft = Color(0x22E59D42);
  static const Color info = Color(0xFF5E8FB8);
  static const Color infoSoft = Color(0x225E8FB8);

  static const Color playerA = Color(0xFFF5F3EE);
  static const Color playerB = Color(0xFFD9574A);

  static const List<Color> piecePalette = [
    Color(0xFFE8B04B),
    Color(0xFFD9574A),
    Color(0xFF4DA674),
    Color(0xFF5E8FB8),
    Color(0xFF9B6E90),
    Color(0xFF7CA47F),
    Color(0xFFC98259),
    Color(0xFF969BA8),
  ];

  // Legacy aliases
  static const Color darkBackground = obsidianCanvas;
  static const Color cardBackground = anodizedCard;
  static const Color neonCyan = accent;
  static const Color neonViolet = info;
  static const Color neonGreen = success;
  static const Color neonOrange = warning;
  static const Color neonPink = danger;

  // Tabletop Arcade tactile radii
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusChip = 10.0;
  static const double radiusControl = 12.0;
  static const double radiusCard = 16.0;
  static const double radiusSheet = 20.0;
  static const double radiusPill = 999.0;

  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double space2xl = 32.0;

  static const Curve calmCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Duration motionFast = Duration(milliseconds: 160);
  static const Duration motionMedium = Duration(milliseconds: 260);

  static TextStyle mono({
    double fontSize = 11.5,
    FontWeight fontWeight = FontWeight.w400,
    Color color = textSecondary,
    double letterSpacing = 0.15,
  }) {
    return TextStyle(
      fontFamily: 'MartianMono',
      fontSize: fontSize,
      height: 1.35,
      fontWeight: fontWeight,
      fontVariations: [
        FontVariation(
          'wght',
          fontWeight == FontWeight.w500 || fontWeight == FontWeight.w600 ? 500 : 400,
        ),
      ],
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData buildTheme(GalleryColors c, Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.background,
      fontFamily: 'Manrope',
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.bone,
        onPrimary: c.boneInk,
        secondary: c.accent,
        onSecondary: c.bone,
        surface: c.surface,
        onSurface: c.bone,
        outline: c.border,
        outlineVariant: c.border,
        error: c.accent,
        onError: c.bone,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.surfaceRaised,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(4),
        stopIndicatorColor: Colors.transparent,
        trackGap: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceRaised,
        hintStyle: TextStyle(fontFamily: 'Manrope', fontSize: 14, color: c.mutedText),
        labelStyle: TextStyle(fontFamily: 'Manrope', fontSize: 13, color: c.mutedText),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: c.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.bone,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSheet),
          side: BorderSide(color: c.borderStrong, width: 1),
        ),
      ),
      extensions: [c],
    );
  }

  static ThemeData get theme => buildTheme(GalleryColors.obsidian, Brightness.dark);
  static ThemeData get lightTheme => buildTheme(GalleryColors.boneLight, Brightness.light);
}
