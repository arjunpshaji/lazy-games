import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

enum GlassElevation { low, medium, high }

/// Matte anodized panel container replacing heavy BackdropFilter glassmorphism.
/// Uses surface luminance steps and crisp 1px hairline borders — zero outer
/// neon glows, zero GPU-heavy blur stacks.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  final Color? borderColor;
  final Color? fillColor;
  final double? blurSigma;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final List<BoxShadow>? boxShadow;
  final GlassElevation elevation;
  final Color? primaryColor;
  final bool hasRimLighting;
  final Gradient? gradient;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = AppTheme.radiusCard,
    this.borderWidth = 1.0,
    this.borderColor,
    this.fillColor,
    this.blurSigma,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.boxShadow,
    this.elevation = GlassElevation.low,
    this.primaryColor,
    this.hasRimLighting = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    Color defaultFill;
    Color defaultBorder;

    switch (elevation) {
      case GlassElevation.low:
        defaultFill = AppTheme.anodizedCard;
        defaultBorder = AppTheme.borderHairline;
        break;
      case GlassElevation.medium:
        defaultFill = AppTheme.anodizedCard;
        defaultBorder = AppTheme.borderStrong;
        break;
      case GlassElevation.high:
        defaultFill = AppTheme.graphitePanel;
        defaultBorder = AppTheme.borderStrong;
        break;
    }

    final resolvedFill = fillColor ?? defaultFill;
    final resolvedBorder = borderColor ?? defaultBorder;

    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? resolvedFill : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder, width: borderWidth),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
