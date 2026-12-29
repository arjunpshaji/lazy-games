import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lazy_games/providers/sudoku_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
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
            _provider.setupNetworkGame(
              List<int>.from(packet['data']['puzzle']),
              List<int>.from(packet['data']['solution']),
            );
          } else if (packet['type'] == 'sudoku_input') {
            _provider.syncNetworkInput(
              packet['data']['index'] as int,
              packet['data']['value'] as int,
              packet['data']['isNote'] as bool,
            );
          } else if (packet['type'] == 'sudoku_delete') {
            _provider.syncNetworkDelete(packet['data']['index'] as int);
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
    final c = galleryColors(context);
    final provider = Provider.of<SudokuProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final isNetwork = netManager.isConnected;
    final filledCount = provider.board.where((v) => v != 0).length;

    final statusWidget = StatusBadge(
      label: provider.isLoading
          ? 'Generating 9×9 grid'
          : provider.isWinner
              ? 'Solved'
              : '${provider.difficulty} · ${provider.isNoteMode ? 'Notes on' : 'Digit mode'}',
      dotColor: provider.isWinner ? c.success : c.accent,
    );

    return GameShell(
      title: 'Sudoku',
      rules:
          'Fill the 9x9 grid so every row, column, and 3x3 box contains the digits 1 to 9. Toggle Notes for pencil marks. Vermilion borders mark conflicts.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading ? null : filledCount / 81,
      progressLabel: provider.isLoading ? 'Building grid' : 'Cells filled',
      progressTrailing: provider.isLoading ? null : '$filledCount / 81',
      isWinner: provider.isWinner,
      winSubtitle: 'All 81 cells verified.',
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
              spacing: 1,
              showToolbar: true,
              keypadCount: 9,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isNetwork) ...[
                  SegmentedDifficultyBar(
                    options: const ['Easy', 'Medium', 'Hard'],
                    selected: provider.difficulty,
                    onSelected: (value) =>
                        provider.generateNewGame(difficulty: value),
                  ),
                  const SizedBox(height: 10),
                ],

                // 9x9 grid (pure Column/Row — never intercepts wheel scroll)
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
                      children: List.generate(9, (row) {
                        return Expanded(
                          child: Row(
                            children: List.generate(9, (col) {
                              final index = row * 9 + col;
                              final val = provider.board[index];
                              final isStarting = provider.puzzle[index] != 0;
                              final isSelected = provider.selectedCell == index;
                              final hasConflict = provider.hasConflict(index);

                              Color bg = c.background;
                              if (hasConflict) {
                                bg = c.accentSoft;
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
                                                color: col % 3 == 0
                                                    ? c.borderStrong
                                                    : c.border,
                                                width: col % 3 == 0 ? 1.5 : 0.75,
                                              ),
                                        top: row == 0
                                            ? BorderSide.none
                                            : BorderSide(
                                                color: row % 3 == 0
                                                    ? c.borderStrong
                                                    : c.border,
                                                width: row % 3 == 0 ? 1.5 : 0.75,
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
                const SizedBox(height: 10),

                // Compact control rail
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
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusControl),
                              border: Border.all(
                                color: provider.isNoteMode ? c.accent : c.border,
                                width: 1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: provider.isNoteMode
                                      ? const Color(0xFFEDEAE3)
                                      : c.bone,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  provider.isNoteMode ? 'Notes on' : 'Notes off',
                                  style: bodyStyle(
                                    context,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: provider.isNoteMode
                                        ? const Color(0xFFEDEAE3)
                                        : c.bone,
                                  ),
                                ),
                              ],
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
                          onTap: () {
                            final cellIdx = provider.selectedCell;
                            final success = provider.deleteNumber();
                            if (success && isNetwork) {
                              netManager.sendMessage('sudoku_delete', {
                                'index': cellIdx,
                              });
                            }
                          },
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusControl),
                              border: Border.all(color: c.border, width: 1),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.backspace_outlined,
                                  size: 14,
                                  color: c.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Clear cell',
                                  style: bodyStyle(
                                    context,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Rounded numeric keypad (1-9)
                Row(
                  children: List.generate(9, (i) {
                    final num = i + 1;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                        child: Material(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppTheme.radiusChip),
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
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusChip),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$num',
                                style: monoStyle(
                                  context,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: c.bone,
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

  Widget _cellContent(
    GalleryColors c,
    int val,
    List<int> cellNotes,
    bool isStarting,
    bool isSelected,
    bool hasConflict,
  ) {
    if (val != 0) {
      return Text(
        '$val',
        style: monoStyle(
          context,
          fontSize: 15,
          fontWeight: isStarting ? FontWeight.w500 : FontWeight.w400,
          color: hasConflict
              ? c.accent
              : isSelected
                  ? c.boneInk
                  : isStarting
                      ? c.bone
                      : c.accent,
        ),
      );
    }
    if (cellNotes.isNotEmpty) {
      return Column(
        children: List.generate(3, (r) {
          return Expanded(
            child: Row(
              children: List.generate(3, (col) {
                final n = r * 3 + col + 1;
                return Expanded(
                  child: Center(
                    child: Text(
                      cellNotes.contains(n) ? '$n' : '',
                      style: monoStyle(
                        context,
                        fontSize: 6.5,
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
