import 'package:flutter/material.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Tactile precision button built on the Monolith Precision token system.
///
/// Primary: solid Ceramic Primary (`#ECEEF0`) fill with Obsidian (`#0E1012`) ink.
/// Secondary: Anodized Card (`#1A1E23`) fill with `1px` Strong Rim (`#3A424D`).
/// Zero shimmer sweeps, zero outer glows.
class GlassButton extends StatefulWidget {
  final Widget label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool isFullWidth;
  final double borderRadius;
  final bool isPrimary;
  final bool hasShimmer;

  const GlassButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color = AppTheme.accent,
    this.isFullWidth = true,
    this.borderRadius = AppTheme.radiusControl,
    this.isPrimary = true,
    this.hasShimmer = false,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    // Danger semantic override keeps subtle rust styling when explicitly requested.
    final isDanger = widget.color == AppTheme.danger;
    final Color bgColor;
    final Color fgColor;
    final Color borderColor;

    if (widget.isPrimary) {
      bgColor = isDanger ? AppTheme.danger : AppTheme.textPrimary;
      fgColor = isDanger ? AppTheme.textPrimary : AppTheme.obsidianCanvas;
      borderColor = bgColor;
    } else {
      bgColor = AppTheme.anodizedCard;
      fgColor = isDanger ? AppTheme.danger : AppTheme.textPrimary;
      borderColor = isDanger
          ? AppTheme.danger.withValues(alpha: 0.45)
          : AppTheme.borderStrong;
    }

    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          IconTheme(
            data: IconThemeData(color: fgColor, size: 18),
            child: widget.icon!,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: DefaultTextStyle.merge(
            style: AppTheme.buttonLabel.copyWith(color: fgColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: widget.label,
          ),
        ),
      ],
    );

    return GestureDetector(
      onTapDown: (_) {
        if (enabled) {
          AudioService.instance.buttonTap();
          _setPressed(true);
        }
      },
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 80),
        curve: AppTheme.calmCurve,
        child: AnimatedOpacity(
          duration: AppTheme.motionFast,
          opacity: enabled ? 1.0 : 0.42,
          child: Container(
            width: widget.isFullWidth ? double.infinity : null,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            decoration: BoxDecoration(
              color: _pressed && !widget.isPrimary
                  ? AppTheme.elevatedSlate
                  : bgColor,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(color: borderColor, width: 1.0),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
