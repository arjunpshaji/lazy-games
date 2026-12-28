import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Shared shimmer scope driving all child [AppSkeletonBox] widgets from a
/// single AnimationController for smooth 60fps matte loading states.
class AppSkeletonScope extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AppSkeletonScope({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<AppSkeletonScope> createState() => _AppSkeletonScopeState();
}

class _AppSkeletonScopeState extends State<AppSkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SkeletonAnimation(
      animation: _controller,
      child: widget.child,
    );
  }
}

class _SkeletonAnimation extends InheritedWidget {
  final Animation<double> animation;

  const _SkeletonAnimation({
    required this.animation,
    required super.child,
  });

  static Animation<double>? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SkeletonAnimation>()
        ?.animation;
  }

  @override
  bool updateShouldNotify(_SkeletonAnimation oldWidget) =>
      oldWidget.animation != animation;
}

/// Matte obsidian-slate skeleton rectangle with a restrained luminance sweep.
class AppSkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxShape shape;

  const AppSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppTheme.radiusSm,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    final animation = _SkeletonAnimation.of(context);
    if (animation == null) {
      return AppSkeletonScope(
        child: _SkeletonBlock(
          width: width,
          height: height,
          borderRadius: borderRadius,
          shape: shape,
        ),
      );
    }

    return _SkeletonBlock(
      width: width,
      height: height,
      borderRadius: borderRadius,
      shape: shape,
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxShape shape;

  const _SkeletonBlock({
    this.width,
    this.height,
    required this.borderRadius,
    required this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final animation = _SkeletonAnimation.of(context)!;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final beginX = -1.8 + 3.6 * t;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.circle
                ? null
                : BorderRadius.circular(borderRadius),
            border: Border.all(
              color: AppTheme.borderHairline.withValues(alpha: 0.6),
              width: 0.8,
            ),
            gradient: LinearGradient(
              begin: Alignment(beginX, 0),
              end: Alignment(beginX + 1.0, 0),
              colors: const [
                AppTheme.anodizedCard,
                AppTheme.skeletonHighlight,
                AppTheme.anodizedCard,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Layout-matched grid skeleton for board games while generating puzzles.
class AppBoardSkeleton extends StatelessWidget {
  final int crossAxisCount;
  final int itemCount;
  final double spacing;
  final double cellRadius;
  final bool showToolbar;
  final int keypadCount;
  final bool showWordChips;

  const AppBoardSkeleton({
    super.key,
    required this.crossAxisCount,
    int? itemCount,
    this.spacing = 4,
    this.cellRadius = 6,
    this.showToolbar = false,
    this.keypadCount = 0,
    this.showWordChips = false,
  }) : itemCount = itemCount ?? crossAxisCount * crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return AppSkeletonScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Difficulty rail placeholder
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              AppSkeletonBox(width: 72, height: 34, borderRadius: 10),
              SizedBox(width: 8),
              AppSkeletonBox(width: 80, height: 34, borderRadius: 10),
              SizedBox(width: 8),
              AppSkeletonBox(width: 72, height: 34, borderRadius: 10),
            ],
          ),
          const SizedBox(height: 16),
          // Board frame matching exact dimensions
          Container(
            padding: const EdgeInsets.all(10),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderRadius: AppTheme.radiusCard,
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                ),
                itemCount: itemCount,
                itemBuilder: (_, _) => AppSkeletonBox(
                  borderRadius: cellRadius,
                ),
              ),
            ),
          ),
          if (showToolbar) ...[
            const SizedBox(height: 16),
            const AppSkeletonBox(
              height: 44,
              borderRadius: AppTheme.radiusControl,
            ),
          ],
          if (keypadCount > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: List.generate(
                keypadCount,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: i == 0 ? 0 : 3,
                      right: i == keypadCount - 1 ? 0 : 3,
                    ),
                    child: const AspectRatio(
                      aspectRatio: 1,
                      child: AppSkeletonBox(borderRadius: 10),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (showWordChips) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.graphitePanel,
                borderRadius: AppTheme.radiusCard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppSkeletonBox(width: 96, height: 12, borderRadius: 4),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      AppSkeletonBox(width: 72, height: 26, borderRadius: 8),
                      AppSkeletonBox(width: 92, height: 26, borderRadius: 8),
                      AppSkeletonBox(width: 64, height: 26, borderRadius: 8),
                      AppSkeletonBox(width: 84, height: 26, borderRadius: 8),
                      AppSkeletonBox(width: 76, height: 26, borderRadius: 8),
                      AppSkeletonBox(width: 88, height: 26, borderRadius: 8),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Layout-matched skeleton for online/LAN lobby checks & matchmaking waits.
class AppLobbySkeleton extends StatelessWidget {
  final bool showTwoCards;

  const AppLobbySkeleton({super.key, this.showTwoCards = true});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTwoCards)
            Row(
              children: const [
                Expanded(
                  child: AppSkeletonBox(
                    height: 96,
                    borderRadius: AppTheme.radiusCard,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: AppSkeletonBox(
                    height: 96,
                    borderRadius: AppTheme.radiusCard,
                  ),
                ),
              ],
            )
          else
            const AppSkeletonBox(
              height: 52,
              borderRadius: AppTheme.radiusControl,
            ),
          const SizedBox(height: 12),
          const AppSkeletonBox(
            height: 14,
            borderRadius: 6,
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: AppSkeletonBox(
              width: 180,
              height: 12,
              borderRadius: 6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Game catalog card skeleton matching the exact proportions of home cards.
class AppGameCardSkeleton extends StatelessWidget {
  const AppGameCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.graphitePanel,
        borderRadius: AppTheme.radiusCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppSkeletonBox(width: 48, height: 12, borderRadius: 4),
              AppSkeletonBox(width: 8, height: 8, shape: BoxShape.circle),
            ],
          ),
          Spacer(),
          Center(
            child: AppSkeletonBox(
              width: 56,
              height: 56,
              borderRadius: 12,
            ),
          ),
          Spacer(),
          AppSkeletonBox(width: 96, height: 14, borderRadius: 4),
          SizedBox(height: 6),
          AppSkeletonBox(height: 11, borderRadius: 4),
        ],
      ),
    );
  }
}
