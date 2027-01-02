import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Chunky beveled golden progress bar inspired by Reference 7 (`3/5` meter) & Refs 1-6.
class QuestProgressBar extends StatelessWidget {
  final double value; // 0.0 .. 1.0
  final String? label;
  final String? trailingText;
  final Color? fillColor;
  final Color? fillHighlight;
  final double height;
  final bool darkText;

  const QuestProgressBar({
    super.key,
    required this.value,
    this.label,
    this.trailingText,
    this.fillColor,
    this.fillHighlight,
    this.height = 18,
    this.darkText = false,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final base = fillColor ?? QuestColors.btnGold;
    final light = fillHighlight ?? Color.lerp(base, const Color(0xFFFFFFFF), 0.34)!;
    final textCol = darkText ? QuestColors.parchmentInk : const Color(0xFFF5E2BA);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || trailingText != null) ...[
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
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: textCol,
                    ),
                  ),
                ),
              if (trailingText != null) ...[
                const SizedBox(width: 8),
                Text(
                  trailingText!,
                  style: monoStyle(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textCol,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
        ],
        Container(
          height: height,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: QuestColors.wellInner,
            borderRadius: BorderRadius.circular(height * 0.45),
            border: Border.all(color: QuestColors.woodOutline, width: 2),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(end: clamped),
                duration: const Duration(milliseconds: 280),
                curve: AppTheme.calmCurve,
                builder: (context, v, _) {
                  final fillW = (constraints.maxWidth * v).clamp(0.0, constraints.maxWidth);
                  if (fillW <= 0.5) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: fillW,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [light, base],
                        ),
                        borderRadius: BorderRadius.circular(height * 0.30),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
