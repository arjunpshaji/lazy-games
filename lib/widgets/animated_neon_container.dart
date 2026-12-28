import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Matte precision container replacing the animated neon marquee border.
/// Keeps the same constructor API so all game screens stay clean and calm.
class AnimatedNeonContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final double borderRadius;
  final double borderWidth;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;
  final Duration duration;
  final Color? backgroundColor;

  const AnimatedNeonContainer({
    super.key,
    required this.child,
    required this.color,
    this.borderRadius = AppTheme.radiusControl,
    this.borderWidth = 1.0,
    this.height,
    this.width,
    this.padding,
    this.margin,
    this.alignment,
    this.duration = const Duration(seconds: 10),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBorder = color == Colors.grey
        ? AppTheme.borderHairline
        : color.withValues(alpha: 0.45);

    return AnimatedContainer(
      duration: AppTheme.motionFast,
      curve: AppTheme.calmCurve,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      alignment: alignment,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.anodizedCard,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorder, width: borderWidth),
      ),
      child: child,
    );
  }
}
