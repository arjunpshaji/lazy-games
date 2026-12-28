import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lazy_games/providers/sudoku_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class SudokuScreen extends StatefulWidget {
  const SudokuScreen({super.key});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  late NetworkManager _netManager;
  late SudokuProvider _provider;
  bool _netInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<SudokuProvider>(context, listen: false);
      _netInitialized = true;

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'sudoku_setup') {
            final puzzle = List<int>.from(packet['data']['puzzle']);
            final solution = List<int>.from(packet['data']['solution']);
            _provider.setupNetworkGame(puzzle, solution);
          } else if (packet['type'] == 'sudoku_input') {
            final idx = packet['data']['index'] as int;
            final val = packet['data']['value'] as int;
            final isNote = packet['data']['isNote'] as bool;
            _provider.syncNetworkInput(idx, val, isNote);
          } else if (packet['type'] == 'sudoku_delete') {
            final idx = packet['data']['index'] as int;
            _provider.syncNetworkDelete(idx);
          } else if (packet['type'] == 'sudoku_reset') {
            _provider.generateNewGame(difficulty: _provider.difficulty);
          }
        };

        if (_netManager.role == NetworkRole.host) {
          _generateAndSyncNetworkGame();
        }
      } else {
        _provider.generateNewGame(difficulty: 'Easy');
      }
    });
  }

  Future<void> _generateAndSyncNetworkGame() async {
    await _provider.generateNewGame(difficulty: 'Easy');
    if (!mounted) return;
    _netManager.sendMessage('sudoku_setup', {
      'puzzle': _provider.puzzle,
      'solution': _provider.solution,
    });
  }

  @override
  void dispose() {
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SudokuProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final isNetwork = netManager.isConnected;
    final filledCount = provider.board.where((v) => v != 0).length;

    Widget statusWidget;
    if (provider.isLoading) {
      statusWidget = _statusPill('Generating board', AppTheme.accent);
    } else if (provider.isWinner) {
      statusWidget = _statusPill('Sudoku solved', AppTheme.success);
    } else {
      statusWidget = _statusPill(
        '${provider.difficulty} · ${provider.isNoteMode ? 'Notes on' : 'Digit mode'}',
        AppTheme.textSecondary,
      );
    }

    return GameShell(
      title: 'Sudoku',
      rules:
          'Fill the 9x9 grid so every row, column, and 3x3 box contains the digits 1 to 9. Toggle Note mode for pencil marks. Toned rust highlights indicate conflicts.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading ? null : filledCount / 81,
      progressLabel: provider.isLoading ? 'Building 9x9 grid' : 'Cells filled',
      progressTrailing: provider.isLoading ? null : '$filledCount / 81',
      isWinner: provider.isWinner,
      winSubtitle: 'You solved the 9x9 Sudoku',
      isInProgress:
          !provider.isWinner && !listEquals(provider.board, provider.puzzle),
      onReset:
          provider.isLoading ||
              (isNetwork &&
                  netManager.role != NetworkRole.host &&
                  provider.isWinner)
          ? null
          : () {
              if (isNetwork) {
                _generateAndSyncNetworkGame();
                netManager.sendMessage('sudoku_reset', {});
              } else {
                provider.generateNewGame(difficulty: provider.difficulty);
              }
            },
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 9,
              spacing: 2,
              cellRadius: 4,
              showToolbar: true,
              keypadCount: 9,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isNetwork) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: ['Easy', 'Medium', 'Hard'].map((diff) {
                      final active = provider.difficulty == diff;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: GestureDetector(
                          onTap: () =>
                              provider.generateNewGame(difficulty: diff),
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
                                width: 1,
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
                ],

                // 9x9 Grid Board
                Container(
                  padding: const EdgeInsets.all(8),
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
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 9,
                        ),
                        itemCount: 81,
                        itemBuilder: (context, index) {
                          final row = index ~/ 9;
                          final col = index % 9;
                          final val = provider.board[index];
                          final isStarting = provider.puzzle[index] != 0;
                          final isSelected = provider.selectedCell == index;
                          final hasConflict = provider.hasConflict(index);

                          final borderLeft = (col % 3 == 0 && col > 0)
                              ? 1.5
                              : 0.5;
                          final borderTop = (row % 3 == 0 && row > 0)
                              ? 1.5
                              : 0.5;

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
                                    color: col % 3 == 0 && col > 0
                                        ? AppTheme.borderStrong
                                        : AppTheme.borderHairline,
                                    width: borderLeft,
                                  ),
                                  top: BorderSide(
                                    color: row % 3 == 0 && row > 0
                                        ? AppTheme.borderStrong
                                        : AppTheme.borderHairline,
                                    width: borderTop,
                                  ),
                                  right: BorderSide(
                                    color: hasConflict
                                        ? AppTheme.danger.withValues(alpha: 0.6)
                                        : isSelected
                                            ? AppTheme.accent
                                            : AppTheme.borderHairline,
                                    width: (isSelected || hasConflict) ? 1.2 : 0.5,
                                  ),
                                  bottom: BorderSide(
                                    color: hasConflict
                                        ? AppTheme.danger.withValues(alpha: 0.6)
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

                // Control Toolbar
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
                        onPressed: () {
                          final cellIdx = provider.selectedCell;
                          final success = provider.deleteNumber();
                          if (success && isNetwork) {
                            netManager.sendMessage('sudoku_delete', {
                              'index': cellIdx,
                            });
                          }
                        },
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

                // Numeric Keypad (1-9)
                Row(
                  children: List.generate(9, (i) {
                    final num = i + 1;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: i == 0 ? 0 : 2.5,
                          right: i == 8 ? 0 : 2.5,
                        ),
                        child: InkWell(
                          onTap: () {
                            final cellIdx = provider.selectedCell;
                            final isNote = provider.isNoteMode;
                            final success = provider.inputNumber(num);
                            if (success) {
                              AudioService.instance.gameMove();
                              if (isNetwork) {
                                netManager.sendMessage('sudoku_input', {
                                  'index': cellIdx,
                                  'value': num,
                                  'isNote': isNote,
                                });
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: AspectRatio(
                            aspectRatio: 0.9,
                            child: Container(
                              decoration: AppTheme.keycapDecoration(
                                color: AppTheme.elevatedSlate,
                                borderColor: AppTheme.borderStrong,
                                borderRadius: 10,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$num',
                                style: AppTheme.mono(
                                  fontSize: 16,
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
          fontSize: 17,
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
        padding: const EdgeInsets.all(2),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          final noteVal = index + 1;
          final hasNote = cellNotes.contains(noteVal);
          return Center(
            child: Text(
              hasNote ? '$noteVal' : '',
              style: AppTheme.mono(
                fontSize: 7.5,
                fontWeight: FontWeight.w500,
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
