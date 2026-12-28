import 'package:flutter/material.dart';
import 'package:lazy_games/providers/mini_sudoku_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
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
        Provider.of<MiniSudokuProvider>(
          context,
          listen: false,
        ).generateNewGame(difficulty: 'Easy');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MiniSudokuProvider>(context);
    final filledCount = provider.board.where((v) => v != 0).length;

    Widget statusWidget;
    if (provider.isLoading) {
      statusWidget = _statusPill('Generating puzzle', AppTheme.accent);
    } else if (provider.isWinner) {
      statusWidget = _statusPill('Mini Zudoku solved', AppTheme.success);
    } else {
      statusWidget = _statusPill(
        '${provider.difficulty} · ${provider.isNoteMode ? 'Notes on' : 'Digit mode'}',
        AppTheme.textSecondary,
      );
    }

    return GameShell(
      title: 'Mini Zudoku',
      rules:
          'Fill the 4x4 grid so every row, column, and 2x2 box contains the digits 1 to 4. Toggle Note mode to pencil in candidates. Toned rust highlights mark conflicts.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading ? null : filledCount / 16,
      progressLabel: provider.isLoading ? 'Building 4x4 grid' : 'Cells filled',
      progressTrailing: provider.isLoading ? null : '$filledCount / 16',
      isWinner: provider.isWinner,
      winSubtitle: 'You solved the 4x4 Mini Zudoku',
      isInProgress: !provider.isWinner && provider.board.any((v) => v != 0),
      onReset: provider.isLoading
          ? null
          : () => provider.generateNewGame(difficulty: provider.difficulty),
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 4,
              spacing: 4,
              cellRadius: 8,
              showToolbar: true,
              keypadCount: 4,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['Easy', 'Medium', 'Hard'].map((diff) {
                    final active = provider.difficulty == diff;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: GestureDetector(
                        onTap: () => provider.generateNewGame(difficulty: diff),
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
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusChip,
                            ),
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
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.borderStrong,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                        ),
                        itemCount: 16,
                        itemBuilder: (context, index) {
                          final row = index ~/ 4;
                          final col = index % 4;
                          final val = provider.board[index];
                          final isStarting = provider.puzzle[index] != 0;
                          final isSelected = provider.selectedCell == index;
                          final hasConflict = provider.hasConflict(index);

                          final borderLeft = col == 2 ? 2.0 : 0.5;
                          final borderTop = row == 2 ? 2.0 : 0.5;

                          Color cellBg = AppTheme.obsidianCanvas;
                          if (hasConflict) {
                            cellBg = AppTheme.dangerSoft;
                          } else if (isSelected) {
                            cellBg = AppTheme.accentSoft;
                          } else if (isStarting) {
                            cellBg = AppTheme.anodizedCard;
                          }

                          return GestureDetector(
                            onTap: () => provider.selectCell(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: cellBg,
                                border: Border(
                                  left: BorderSide(
                                    color: col == 2
                                        ? AppTheme.borderStrong
                                        : AppTheme.borderHairline,
                                    width: borderLeft,
                                  ),
                                  top: BorderSide(
                                    color: row == 2
                                        ? AppTheme.borderStrong
                                        : AppTheme.borderHairline,
                                    width: borderTop,
                                  ),
                                  right: BorderSide(
                                    color: hasConflict
                                        ? AppTheme.danger
                                        : isSelected
                                            ? AppTheme.accent
                                            : AppTheme.borderHairline,
                                    width: (isSelected || hasConflict) ? 1.2 : 0.5,
                                  ),
                                  bottom: BorderSide(
                                    color: hasConflict
                                        ? AppTheme.danger
                                        : isSelected
                                            ? AppTheme.accent
                                            : AppTheme.borderHairline,
                                    width: (isSelected || hasConflict) ? 1.2 : 0.5,
                                  ),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: _buildCellValue(
                                val,
                                provider.notes[index],
                                isStarting,
                                hasConflict,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: AppTheme.panelDecoration(
                    color: AppTheme.graphitePanel,
                    borderRadius: AppTheme.radiusControl,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton.icon(
                        onPressed: provider.toggleNoteMode,
                        icon: Icon(
                          provider.isNoteMode
                              ? Icons.edit_rounded
                              : Icons.edit_off_outlined,
                          size: 18,
                          color: provider.isNoteMode
                              ? AppTheme.accent
                              : AppTheme.textSecondary,
                        ),
                        label: Text(
                          provider.isNoteMode ? 'Notes on' : 'Notes',
                          style: AppTheme.buttonLabel.copyWith(
                            fontSize: 13,
                            color: provider.isNoteMode
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 20,
                        color: AppTheme.borderHairline,
                      ),
                      TextButton.icon(
                        onPressed: provider.deleteNumber,
                        icon: const Icon(
                          Icons.backspace_outlined,
                          size: 18,
                          color: AppTheme.danger,
                        ),
                        label: Text(
                          'Clear',
                          style: AppTheme.buttonLabel.copyWith(
                            fontSize: 13,
                            color: AppTheme.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: List.generate(4, (i) {
                    final num = i + 1;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: i == 0 ? 0 : 4,
                          right: i == 3 ? 0 : 4,
                        ),
                        child: InkWell(
                          onTap: () {
                            final success = provider.inputNumber(num);
                            if (success) AudioService.instance.gameMove();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 1.1,
                            child: Container(
                              decoration: AppTheme.keycapDecoration(
                                color: AppTheme.elevatedSlate,
                                borderColor: AppTheme.borderStrong,
                                borderRadius: 12,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$num',
                                style: AppTheme.mono(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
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

  Widget _statusPill(String text, Color dotColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusChip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTheme.mono(fontSize: 12, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildCellValue(
    int val,
    List<int> cellNotes,
    bool isStarting,
    bool hasConflict,
  ) {
    if (val != 0) {
      return Text(
        '$val',
        style: AppTheme.mono(
          fontSize: 28,
          fontWeight: isStarting ? FontWeight.w600 : FontWeight.w500,
          color: hasConflict
              ? AppTheme.danger
              : isStarting
                  ? AppTheme.textPrimary
                  : AppTheme.accent,
        ),
      );
    }
    if (cellNotes.isNotEmpty) {
      return GridView.builder(
        padding: const EdgeInsets.all(4),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          final noteVal = index + 1;
          final hasNote = cellNotes.contains(noteVal);
          return Center(
            child: Text(
              hasNote ? '$noteVal' : '',
              style: AppTheme.mono(
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
            ),
          );
        },
      );
    }
    return const SizedBox.shrink();
  }
}
