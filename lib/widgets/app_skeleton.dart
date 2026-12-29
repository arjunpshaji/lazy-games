import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Shared animation scope for subtle theme-aware skeleton loaders.
class AppSkeletonScope extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AppSkeletonScope({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1350),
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
    return _SkeletonAnimation(animation: _controller, child: widget.child);
  }
}

class _SkeletonAnimation extends InheritedWidget {
  final Animation<double> animation;

  const _SkeletonAnimation({required this.animation, required super.child});

  static Animation<double>? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SkeletonAnimation>()
        ?.animation;
  }

  @override
  bool updateShouldNotify(_SkeletonAnimation oldWidget) =>
      oldWidget.animation != animation;
}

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
    if (_SkeletonAnimation.of(context) == null) {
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
    final c = galleryColors(context);
    final animation = _SkeletonAnimation.of(context)!;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final beginX = -1.8 + 3.6 * animation.value;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.circle
                ? null
                : BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(beginX, 0),
              end: Alignment(beginX + 1.0, 0),
              colors: [c.surface, c.surfaceRaised, c.surface],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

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
    final c = galleryColors(context);
    return AppSkeletonScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              AppSkeletonBox(width: 72, height: 32, borderRadius: 8),
              SizedBox(width: 8),
              AppSkeletonBox(width: 80, height: 32, borderRadius: 8),
              SizedBox(width: 8),
              AppSkeletonBox(width: 72, height: 32, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: c.border, width: 1),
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
                itemBuilder: (_, _) => AppSkeletonBox(borderRadius: cellRadius),
              ),
            ),
          ),
          if (showToolbar) ...[
            const SizedBox(height: 12),
            const AppSkeletonBox(height: 40, borderRadius: 10),
          ],
          if (keypadCount > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: List.generate(
                keypadCount,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                    child: const AspectRatio(
                      aspectRatio: 1,
                      child: AppSkeletonBox(borderRadius: 8),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (showWordChips) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: c.border, width: 1),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSkeletonBox(width: 96, height: 12, borderRadius: 4),
                  SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      AppSkeletonBox(width: 70, height: 24, borderRadius: 6),
                      AppSkeletonBox(width: 86, height: 24, borderRadius: 6),
                      AppSkeletonBox(width: 64, height: 24, borderRadius: 6),
                      AppSkeletonBox(width: 78, height: 24, borderRadius: 6),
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
            const Row(
              children: [
                Expanded(child: AppSkeletonBox(height: 92, borderRadius: 12)),
                SizedBox(width: 12),
                Expanded(child: AppSkeletonBox(height: 92, borderRadius: 12)),
              ],
            )
          else
            const AppSkeletonBox(height: 52, borderRadius: 10),
          const SizedBox(height: 12),
          const AppSkeletonBox(height: 12, borderRadius: 6),
          const SizedBox(height: 6),
          const Align(
            alignment: Alignment.centerLeft,
            child: AppSkeletonBox(width: 160, height: 10, borderRadius: 6),
          ),
        ],
      ),
    );
  }
}
