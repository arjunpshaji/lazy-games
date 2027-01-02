import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Animated 0–3 golden star rating burst (crown centerpiece for Victory popups & level tiles).
class StarRatingRow extends StatelessWidget {
  final int stars; // 0..3
  final double size;
  final bool centerElevated;
  final bool animate;

  const StarRatingRow({
    super.key,
    required this.stars,
    this.size = 34,
    this.centerElevated = false,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        final lit = i < stars;
        final s = centerElevated && i == 1 ? size * 1.28 : size;
        final offsetY = centerElevated && i == 1 ? -8.0 : 0.0;

        final starWidget = Transform.translate(
          offset: Offset(0, offsetY),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.star_rounded,
                size: s + 4,
                color: QuestColors.woodOutline,
              ),
              Icon(
                Icons.star_rounded,
                size: s,
                color: lit ? QuestColors.starLit : QuestColors.starEmpty,
              ),
            ],
          ),
        );

        if (!animate || !lit) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: starWidget,
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.2, end: 1.0),
            duration: Duration(milliseconds: 280 + i * 130),
            curve: Curves.elasticOut,
            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
            child: starWidget,
          ),
        );
      }),
    );
  }
}

/// Numbered wooden/parchment level tile (`01`..`15`) with stars & locked state (Ref 5!).
class LevelBadgeTile extends StatefulWidget {
  final int level;
  final int stars;
  final bool unlocked;
  final bool isCurrent;
  final String difficulty;
  final VoidCallback? onTap;

  const LevelBadgeTile({
    super.key,
    required this.level,
    required this.stars,
    required this.unlocked,
    required this.isCurrent,
    required this.difficulty,
    this.onTap,
  });

  @override
  State<LevelBadgeTile> createState() => _LevelBadgeTileState();
}

class _LevelBadgeTileState extends State<LevelBadgeTile> {
  bool _pressed = false;

  Color _rimColor() {
    if (!widget.unlocked) return const Color(0xFF534843);
    if (widget.isCurrent) return QuestColors.btnGold;
    switch (widget.difficulty) {
      case 'Easy':
        return QuestColors.btnGreen;
      case 'Medium':
        return QuestColors.btnBlue;
      default:
        return QuestColors.btnPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rim = _rimColor();
    final bgTop = widget.unlocked
        ? (widget.isCurrent ? QuestColors.btnGoldLight : QuestColors.parchmentLight)
        : const Color(0xFF423631);
    final bgBot = widget.unlocked
        ? (widget.isCurrent ? QuestColors.btnGold : QuestColors.parchmentEdge)
        : const Color(0xFF2D2420);

    return GestureDetector(
      onTapDown: (_) {
        if (widget.unlocked) setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.unlocked ? widget.onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgTop, bgBot],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: rim, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Color.lerp(rim, const Color(0xFF000000), 0.45)!,
              offset: Offset(0, _pressed ? 1 : 4),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (widget.unlocked)
              StarRatingRow(stars: widget.stars, size: 15)
            else
              const Icon(
                Icons.lock_rounded,
                size: 16,
                color: Color(0xFF8C7B72),
              ),
            Text(
              widget.level.toString().padLeft(2, '0'),
              style: displayStyle(
                context,
                fontSize: 30,
                color: widget.unlocked
                    ? QuestColors.parchmentInk
                    : const Color(0xFF8C7B72),
                height: 0.95,
              ),
            ),
            Text(
              widget.difficulty.toUpperCase(),
              style: monoStyle(
                context,
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: widget.unlocked
                    ? QuestColors.parchmentMuted
                    : const Color(0xFF6B5C54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
