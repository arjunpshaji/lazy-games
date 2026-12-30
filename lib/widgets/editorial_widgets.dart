import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Pill light/dark mode switch matching the Timeline Folio minimal aesthetic.
class EditorialLightSwitch extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const EditorialLightSwitch({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: GestureDetector(
        onTap: onToggle,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            border: Border.all(color: c.borderStrong, width: 1),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.dark_mode_outlined, size: 11, color: c.mutedText),
                    Icon(Icons.light_mode_outlined, size: 11, color: c.mutedText),
                  ],
                ),
              ),
              AnimatedAlign(
                duration: const Duration(milliseconds: 220),
                curve: AppTheme.calmCurve,
                alignment: isDark ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: c.bone,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 11,
                    color: c.boneInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean subtle status pill used above active game boards.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color? dotColor;

  const StatusBadge({super.key, required this.label, this.dotColor});

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor ?? c.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: bodyStyle(
              context,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: c.bone,
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean pill-rail segmented difficulty selector (`Easy` / `Medium` / `Hard`).
class SegmentedDifficultyBar extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const SegmentedDifficultyBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final active = selected == opt;
          return GestureDetector(
            onTap: () => onSelected(opt),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              curve: AppTheme.calmCurve,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
              decoration: BoxDecoration(
                color: active ? c.bone : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
              child: Text(
                opt,
                style: bodyStyle(
                  context,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active ? c.boneInk : c.mutedText,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
