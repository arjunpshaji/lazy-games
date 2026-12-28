import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Matte architectural background with an ultra-subtle static precision dot grid.
/// Replaces the GPU-heavy drifting neon blob animation.
class PrecisionBackground extends StatelessWidget {
  final bool showGrid;

  const PrecisionBackground({super.key, this.showGrid = true});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.obsidianCanvas,
      child: showGrid
          ? const CustomPaint(
              size: Size.infinite,
              painter: _PrecisionDotGridPainter(),
            )
          : const SizedBox.expand(),
    );
  }
}

class _PrecisionDotGridPainter extends CustomPainter {
  const _PrecisionDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = AppTheme.borderHairline.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    const double step = 32.0;
    const double radius = 0.9;

    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), radius, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PrecisionDotGridPainter oldDelegate) => false;
}
