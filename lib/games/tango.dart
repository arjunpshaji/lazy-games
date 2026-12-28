import 'package:flutter/material.dart';
import 'package:lazy_games/providers/tango_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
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
    final provider = Provider.of<TangoProvider>(context);
    final totalCells = provider.gridSize * provider.gridSize;
    final filledCells = provider.board.where((v) => v != tangoEmpty).length;
    final half = provider.gridSize ~/ 2;

    final statusWidget = Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusChip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            provider.isWinner
                ? Icons.check_circle_outline_rounded
                : Icons.wb_sunny_outlined,
            size: 14,
            color: provider.isWinner ? AppTheme.success : AppTheme.accent,
          ),
          const SizedBox(width: 6),
          Text(
            provider.isWinner
                ? 'Tango solved'
                : '$half sun + $half moon per line · max 2 adjacent',
            style: AppTheme.mono(
              fontSize: 11.5,
              color: provider.isWinner
                  ? AppTheme.success
                  : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );

    return GameShell(
      title: 'Tango',
      rules:
          'Fill every cell with either a Sun or Moon symbol.\n'
          'No three identical symbols may sit side by side horizontally or vertically.\n'
          'Each row and column must contain equal numbers of suns and moons.\n'
          'Tap a cell to cycle: empty, sun, moon, empty.',
      statusWidget: statusWidget,
      progressValue: totalCells == 0 ? 0 : filledCells / totalCells,
      progressLabel: 'Grid filled',
      progressTrailing: '$filledCells / $totalCells',
      isWinner: provider.isWinner,
      winSubtitle: 'All rows and columns balanced',
      isInProgress: provider.board.any((v) => v != tangoEmpty),
      onReset: () => provider.newGame(difficulty: provider.difficulty),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['Easy', 'Medium', 'Hard'].map((diff) {
              final active = provider.difficulty == diff;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: GestureDetector(
                  onTap: () => provider.newGame(difficulty: diff),
                  child: AnimatedContainer(
                    duration: AppTheme.motionFast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.elevatedSlate
                          : AppTheme.anodizedCard,
                      borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                      border: Border.all(
                        color: active
                            ? AppTheme.accent.withValues(alpha: 0.7)
                            : AppTheme.borderHairline,
                      ),
                    ),
                    child: Text(
                      diff,
                      style: AppTheme.buttonLabel.copyWith(
                        fontSize: 13,
                        color: active
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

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
                  crossAxisCount: provider.gridSize,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  final val = provider.board[index];
                  final isGiven = provider.puzzle.givens.containsKey(index);
                  final hasError = provider.hasCellError(index);

                  Color bgColor;
                  Color borderColor;
                  if (hasError) {
                    bgColor = AppTheme.dangerSoft;
                    borderColor = AppTheme.danger;
                  } else if (isGiven) {
                    bgColor = AppTheme.elevatedSlate;
                    borderColor = AppTheme.borderStrong;
                  } else if (val == tangoSun) {
                    bgColor = AppTheme.accentSoft;
                    borderColor = AppTheme.accent.withValues(alpha: 0.55);
                  } else if (val == tangoMoon) {
                    bgColor = AppTheme.infoSoft;
                    borderColor = AppTheme.info.withValues(alpha: 0.55);
                  } else {
                    bgColor = AppTheme.obsidianCanvas;
                    borderColor = AppTheme.borderHairline;
                  }

                  return GestureDetector(
                    onTap: () {
                      provider.tapCell(index);
                      AudioService.instance.gameMove();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      curve: AppTheme.calmCurve,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(
                          provider.gridSize <= 4 ? 10 : 8,
                        ),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                      alignment: Alignment.center,
                      child: _buildCellContent(
                        val,
                        isGiven,
                        hasError,
                        provider.gridSize,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wb_sunny_outlined,
                size: 14,
                color: AppTheme.accent,
              ),
              const SizedBox(width: 6),
              Text('Sun', style: AppTheme.mono(fontSize: 11)),
              const SizedBox(width: 18),
              const Icon(
                Icons.dark_mode_outlined,
                size: 14,
                color: AppTheme.textPrimary,
              ),
              const SizedBox(width: 6),
              Text('Moon', style: AppTheme.mono(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCellContent(
    int val,
    bool isGiven,
    bool hasError,
    int gridSize,
  ) {
    final iconSize = gridSize <= 4 ? 28.0 : 22.0;
    if (val == tangoSun) {
      return Icon(
        Icons.wb_sunny_rounded,
        size: iconSize,
        color: hasError
            ? AppTheme.danger
            : isGiven
                ? AppTheme.accent
                : AppTheme.accent.withValues(alpha: 0.9),
      );
    } else if (val == tangoMoon) {
      return Icon(
        Icons.dark_mode_rounded,
        size: iconSize - 2,
        color: hasError ? AppTheme.danger : AppTheme.playerA,
      );
    }
    return const SizedBox.shrink();
  }
}
