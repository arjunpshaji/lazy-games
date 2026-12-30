import 'package:flutter/material.dart';
import 'package:lazy_games/providers/tango_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class TangoScreen extends StatefulWidget {
  const TangoScreen({super.key});

  @override
  State<TangoScreen> createState() => _TangoScreenState();
}

class _TangoScreenState extends State<TangoScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Provider.of<TangoProvider>(context, listen: false)
            .newGame(difficulty: 'Easy');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<TangoProvider>(context);
    final n = provider.gridSize;
    final total = n * n;
    final filled = provider.board.where((v) => v != tangoEmpty).length;
    final half = n ~/ 2;

    return GameShell(
      title: 'Tango',
      rules:
          'Fill every cell with Sun or Moon. No three identical symbols may sit adjacent in a row or column. Each row and column must hold an equal count of suns and moons.',
      statusWidget: StatusBadge(
        label: provider.isWinner
            ? 'Solved'
            : '$half sun + $half moon per line · max 2 adjacent',
        dotColor: provider.isWinner ? c.success : c.accent,
      ),
      progressValue: total == 0 ? 0 : filled / total,
      progressLabel: 'Grid filled',
      progressTrailing: '$filled / $total',
      isWinner: provider.isWinner,
      winSubtitle: 'All rows and columns balanced.',
      isInProgress: provider.board.any((v) => v != tangoEmpty),
      onReset: () => provider.newGame(difficulty: provider.difficulty),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedDifficultyBar(
            options: const ['Easy', 'Medium', 'Hard'],
            selected: provider.difficulty,
            onSelected: (value) => provider.newGame(difficulty: value),
          ),
          const SizedBox(height: 14),

          AspectRatio(
            aspectRatio: 1,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: c.borderStrong, width: 1.2),
              ),
              child: Column(
                children: List.generate(n, (row) {
                  return Expanded(
                    child: Row(
                      children: List.generate(n, (col) {
                        final index = row * n + col;
                        final val = provider.board[index];
                        final isGiven = provider.puzzle.givens.containsKey(index);
                        final hasError = provider.hasCellError(index);

                        Color bg = c.background;
                        if (hasError) {
                          bg = c.playerB.withValues(alpha: 0.20);
                        } else if (isGiven) {
                          bg = c.surfaceRaised;
                        }

                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              provider.tapCell(index);
                              AudioService.instance.gameMove();
                            },
                            child: AnimatedContainer(
                              duration: AppTheme.motionFast,
                              decoration: BoxDecoration(
                                color: bg,
                                border: Border(
                                  left: col == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.border, width: 1),
                                  top: row == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.border, width: 1),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: _glyph(c, val, hasError, n),
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wb_sunny_rounded, size: 15, color: c.warning),
              const SizedBox(width: 6),
              Text(
                'Sun',
                style: bodyStyle(context, fontSize: 12.5, color: c.mutedText),
              ),
              const SizedBox(width: 20),
              Icon(Icons.dark_mode_rounded, size: 15, color: c.bone),
              const SizedBox(width: 6),
              Text(
                'Moon',
                style: bodyStyle(context, fontSize: 12.5, color: c.mutedText),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _glyph(GalleryColors c, int val, bool hasError, int n) {
    final s = n <= 4 ? 28.0 : 21.0;
    if (val == tangoSun) {
      return Icon(Icons.wb_sunny_rounded, size: s, color: hasError ? c.playerB : c.warning);
    }
    if (val == tangoMoon) {
      return Icon(
        Icons.dark_mode_rounded,
        size: s - 2,
        color: hasError ? c.playerB : c.bone,
      );
    }
    return const SizedBox.shrink();
  }
}
