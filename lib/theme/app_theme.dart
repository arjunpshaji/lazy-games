import 'package:flutter/material.dart';

/// Semantic color tokens inspired by the portfolio's Obsidian / Warm Bone /
/// Cinema Vermilion palette — adapted for a modern, tactile games app.
/// Supports seamless live switching between Obsidian Dark and Warm Bone Light.
@immutable
class GalleryColors extends ThemeExtension<GalleryColors> {
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color bone;
  final Color boneInk;
  final Color bodyText;
  final Color mutedText;
  final Color border;
  final Color borderStrong;
  final Color borderOnBone;
  final Color accent; // Cinema vermilion
  final Color accentSoft;
  final Color success; // Print sage
  final Color successSoft;
  final Color warning; // Print ochre
  final Color warningSoft;
  final Color info; // Print slate steel
  final Color infoSoft;
  final Color playerA;
  final Color playerB;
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

  static const GalleryColors obsidian = GalleryColors(
    background: Color(0xFF0E0E0E),
    surface: Color(0xFF161614),
    surfaceRaised: Color(0xFF1F1F1C),
    bone: Color(0xFFEDEAE3),
    boneInk: Color(0xFF0E0E0E),
    bodyText: Color(0xFFD6D2C9),
    mutedText: Color(0xFF96958F),
    border: Color(0x1CEDEAE3), // 11% crisp subtle edge
    borderStrong: Color(0x42EDEAE3), // 26% hover/active edge
    borderOnBone: Color(0x240E0E0E),
    accent: Color(0xFFD9381E), // Cinema vermilion
    accentSoft: Color(0x20D9381E),
    success: Color(0xFF5F9E78),
    successSoft: Color(0x205F9E78),
    warning: Color(0xFFC9953B),
    warningSoft: Color(0x20C9953B),
    info: Color(0xFF6B8BA4),
    infoSoft: Color(0x206B8BA4),
    playerA: Color(0xFFEDEAE3),
    playerB: Color(0xFFD9381E),
    modalBarrier: Color(0xC2090908),
  );

  static const GalleryColors boneLight = GalleryColors(
    background: Color(0xFFEDEAE3),
    surface: Color(0xFFF6F4EF),
    surfaceRaised: Color(0xFFE2DFD6),
    bone: Color(0xFF121211),
    boneInk: Color(0xFFF6F4EF),
    bodyText: Color(0xFF2B2A26),
    mutedText: Color(0xFF63615B),
    border: Color(0x1A0E0E0E), // 10% warm stone edge
    borderStrong: Color(0x420E0E0E),
    borderOnBone: Color(0x24EDEAE3),
    accent: Color(0xFFC43018),
    accentSoft: Color(0x18C43018),
    success: Color(0xFF2F6F4E),
    successSoft: Color(0x182F6F4E),
    warning: Color(0xFF9A6A1F),
    warningSoft: Color(0x189A6A1F),
    info: Color(0xFF3E607A),
    infoSoft: Color(0x183E607A),
    playerA: Color(0xFF121211),
    playerB: Color(0xFFC43018),
    modalBarrier: Color(0xA60E0E0E),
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

/// Display voice: Sofia Sans Extra Condensed (punchy app headlines & titles).
TextStyle displayStyle(
  BuildContext context, {
  double fontSize = 32,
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
  static const Color obsidianCanvas = Color(0xFF0E0E0E);
  static const Color graphitePanel = Color(0xFF161614);
  static const Color anodizedCard = Color(0xFF161614);
  static const Color elevatedSlate = Color(0xFF1F1F1C);
  static const Color skeletonHighlight = Color(0xFF262622);

  static const Color borderHairline = Color(0x1CEDEAE3);
  static const Color borderStrong = Color(0x42EDEAE3);
  static const Color modalBarrier = Color(0xC2090908);

  static const Color textPrimary = Color(0xFFEDEAE3);
  static const Color textSecondary = Color(0xFFD6D2C9);
  static const Color textMuted = Color(0xFF96958F);

  static const Color accent = Color(0xFFD9381E);
  static const Color accentSoft = Color(0x20D9381E);

  static const Color success = Color(0xFF5F9E78);
  static const Color successSoft = Color(0x205F9E78);
  static const Color danger = Color(0xFFD9381E);
  static const Color dangerSoft = Color(0x20D9381E);
  static const Color warning = Color(0xFFC9953B);
  static const Color warningSoft = Color(0x20C9953B);
  static const Color info = Color(0xFF6B8BA4);
  static const Color infoSoft = Color(0x206B8BA4);

  static const Color playerA = Color(0xFFEDEAE3);
  static const Color playerB = Color(0xFFD9381E);

  static const List<Color> piecePalette = [
    Color(0xFFD9381E),
    Color(0xFF5F9E78),
    Color(0xFFC9953B),
    Color(0xFF6B8BA4),
    Color(0xFF9B6B5C),
    Color(0xFF7D8C78),
    Color(0xFF8B7391),
    Color(0xFF96958F),
  ];

  // Legacy aliases
  static const Color darkBackground = obsidianCanvas;
  static const Color cardBackground = anodizedCard;
  static const Color neonCyan = accent;
  static const Color neonViolet = info;
  static const Color neonGreen = success;
  static const Color neonOrange = warning;
  static const Color neonPink = danger;

  // Refined modern app radii (balanced — neither brutalist 0px nor bubbly pills)
  static const double radiusXs = 4.0;
  static const double radiusSm = 6.0;
  static const double radiusChip = 8.0;
  static const double radiusControl = 10.0;
  static const double radiusCard = 12.0;
  static const double radiusSheet = 16.0;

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
