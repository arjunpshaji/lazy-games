import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Precision linear progress bar used for boot sequence, game completion,
/// score milestones, and indeterminate lobby/connection states.
///
/// Built on Material 3 [LinearProgressIndicator] with `year2023: false`
/// properties via explicit hairline styling (no dots, no track gaps).
class AppProgressBar extends StatelessWidget {
  /// Progress ratio in `0.0..1.0`. When `null`, renders an indeterminate
  /// matte scan bar.
  final double? value;
  final String? label;
  final String? trailingText;
  final Color color;
  final Color trackColor;
  final double height;
  final bool showPercent;

  const AppProgressBar({
    super.key,
    required this.value,
    this.label,
    this.trailingText,
    this.color = AppTheme.accent,
    this.trackColor = AppTheme.elevatedSlate,
    this.height = 4.0,
    this.showPercent = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasHeader = label != null || trailingText != null || showPercent;
    final clamped = value?.clamp(0.0, 1.0);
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
                    style: AppTheme.mono(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              if (rightLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  rightLabel,
                  style: AppTheme.mono(
                    fontSize: 11,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
        ],
        if (clamped == null)
          ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: LinearProgressIndicator(
              value: null,
              minHeight: height,
              color: color,
              backgroundColor: trackColor,
              borderRadius: BorderRadius.circular(height / 2),
              stopIndicatorColor: Colors.transparent,
              trackGap: 0,
            ),
          )
        else
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: AppTheme.motionMedium,
            curve: AppTheme.calmCurve,
            builder: (context, animatedVal, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(height / 2),
                child: LinearProgressIndicator(
                  value: animatedVal,
                  minHeight: height,
                  color: color,
                  backgroundColor: trackColor,
                  borderRadius: BorderRadius.circular(height / 2),
                  stopIndicatorColor: Colors.transparent,
                  trackGap: 0,
                ),
              );
            },
          ),
      ],
    );
  }
}
