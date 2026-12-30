import 'package:flutter/material.dart';
import 'package:lazy_games/providers/minesweeper_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class MinesweeperScreen extends StatefulWidget {
  const MinesweeperScreen({super.key});

  @override
  State<MinesweeperScreen> createState() => _MinesweeperScreenState();
}

class _MinesweeperScreenState extends State<MinesweeperScreen> {
  late NetworkManager _netManager;
  late MinesweeperProvider _provider;
  bool _tapToFlag = false;
  bool _netInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<MinesweeperProvider>(context, listen: false);
      _netInitialized = true;
      _provider.setupGame();

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args?['network'] == true) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ms_setup') {
            _provider.setupNetworkBoard(List<int>.from(packet['data']['grid']));
          } else if (packet['type'] == 'ms_reveal') {
            _provider.revealCell(packet['data']['index'] as int);
          } else if (packet['type'] == 'ms_flag') {
            _provider.toggleFlag(packet['data']['index'] as int);
          } else if (packet['type'] == 'ms_reset') {
            _provider.setupGame();
          }
        };
      }
    });
  }

  void _onCellTap(int index) {
    if (_provider.isGameOver || _provider.isWon) return;
    if (_tapToFlag) {
      _provider.toggleFlag(index);
      if (_netManager.isConnected) {
        _netManager.sendMessage('ms_flag', {'index': index});
      }
    } else {
      final wasFirst = !_provider.firstTapDone;
      _provider.revealCell(index);
      if (_provider.isGameOver) {
        AudioService.instance.mineExplode();
      } else {
        AudioService.instance.gameMove();
      }
      if (_netManager.isConnected) {
        if (wasFirst) {
          Future.delayed(const Duration(milliseconds: 100), () {
            if (!mounted) return;
            _netManager.sendMessage('ms_setup', {
              'grid': _provider.getFlatGrid(),
            });
          });
        } else {
          _netManager.sendMessage('ms_reveal', {'index': index});
        }
      }
    }
  }

  @override
  void dispose() {
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<MinesweeperProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final totalSafe = (100 - provider.numMines).clamp(1, 100);
    final safeCleared =
        provider.grid.where((e) => e.isRevealed && !e.isMine).length;

    return GameShell(
      title: 'Minesweeper',
      rules:
          'Tap to reveal safe cells. Numbers count neighboring mines. Long press or toggle Flag Mode to mark suspected mines.',
      statusWidget: StatusBadge(
        label: provider.isGameOver
            ? 'Mine detonated'
            : provider.isWon
                ? 'Sector cleared'
                : 'Flags ${provider.flaggedCount} / ${provider.numMines}',
        dotColor: provider.isGameOver
            ? c.playerB
            : (provider.isWon ? c.success : c.bone),
      ),
      progressValue: provider.isLoading ? null : safeCleared / totalSafe,
      progressLabel: provider.isLoading ? 'Generating field' : 'Safe cells',
      progressTrailing: provider.isLoading ? null : '$safeCleared / $totalSafe',
      isWinner: provider.isWon,
      winSubtitle: 'All safe sectors cleared.',
      onReset: () {
        provider.setupGame();
        if (netManager.isConnected) netManager.sendMessage('ms_reset', {});
      },
      child: provider.isLoading
          ? const AppBoardSkeleton(crossAxisCount: 10, spacing: 1, showToolbar: true)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (provider.grid.isNotEmpty)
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
                        children: List.generate(10, (row) {
                          return Expanded(
                            child: Row(
                              children: List.generate(10, (col) {
                                final index = row * 10 + col;
                                final cell = provider.grid[index];
                                Color bg = c.surfaceRaised;
                                if (cell.isRevealed) {
                                  bg = cell.isMine ? c.playerB : c.background;
                                } else if (cell.isFlagged) {
                                  bg = c.bone;
                                }

                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () => _onCellTap(index),
                                    onLongPress: () {
                                      if (!provider.isGameOver && !provider.isWon) {
                                        provider.toggleFlag(index);
                                        if (netManager.isConnected) {
                                          netManager.sendMessage('ms_flag', {'index': index});
                                        }
                                      }
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: bg,
                                        border: Border(
                                          left: col == 0
                                              ? BorderSide.none
                                              : BorderSide(color: c.border, width: 0.75),
                                          top: row == 0
                                              ? BorderSide.none
                                              : BorderSide(color: c.border, width: 0.75),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: _cellContent(c, cell),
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
                Material(
                  color: _tapToFlag ? c.playerB : c.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    onTap: () => setState(() => _tapToFlag = !_tapToFlag),
                    child: Container(
                      width: double.infinity,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                        border: Border.all(
                          color: _tapToFlag ? c.playerB : c.borderStrong,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _tapToFlag ? Icons.flag_rounded : Icons.flag_outlined,
                            size: 16,
                            color: _tapToFlag ? const Color(0xFFEDEAE3) : c.bone,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _tapToFlag
                                ? 'Flag mode active'
                                : 'Tap to reveal · Switch to flag',
                            style: bodyStyle(
                              context,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _tapToFlag ? const Color(0xFFEDEAE3) : c.bone,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _cellContent(GalleryColors c, MinesweeperCell cell) {
    if (!cell.isRevealed) {
      if (cell.isFlagged) {
        return Icon(Icons.flag_rounded, size: 13, color: c.playerB);
      }
      return const SizedBox.shrink();
    }
    if (cell.isMine) {
      return const Icon(Icons.close_rounded, size: 14, color: Color(0xFFEDEAE3));
    }
    if (cell.neighborMines > 0) {
      Color nc = c.bone;
      if (cell.neighborMines == 1) nc = c.info;
      if (cell.neighborMines == 2) nc = c.success;
      if (cell.neighborMines == 3) nc = c.warning;
      if (cell.neighborMines >= 4) nc = c.playerB;
      return Text(
        '${cell.neighborMines}',
        style: monoStyle(
          context,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: nc,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
