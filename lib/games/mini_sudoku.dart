import 'package:flutter/material.dart';
import 'package:lazy_games/providers/mini_sudoku_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class MiniSudokuScreen extends StatefulWidget {
  const MiniSudokuScreen({super.key});

  @override
  State<MiniSudokuScreen> createState() => _MiniSudokuScreenState();
}

class _MiniSudokuScreenState extends State<MiniSudokuScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Provider.of<MiniSudokuProvider>(context, listen: false)
            .generateNewGame(difficulty: 'Easy');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<MiniSudokuProvider>(context);
    final filledCount = provider.board.where((v) => v != 0).length;

    return GameShell(
      title: 'Mini Zudoku',
      rules:
          'Fill the 4x4 grid so every row, column, and 2x2 box contains 1 to 4. Toggle Notes for pencil marks. Coral highlights conflicts.',
      statusWidget: StatusBadge(
        label: provider.isLoading
            ? 'Generating 4×4 grid'
            : provider.isWinner
                ? 'Solved'
                : '${provider.difficulty} · ${provider.isNoteMode ? 'Notes on' : 'Digit mode'}',
        dotColor: provider.isWinner ? c.success : c.accent,
      ),
      progressValue: provider.isLoading ? null : filledCount / 16,
      progressLabel: provider.isLoading ? 'Building grid' : 'Cells filled',
      progressTrailing: provider.isLoading ? null : '$filledCount / 16',
      isWinner: provider.isWinner,
      winSubtitle: 'All 16 cells verified.',
      isInProgress: !provider.isWinner && provider.board.any((v) => v != 0),
      onReset: provider.isLoading
          ? null
          : () => provider.generateNewGame(difficulty: provider.difficulty),
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 4,
              spacing: 2,
              showToolbar: true,
              keypadCount: 4,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedDifficultyBar(
                  options: const ['Easy', 'Medium', 'Hard'],
                  selected: provider.difficulty,
                  onSelected: (value) =>
                      provider.generateNewGame(difficulty: value),
                ),
                const SizedBox(height: 12),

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
                      children: List.generate(4, (row) {
                        return Expanded(
                          child: Row(
                            children: List.generate(4, (col) {
                              final index = row * 4 + col;
                              final val = provider.board[index];
                              final isStarting = provider.puzzle[index] != 0;
                              final isSelected = provider.selectedCell == index;
                              final hasConflict = provider.hasConflict(index);

                              Color bg = c.background;
                              if (hasConflict) {
                                bg = c.playerB.withValues(alpha: 0.20);
                              } else if (isSelected) {
                                bg = c.bone;
                              } else if (isStarting) {
                                bg = c.surfaceRaised;
                              }

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => provider.selectCell(index),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: bg,
                                      border: Border(
                                        left: col == 0
                                            ? BorderSide.none
                                            : BorderSide(
                                                color: col == 2 ? c.borderStrong : c.border,
                                                width: col == 2 ? 2.0 : 0.75,
                                              ),
                                        top: row == 0
                                            ? BorderSide.none
                                            : BorderSide(
                                                color: row == 2 ? c.borderStrong : c.border,
                                                width: row == 2 ? 2.0 : 0.75,
                                              ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: _cellContent(
                                      c,
                                      val,
                                      provider.notes[index],
                                      isStarting,
                                      isSelected,
                                      hasConflict,
                                    ),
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
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: provider.isNoteMode ? c.accent : c.surface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                          onTap: provider.toggleNoteMode,
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusControl),
                              border: Border.all(
                                color: provider.isNoteMode ? c.accent : c.border,
                                width: 1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              provider.isNoteMode ? 'Notes on' : 'Notes off',
                              style: bodyStyle(
                                context,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: provider.isNoteMode
                                    ? c.boneInk
                                    : c.bone,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Material(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                          onTap: provider.deleteNumber,
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusControl),
                              border: Border.all(color: c.border, width: 1),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Clear cell',
                              style: bodyStyle(
                                context,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.playerB,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: List.generate(4, (i) {
                    final num = i + 1;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                        child: Material(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusControl),
                            onTap: () {
                              if (provider.inputNumber(num)) {
                                AudioService.instance.gameMove();
                              }
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusControl),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$num',
                                style: monoStyle(context, fontSize: 20, color: c.bone),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
    );
  }

  Widget _cellContent(
    GalleryColors c,
    int val,
    List<int> notes,
    bool isStarting,
    bool isSelected,
    bool hasConflict,
  ) {
    if (val != 0) {
      return Text(
        '$val',
        style: monoStyle(
          context,
          fontSize: 26,
          fontWeight: isStarting ? FontWeight.w500 : FontWeight.w400,
          color: hasConflict
              ? c.playerB
              : isSelected
                  ? c.boneInk
                  : isStarting
                      ? c.bone
                      : c.accent,
        ),
      );
    }
    if (notes.isNotEmpty) {
      return Column(
        children: List.generate(2, (r) {
          return Expanded(
            child: Row(
              children: List.generate(2, (col) {
                final n = r * 2 + col + 1;
                return Expanded(
                  child: Center(
                    child: Text(
                      notes.contains(n) ? '$n' : '',
                      style: monoStyle(
                        context,
                        fontSize: 10,
                        color: isSelected ? c.boneInk : c.mutedText,
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      );
    }
    return const SizedBox.shrink();
  }
}
