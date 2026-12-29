import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

enum GlassElevation { low, medium, high }

/// Matte card container matching the modern Obsidian / Bone palette.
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
    final c = galleryColors(context);
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null
            ? (fillColor ??
                (elevation == GlassElevation.high ? c.surfaceRaised : c.surface))
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ??
              (elevation == GlassElevation.high ? c.borderStrong : c.border),
          width: borderWidth,
        ),
      ),
      child: child,
    );
  }
}
