import 'package:flutter/material.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// High-contrast pill button inspired by Timeline Folio (`Start a project` / `Book a Call`).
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
    this.borderRadius = AppTheme.radiusPill,
    this.isPrimary = true,
    this.hasShimmer = false,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final enabled = widget.onPressed != null;
    final isDanger = widget.color == AppTheme.danger || widget.color == c.playerB;
    final isMint = widget.color == c.accent && widget.color != c.playerB;

    final Color bg;
    final Color fg;
    final Color border;

    if (widget.isPrimary) {
      if (isDanger) {
        bg = c.playerB;
        fg = const Color(0xFFFFFFFF);
      } else if (isMint && widget.color != AppTheme.accent) {
        bg = c.accent;
        fg = const Color(0xFF141518);
      } else {
        bg = c.bone;
        fg = c.boneInk;
      }
      border = bg;
    } else {
      bg = _hovered || _pressed ? c.surfaceRaised : Colors.transparent;
      fg = isDanger ? c.playerB : c.bone;
      border = isDanger
          ? c.playerB.withValues(alpha: 0.45)
          : (_hovered ? c.bone.withValues(alpha: 0.45) : c.borderStrong);
    }

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => enabled ? setState(() => _hovered = true) : null,
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) {
          if (enabled) {
            AudioService.instance.buttonTap();
            setState(() => _pressed = true);
          }
        },
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: AppTheme.calmCurve,
          child: AnimatedOpacity(
            duration: AppTheme.motionFast,
            opacity: enabled ? 1.0 : 0.4,
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              width: widget.isFullWidth ? double.infinity : null,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 20),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: Border.all(color: border, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize:
                    widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    IconTheme(
                      data: IconThemeData(color: fg, size: 17),
                      child: widget.icon!,
                    ),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: bodyStyle(
                        context,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: widget.label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
