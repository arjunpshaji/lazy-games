import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Diamond-tiled warm ambient backdrop inspired by the carved wood game references.
class DiamondPatternBackground extends StatelessWidget {
  final Color? baseColor;
  final bool useEspresso;

  const DiamondPatternBackground({
    super.key,
    this.baseColor,
    this.useEspresso = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = baseColor ??
        (isDark
            ? (useEspresso ? QuestColors.canvasEspresso : QuestColors.canvasTeal)
            : const Color(0xFFF2E5C9));
    final tileTint = isDark
        ? const Color(0x0DFFFFFF)
        : const Color(0x0F633C26);

    return Positioned.fill(
      child: ColoredBox(
        color: bg,
        child: CustomPaint(
          painter: _DiamondTilePainter(tileColor: tileTint),
        ),
      ),
    );
  }
}

class _DiamondTilePainter extends CustomPainter {
  final Color tileColor;
  const _DiamondTilePainter({required this.tileColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = tileColor;
    const step = 44.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final offsetX = ((y / step).floor().isEven) ? 0.0 : step / 2;
        final cx = x + offsetX;
        final cy = y;
        final path = Path()
          ..moveTo(cx, cy - step * 0.42)
          ..lineTo(cx + step * 0.42, cy)
          ..lineTo(cx, cy + step * 0.42)
          ..lineTo(cx - step * 0.42, cy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DiamondTilePainter old) =>
      old.tileColor != tileColor;
}

/// Carved beveled walnut wood container frame (Refs 1-7).
class WoodPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? outerColor;
  final Color? innerColor;
  final Color? wellColor;
  final double frameWidth;

  const WoodPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 20,
    this.outerColor,
    this.innerColor,
    this.wellColor,
    this.frameWidth = 8,
  });

  @override
  Widget build(BuildContext context) {
    final outer = outerColor ?? QuestColors.woodBase;
    final inner = innerColor ?? QuestColors.woodDark;
    final well = wellColor ?? QuestColors.wellSurface;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(outer, const Color(0xFFFFFFFF), 0.14)!,
            outer,
            inner,
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: QuestColors.woodOutline, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            offset: Offset(0, 6),
            blurRadius: 12,
          ),
        ],
      ),
      padding: EdgeInsets.all(frameWidth),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: well,
          borderRadius: BorderRadius.circular((borderRadius - frameWidth).clamp(8, 20)),
          border: Border.all(color: const Color(0x55000000), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x38000000),
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Warm cream parchment scroll/plaque card for popups, rewards & settings.
class ParchmentCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const ParchmentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            QuestColors.parchmentLight,
            QuestColors.parchmentBase,
            Color(0xFFE0BC80),
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: QuestColors.woodDark, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x45000000),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 10),
            blurRadius: 16,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Stitched terracotta-red / themed banner ribbon for modal & section headers.
class RibbonBanner extends StatelessWidget {
  final String text;
  final Color color;
  final Color shadowColor;
  final double fontSize;
  final IconData? leadingIcon;

  const RibbonBanner({
    super.key,
    required this.text,
    this.color = QuestColors.ribbonRed,
    this.shadowColor = QuestColors.ribbonRedDark,
    this.fontSize = 26,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, const Color(0xFFFFFFFF), 0.14)!,
            color,
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: QuestColors.woodOutline, width: 2),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, color: const Color(0xFFFFF4DC), size: fontSize * 0.8),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(
                context,
                fontSize: fontSize,
                color: const Color(0xFFFFF6E3),
                height: 1.0,
                letterSpacing: 0.6,
              ).copyWith(
                shadows: const [
                  Shadow(
                    color: Color(0x99211008),
                    offset: Offset(0, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
