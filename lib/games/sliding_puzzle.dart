import 'package:flutter/material.dart';
import 'package:lazy_games/providers/sliding_puzzle_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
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
            _provider.setupNetworkPuzzle(List<int>.from(packet['data']['layout']));
          } else if (packet['type'] == 'sp_won') {
            _provider.markOpponentWon();
          } else if (packet['type'] == 'sp_reset') {
            _generateAndSyncNetworkGame();
          }
        };
        if (role == 'host') _generateAndSyncNetworkGame();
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
    final c = galleryColors(context);
    final provider = Provider.of<SlidingPuzzleProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    int inOrder = 0;
    for (int i = 0; i < provider.board.length && i < 15; i++) {
      if (provider.board[i] == i + 1) inOrder++;
    }

    return GameShell(
      title: 'Sliding Puzzle',
      rules:
          'Tap any slab adjacent to the empty slot to slide it. Order all tiles from 1 to 15.',
      statusWidget: StatusBadge(
        label: provider.isWon
            ? 'Solved · ${provider.moves} moves'
            : provider.isOpponentWon
                ? 'Opponent finished first'
                : 'Moves · ${provider.moves}',
        dotColor: provider.isWon
            ? c.success
            : (provider.isOpponentWon ? c.accent : c.bone),
      ),
      progressValue: provider.isLoading ? null : inOrder / 15,
      progressLabel: provider.isLoading ? 'Shuffling tiles' : 'In position',
      progressTrailing: provider.isLoading ? null : '$inOrder / 15',
      isWinner: provider.isWon,
      winSubtitle: 'All 15 tiles aligned in ${provider.moves} moves.',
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
                }
                netManager.sendMessage('sp_reset', {});
              } else {
                provider.startPuzzle();
              }
            },
      child: provider.isLoading
          ? const AppBoardSkeleton(crossAxisCount: 4, spacing: 4)
          : provider.board.isEmpty
              ? const SizedBox.shrink()
              : AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    padding: const EdgeInsets.all(8),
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
                              final tileVal = provider.board[index];
                              final isCorrect = tileVal != 0 && tileVal == index + 1;

                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: tileVal == 0
                                      ? Container(
                                          decoration: BoxDecoration(
                                            color: c.background,
                                            borderRadius: BorderRadius.circular(
                                                AppTheme.radiusChip),
                                            border: Border.all(color: c.border, width: 1),
                                          ),
                                        )
                                      : GestureDetector(
                                          onTap: () {
                                            if (provider.moveTile(index)) {
                                              AudioService.instance.tileSlide();
                                              if (provider.isWon &&
                                                  netManager.isConnected) {
                                                netManager.sendMessage('sp_won', {});
                                              }
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: AppTheme.motionFast,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: isCorrect
                                                    ? const [
                                                        QuestColors.btnGoldLight,
                                                        QuestColors.btnGold,
                                                      ]
                                                    : const [
                                                        QuestColors.parchmentLight,
                                                        QuestColors.parchmentBase,
                                                      ],
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(
                                                color: QuestColors.woodOutline,
                                                width: 2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: isCorrect
                                                      ? QuestColors.btnGoldLip
                                                      : QuestColors.parchmentEdge,
                                                  offset: const Offset(0, 3),
                                                  blurRadius: 0,
                                                ),
                                              ],
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              '$tileVal',
                                              style: displayStyle(
                                                context,
                                                fontSize: 34,
                                                color: QuestColors.parchmentInk,
                                                height: 1.0,
                                              ),
                                            ),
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
    );
  }
}
