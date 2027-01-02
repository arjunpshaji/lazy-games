import 'package:flutter/material.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';

enum QuestButtonStyle { gold, green, blue, red, purple, parchment }

/// Tactile 3D-extruded casual game button with sheen highlight and bottom lip press physics.
class QuestButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final QuestButtonStyle style;
  final bool fullWidth;
  final double height;
  final double fontSize;
  final double borderRadius;

  const QuestButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.style = QuestButtonStyle.gold,
    this.fullWidth = true,
    this.height = 48,
    this.fontSize = 22,
    this.borderRadius = 12,
  });

  @override
  State<QuestButton> createState() => _QuestButtonState();
}

class _QuestButtonState extends State<QuestButton> {
  bool _pressed = false;

  (Color, Color, Color, Color) _palette() {
    switch (widget.style) {
      case QuestButtonStyle.gold:
        return (
          QuestColors.btnGoldLight,
          QuestColors.btnGold,
          QuestColors.btnGoldLip,
          QuestColors.parchmentInk,
        );
      case QuestButtonStyle.green:
        return (
          QuestColors.btnGreenLight,
          QuestColors.btnGreen,
          QuestColors.btnGreenLip,
          const Color(0xFFFFFFFF),
        );
      case QuestButtonStyle.blue:
        return (
          QuestColors.btnBlueLight,
          QuestColors.btnBlue,
          QuestColors.btnBlueLip,
          const Color(0xFFFFFFFF),
        );
      case QuestButtonStyle.red:
        return (
          QuestColors.btnRedLight,
          QuestColors.btnRed,
          QuestColors.btnRedLip,
          const Color(0xFFFFFFFF),
        );
      case QuestButtonStyle.purple:
        return (
          QuestColors.btnPurpleLight,
          QuestColors.btnPurple,
          QuestColors.btnPurpleLip,
          const Color(0xFFFFFFFF),
        );
      case QuestButtonStyle.parchment:
        return (
          QuestColors.parchmentLight,
          QuestColors.parchmentBase,
          QuestColors.parchmentEdge,
          QuestColors.parchmentInk,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final (top, mid, lip, fg) = _palette();
    final isDarkText = fg == QuestColors.parchmentInk;
    final lipH = _pressed ? 1.0 : 4.5;

    return GestureDetector(
      onTapDown: (_) {
        if (!enabled) return;
        AudioService.instance.buttonTap();
        setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.48,
        child: SizedBox(
          width: widget.fullWidth ? double.infinity : null,
          height: widget.height + 4.5,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 65),
              width: widget.fullWidth ? double.infinity : null,
              height: widget.height,
              margin: EdgeInsets.only(bottom: _pressed ? 0 : 0),
              transform: Matrix4.translationValues(0, _pressed ? 3.5 : 0, 0),
              padding: EdgeInsets.symmetric(
                horizontal: widget.height <= 34 ? 6 : 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [top, mid],
                ),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: Border.all(color: QuestColors.woodOutline, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: lip,
                    offset: Offset(0, lipH),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Top inner gloss strip
                  Positioned(
                    top: 2,
                    left: 6,
                    right: 6,
                    height: 6,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x45FFFFFF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize:
                          widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            color: fg,
                            size: widget.fontSize * 0.88,
                          ),
                          SizedBox(width: widget.height <= 34 ? 4 : 7),
                        ],
                        Text(
                          widget.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(
                            context,
                            fontSize: widget.fontSize,
                            color: fg,
                            height: 1.0,
                            letterSpacing: 0.4,
                          ).copyWith(
                            shadows: isDarkText
                                ? null
                                : const [
                                    Shadow(
                                      color: Color(0x66000000),
                                      offset: Offset(0, 1.5),
                                      blurRadius: 0,
                                    ),
                                  ],
                          ),
                        ),
                      ],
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

/// Square 3D icon button with optional red notification count badge (Ref 7 power-ups!).
class QuestIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final QuestButtonStyle style;
  final double size;
  final int? badgeCount;
  final String? tooltip;

  const QuestIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.style = QuestButtonStyle.blue,
    this.size = 48,
    this.badgeCount,
    this.tooltip,
  });

  @override
  State<QuestIconButton> createState() => _QuestIconButtonState();
}

class _QuestIconButtonState extends State<QuestIconButton> {
  bool _pressed = false;

  (Color, Color, Color, Color) _palette() {
    switch (widget.style) {
      case QuestButtonStyle.gold:
        return (QuestColors.btnGoldLight, QuestColors.btnGold, QuestColors.btnGoldLip, QuestColors.parchmentInk);
      case QuestButtonStyle.green:
        return (QuestColors.btnGreenLight, QuestColors.btnGreen, QuestColors.btnGreenLip, const Color(0xFFFFFFFF));
      case QuestButtonStyle.blue:
        return (QuestColors.btnBlueLight, QuestColors.btnBlue, QuestColors.btnBlueLip, const Color(0xFFFFFFFF));
      case QuestButtonStyle.red:
        return (QuestColors.btnRedLight, QuestColors.btnRed, QuestColors.btnRedLip, const Color(0xFFFFFFFF));
      case QuestButtonStyle.purple:
        return (QuestColors.btnPurpleLight, QuestColors.btnPurple, QuestColors.btnPurpleLip, const Color(0xFFFFFFFF));
      case QuestButtonStyle.parchment:
        return (QuestColors.parchmentLight, QuestColors.parchmentBase, QuestColors.parchmentEdge, QuestColors.parchmentInk);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final (top, mid, lip, fg) = _palette();

    final btn = GestureDetector(
      onTapDown: (_) {
        if (!enabled) return;
        AudioService.instance.buttonTap();
        setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: SizedBox(
          width: widget.size + (widget.badgeCount != null ? 8 : 0),
          height: widget.size + (widget.badgeCount != null ? 8 : 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: widget.badgeCount != null ? 4 : 4,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 65),
                  width: widget.size,
                  height: widget.size,
                  transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [top, mid],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: QuestColors.woodOutline, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: lip,
                        offset: Offset(0, _pressed ? 1 : 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(widget.icon, color: fg, size: widget.size * 0.50),
                ),
              ),
              if (widget.badgeCount != null)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: widget.badgeCount! > 0
                          ? QuestColors.badgeRed
                          : const Color(0xFF5A4E48),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: QuestColors.woodOutline, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${widget.badgeCount}',
                      style: monoStyle(
                        context,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}

/// Chunky `ON` / `OFF` wood-and-leaf pill switch inspired by Refs 3 & 5.
class QuestToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const QuestToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AudioService.instance.buttonTap();
        onChanged(!value);
      },
      child: Container(
        width: 96,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: QuestColors.woodDark,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: QuestColors.woodOutline, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  color: value ? QuestColors.btnGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'ON',
                  style: displayStyle(
                    context,
                    fontSize: 16,
                    color: value ? const Color(0xFFFFFFFF) : const Color(0x88F5DEB2),
                    height: 1.0,
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  color: !value ? QuestColors.btnRed : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'OFF',
                  style: displayStyle(
                    context,
                    fontSize: 16,
                    color: !value ? const Color(0xFFFFFFFF) : const Color(0x88F5DEB2),
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
