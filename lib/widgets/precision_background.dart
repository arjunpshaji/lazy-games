import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Clean modern app canvas matching Obsidian Dark or Warm Bone Light polarity.
class PrecisionBackground extends StatelessWidget {
  final bool showGrid;

  const PrecisionBackground({super.key, this.showGrid = false});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: galleryColors(context).background,
      child: const SizedBox.expand(),
    );
  }
}
