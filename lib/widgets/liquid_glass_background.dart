import 'package:flutter/material.dart';
import 'precision_background.dart';

/// Legacy wrapper kept for drop-in compatibility.
/// Renders the calm static [PrecisionBackground] instead of drifting neon blobs.
class LiquidGlassBackground extends StatelessWidget {
  const LiquidGlassBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const PrecisionBackground();
  }
}
