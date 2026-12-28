import 'package:flutter/material.dart';
import 'package:lazy_games/providers/sliding_puzzle_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class SlidingPuzzleScreen extends StatefulWidget {
  const SlidingPuzzleScreen({super.key});

  @override
  State<SlidingPuzzleScreen> createState() => _SlidingPuzzleScreenState();
}

class _SlidingPuzzleScreenState extends State<SlidingPuzzleScreen> {
  late NetworkManager _netManager;
  late SlidingPuzzleProvider _provider;
  bool _netInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<SlidingPuzzleProvider>(context, listen: false);
      _netInitialized = true;

      _provider.setupGame();

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'sp_setup') {
            final layout = List<int>.from(packet['data']['layout']);
            _provider.setupNetworkPuzzle(layout);
          } else if (packet['type'] == 'sp_won') {
            _provider.markOpponentWon();
          } else if (packet['type'] == 'sp_reset') {
            _generateAndSyncNetworkGame();
          }
        };

        if (role == 'host') {
          _generateAndSyncNetworkGame();
        }
      } else {
        _provider.startPuzzle();
      }
    });
  }

  void _generateAndSyncNetworkGame() async {
    await _provider.startPuzzle();
    if (!mounted) return;
    _netManager.sendMessage('sp_setup', {'layout': _provider.board});
  }

  @override
  void dispose() {
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SlidingPuzzleProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    int inOrder = 0;
    for (int i = 0; i < provider.board.length && i < 15; i++) {
      if (provider.board[i] == i + 1) inOrder++;
    }

    String statusText;
    Color dotColor;
    if (provider.isWon) {
      statusText = 'Solved in ${provider.moves} moves';
      dotColor = AppTheme.success;
    } else if (provider.isOpponentWon) {
      statusText = 'Opponent finished first';
      dotColor = AppTheme.danger;
    } else {
      statusText = 'Moves: ${provider.moves}';
      dotColor = AppTheme.accent;
    }

    final statusWidget = Container(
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
            statusText,
            style: AppTheme.mono(fontSize: 12, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );

    return GameShell(
      title: 'Sliding Puzzle',
      rules:
          'Tap any tile adjacent to the empty slot to slide it. Order all tiles from 1 to 15 from top-left to bottom-right.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading ? null : inOrder / 15,
      progressLabel: provider.isLoading ? 'Shuffling board' : 'Tiles in place',
      progressTrailing: provider.isLoading ? null : '$inOrder / 15',
      isWinner: provider.isWon,
      winSubtitle: 'All 15 tiles aligned in ${provider.moves} moves',
      isInProgress:
          (!provider.isWon && !provider.isOpponentWon) && provider.moves > 0,
      onReset:
          netManager.isConnected &&
              netManager.role != NetworkRole.host &&
              (provider.isWon || provider.isOpponentWon)
          ? null
          : () {
              if (netManager.isConnected) {
                if (netManager.role == NetworkRole.host) {
                  _generateAndSyncNetworkGame();
                  netManager.sendMessage('sp_reset', {});
                } else {
                  netManager.sendMessage('sp_reset', {});
                }
              } else {
                provider.startPuzzle();
              }
            },
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 4,
              spacing: 8,
              cellRadius: 10,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (provider.board.isNotEmpty)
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
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: 16,
                        itemBuilder: (context, index) {
                          final tileVal = provider.board[index];

                          if (tileVal == 0) {
                            return Container(
                              decoration: BoxDecoration(
                                color: AppTheme.obsidianCanvas,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppTheme.borderHairline,
                                  width: 0.8,
                                ),
                              ),
                            );
                          }

                          final isCorrect = tileVal == index + 1;

                          return GestureDetector(
                            onTap: () {
                              final moved = provider.moveTile(index);
                              if (moved) {
                                AudioService.instance.tileSlide();
                                if (provider.isWon && netManager.isConnected) {
                                  netManager.sendMessage('sp_won', {});
                                }
                              }
                            },
                            child: AnimatedContainer(
                              duration: AppTheme.motionFast,
                              curve: AppTheme.calmCurve,
                              decoration: BoxDecoration(
                                color: isCorrect
                                    ? AppTheme.successSoft
                                    : AppTheme.elevatedSlate,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isCorrect
                                      ? AppTheme.success.withValues(alpha: 0.6)
                                      : AppTheme.borderStrong,
                                  width: 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$tileVal',
                                style: AppTheme.mono(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: isCorrect
                                      ? AppTheme.success
                                      : AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
