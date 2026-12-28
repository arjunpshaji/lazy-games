import 'package:flutter/material.dart';
import 'package:lazy_games/providers/minesweeper_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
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
      final isNetwork = args?['network'] ?? false;

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ms_setup') {
            final flatGrid = List<int>.from(packet['data']['grid']);
            _provider.setupNetworkBoard(flatGrid);
          } else if (packet['type'] == 'ms_reveal') {
            final idx = packet['data']['index'] as int;
            _provider.revealCell(idx);
          } else if (packet['type'] == 'ms_flag') {
            final idx = packet['data']['index'] as int;
            _provider.toggleFlag(idx);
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
      final wasFirstTap = !_provider.firstTapDone;
      _provider.revealCell(index);

      if (_provider.isGameOver) {
        AudioService.instance.mineExplode();
      } else {
        AudioService.instance.gameMove();
      }

      if (_netManager.isConnected) {
        if (wasFirstTap) {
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

  void _onCellLongPress(int index) {
    if (_provider.isGameOver || _provider.isWon) return;
    _provider.toggleFlag(index);
    if (_netManager.isConnected) {
      _netManager.sendMessage('ms_flag', {'index': index});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MinesweeperProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    final totalSafe = (100 - provider.numMines).clamp(1, 100);
    final safeRevealed = provider.grid
        .where((c) => c.isRevealed && !c.isMine)
        .length;

    Widget statusWidget;
    if (provider.isGameOver) {
      statusWidget = _statusPill('Mine detonated', AppTheme.danger);
    } else if (provider.isWon) {
      statusWidget = _statusPill('Sector cleared', AppTheme.success);
    } else {
      statusWidget = _statusPill(
        'Flags ${provider.flaggedCount} / ${provider.numMines}',
        AppTheme.accent,
      );
    }

    return GameShell(
      title: 'Minesweeper',
      rules:
          'Tap a cell to reveal it. Numbers count adjacent mines. Long press (or toggle Flag mode) to mark suspected mines. Clear all safe cells to win.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading ? null : safeRevealed / totalSafe,
      progressLabel: provider.isLoading ? 'Generating minefield' : 'Safe cells cleared',
      progressTrailing: provider.isLoading ? null : '$safeRevealed / $totalSafe',
      isWinner: provider.isWon,
      winSubtitle: 'All safe cells revealed',
      onReset: () {
        provider.setupGame();
        if (netManager.isConnected) {
          netManager.sendMessage('ms_reset', {});
        }
      },
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 10,
              spacing: 2,
              cellRadius: 4,
              showToolbar: true,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (provider.grid.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: AppTheme.panelDecoration(
                      color: AppTheme.graphitePanel,
                      borderRadius: AppTheme.radiusCard,
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 10,
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 2,
                        ),
                        itemCount: 100,
                        itemBuilder: (context, index) {
                          final cell = provider.grid[index];
                          return GestureDetector(
                            onTap: () => _onCellTap(index),
                            onLongPress: () => _onCellLongPress(index),
                            child: AnimatedContainer(
                              duration: AppTheme.motionFast,
                              decoration: _getCellDecoration(cell),
                              alignment: Alignment.center,
                              child: _buildCellContent(cell),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Precision Flag Mode segmented toggle
                GestureDetector(
                  onTap: () => setState(() => _tapToFlag = !_tapToFlag),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _tapToFlag
                          ? AppTheme.accentSoft
                          : AppTheme.graphitePanel,
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                      border: Border.all(
                        color: _tapToFlag
                            ? AppTheme.accent
                            : AppTheme.borderStrong,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _tapToFlag
                              ? Icons.flag_rounded
                              : Icons.flag_outlined,
                          size: 18,
                          color: _tapToFlag
                              ? AppTheme.accent
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _tapToFlag ? 'Flag mode active' : 'Tap to reveal',
                          style: AppTheme.buttonLabel.copyWith(
                            fontSize: 13,
                            color: _tapToFlag
                                ? AppTheme.accent
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _statusPill(String text, Color dotColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusChip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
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

  BoxDecoration _getCellDecoration(MinesweeperCell cell) {
    if (cell.isRevealed) {
      if (cell.isMine) {
        return BoxDecoration(
          color: AppTheme.danger,
          borderRadius: BorderRadius.circular(4),
        );
      }
      return BoxDecoration(
        color: AppTheme.obsidianCanvas,
        border: Border.all(color: AppTheme.borderHairline, width: 0.6),
        borderRadius: BorderRadius.circular(4),
      );
    }

    return BoxDecoration(
      color: cell.isFlagged ? AppTheme.elevatedSlate : AppTheme.anodizedCard,
      border: Border.all(
        color: cell.isFlagged
            ? AppTheme.danger.withValues(alpha: 0.55)
            : AppTheme.borderStrong,
        width: 0.8,
      ),
      borderRadius: BorderRadius.circular(4),
    );
  }

  Widget _buildCellContent(MinesweeperCell cell) {
    if (!cell.isRevealed) {
      if (cell.isFlagged) {
        return const Icon(Icons.flag_rounded, color: AppTheme.danger, size: 15);
      }
      return const SizedBox.shrink();
    }

    if (cell.isMine) {
      return const Icon(
        Icons.close_rounded,
        color: AppTheme.obsidianCanvas,
        size: 16,
      );
    }

    if (cell.neighborMines > 0) {
      Color numColor = AppTheme.info;
      if (cell.neighborMines == 2) numColor = AppTheme.success;
      if (cell.neighborMines == 3) numColor = AppTheme.warning;
      if (cell.neighborMines >= 4) numColor = AppTheme.danger;

      return Text(
        '${cell.neighborMines}',
        style: AppTheme.mono(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: numColor,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
