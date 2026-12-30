import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Clean modern linear progress bar using Timeline Folio's Mint-Sage / Emerald palette.
class AppProgressBar extends StatelessWidget {
  final double? value;
  final String? label;
  final String? trailingText;
  final Color? color;
  final Color? trackColor;
  final double height;
  final bool showPercent;

  const AppProgressBar({
    super.key,
    required this.value,
    this.label,
    this.trailingText,
    this.color,
    this.trackColor,
    this.height = 4.0,
    this.showPercent = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final fillColor = color ?? c.accent;
    final bgTrack = trackColor ?? c.surfaceRaised;
    final clamped = value?.clamp(0.0, 1.0);
    final hasHeader = label != null || trailingText != null || showPercent;
    final rightLabel = trailingText ??
        (showPercent && clamped != null ? '${(clamped * 100).round()}%' : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasHeader) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Flexible(
                  child: Text(
                    label!,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      context,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.mutedText,
                    ),
                  ),
                ),
              if (rightLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  rightLabel,
                  style: monoStyle(
                    context,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: c.bone,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
        ],
        if (clamped == null)
          LinearProgressIndicator(
            value: null,
            minHeight: height,
            color: fillColor,
            backgroundColor: bgTrack,
            borderRadius: BorderRadius.circular(height),
            stopIndicatorColor: Colors.transparent,
            trackGap: 0,
          )
        else
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: AppTheme.motionMedium,
            curve: AppTheme.calmCurve,
            builder: (context, animatedVal, _) => LinearProgressIndicator(
              value: animatedVal,
              minHeight: height,
              color: fillColor,
              backgroundColor: bgTrack,
              borderRadius: BorderRadius.circular(height),
              stopIndicatorColor: Colors.transparent,
              trackGap: 0,
            ),
          ),
      ],
    );
  }
}
