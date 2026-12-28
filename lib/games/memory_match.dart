import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lazy_games/providers/memory_match_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:provider/provider.dart';

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late NetworkManager _netManager;
  late MemoryMatchProvider _provider;
  SupabaseRoomManager? _roomManager;
  bool _isOnline = false;

  /// 18 crisp vector icons replacing emoji cards.
  static const List<IconData> _cardIcons = [
    Icons.bolt_rounded,
    Icons.flight_outlined,
    Icons.diamond_outlined,
    Icons.rocket_launch_outlined,
    Icons.palette_outlined,
    Icons.music_note_rounded,
    Icons.workspace_premium_outlined,
    Icons.extension_outlined,
    Icons.pets_outlined,
    Icons.filter_drama_outlined,
    Icons.flash_on_outlined,
    Icons.local_florist_outlined,
    Icons.park_outlined,
    Icons.auto_awesome_outlined,
    Icons.hexagon_outlined,
    Icons.whatshot_outlined,
    Icons.category_outlined,
    Icons.public_rounded,
  ];

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<MemoryMatchProvider>(context, listen: false);

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;
      _isOnline = args?['online'] ?? false;
      final isSolo = args?['isSolo'] ?? false;
      final difficulty = _difficultyFromArgs(args);
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (_isOnline) {
        _roomManager = Provider.of<SupabaseRoomManager>(context, listen: false);
        final onlineRole = _roomManager!.role == OnlineRole.host
            ? 'host'
            : 'client';
        _roomManager!.addMessageListener(_handleOnlineMessage);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (onlineRole == 'host') {
            _generateAndSyncOnlineGame(difficulty);
          } else {
            final initialCards = _roomManager?.gameState?['cards'] as List?;
            if (initialCards != null && initialCards.isNotEmpty) {
              _provider.setupGame(
                isNetwork: true,
                role: onlineRole,
                isSolo: false,
                preShuffledCards: initialCards.cast<int>(),
              );
            } else {
              _provider.setupGame(
                isNetwork: true,
                role: onlineRole,
                isSolo: false,
                preShuffledCards: [],
              );
            }
          }
        });
      } else if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'memory_setup') {
            final cards = List<int>.from(packet['data']['cards']);
            _provider.setupGame(
              isNetwork: true,
              role: role,
              isSolo: false,
              preShuffledCards: cards,
            );
          } else if (packet['type'] == 'memory_tap') {
            final idx = packet['data']['index'] as int;
            _provider.handleNetworkTap(idx);
          } else if (packet['type'] == 'memory_reset') {
            _generateAndSyncNetworkGame(_provider.difficulty);
          }
        };

        if (role == 'host') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _generateAndSyncNetworkGame(difficulty);
          });
        }
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _provider.setupGame(
            isNetwork: false,
            role: role,
            isSolo: isSolo,
            difficulty: difficulty,
          );
        });
      }
    }
  }

  MemoryDifficulty _difficultyFromArgs(Map<String, dynamic>? args) {
    final raw = args?['difficulty'] as String?;
    switch (raw) {
      case 'medium':
        return MemoryDifficulty.medium;
      case 'hard':
      case 'high':
        return MemoryDifficulty.high;
      default:
        return MemoryDifficulty.easy;
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> packet) {
    final onlineRole = _roomManager?.role == OnlineRole.host
        ? 'host'
        : 'client';
    if (packet['type'] == 'game_state_update') {
      final data = packet['data'] as Map<String, dynamic>;
      if (data['type'] == 'memory_online_reset') {
        if (onlineRole == 'host') {
          _generateAndSyncOnlineGame(_provider.difficulty);
        }
      } else if (data.containsKey('cards')) {
        if (onlineRole != 'host') {
          final cards = (data['cards'] as List).cast<int>();
          _provider.setupGame(
            isNetwork: true,
            role: onlineRole,
            isSolo: false,
            preShuffledCards: cards,
          );
        }
      } else if (data.containsKey('tapIndex')) {
        final senderRole = data['senderRole'] as String?;
        if (senderRole != null && senderRole != onlineRole) {
          final idx = data['tapIndex'] as int;
          _provider.handleNetworkTap(idx);
        }
      }
    }
  }

  void _generateAndSyncOnlineGame(MemoryDifficulty difficulty) {
    _provider.setupGame(
      isNetwork: true,
      role: _roomManager?.role == OnlineRole.host ? 'host' : 'client',
      isSolo: false,
      difficulty: difficulty,
    );
    _roomManager?.sendGameState({
      'cards': _provider.cards,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  void dispose() {
    _roomManager?.removeMessageListener(_handleOnlineMessage);
    _netManager.onMessageReceived = null;
    super.dispose();
  }

  void _generateAndSyncNetworkGame(MemoryDifficulty difficulty) {
    _provider.setupGame(
      isNetwork: true,
      role: 'host',
      isSolo: false,
      difficulty: difficulty,
    );
    _netManager.sendMessage('memory_setup', {'cards': _provider.cards});
  }

  void _changeDifficulty(MemoryDifficulty diff) {
    if (_isOnline) {
      _generateAndSyncOnlineGame(diff);
    } else if (_provider.isNetworkGame) {
      _generateAndSyncNetworkGame(diff);
      _netManager.sendMessage('memory_reset', {});
    } else {
      _provider.setupGame(
        isNetwork: false,
        role: 'host',
        isSolo: _provider.isSolo,
        difficulty: diff,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MemoryMatchProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    final playableCount = provider.cards.where((v) => v != -1).length;
    final matchedCount = provider.matched.where((m) => m).length;

    final canReset = !(provider.isNetworkGame &&
        provider.myRole != 'host' &&
        provider.isGameOver);
    void doReset() {
      if (_isOnline) {
        _roomManager?.sendGameState({
          'type': 'memory_online_reset',
          'ts': DateTime.now().millisecondsSinceEpoch,
        });
        final onlineRole = _roomManager?.role == OnlineRole.host
            ? 'host'
            : 'client';
        if (onlineRole == 'host') {
          _generateAndSyncOnlineGame(provider.difficulty);
        }
      } else if (provider.isNetworkGame) {
        _generateAndSyncNetworkGame(provider.difficulty);
        netManager.sendMessage('memory_reset', {});
      } else {
        provider.setupGame(
          isNetwork: false,
          role: 'host',
          isSolo: provider.isSolo,
          difficulty: provider.difficulty,
        );
      }
    }

    Widget statusWidget;
    if (provider.isGameOver) {
      final isDraw =
          !provider.isSolo && provider.player1Score == provider.player2Score;
      String winnerText;
      Color dotColor;
      if (provider.isSolo) {
        winnerText = 'All groups matched';
        dotColor = AppTheme.success;
      } else if (isDraw) {
        winnerText = 'Match draw';
        dotColor = AppTheme.warning;
      } else {
        final win1 = provider.player1Score > provider.player2Score;
        if (provider.isNetworkGame) {
          final iWon =
              (provider.myRole == 'host' && win1) ||
              (provider.myRole == 'client' && !win1);
          winnerText = iWon ? 'You win' : 'Opponent wins';
          dotColor = iWon ? AppTheme.success : AppTheme.danger;
        } else {
          winnerText = win1 ? 'Player 1 wins' : 'Player 2 wins';
          dotColor = AppTheme.success;
        }
      }

      statusWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _statusPill(winnerText, dotColor),
          if (isDraw && canReset) ...[
            const SizedBox(height: 10),
            GlassButton(
              isFullWidth: false,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Play again'),
              isPrimary: true,
              onPressed: doReset,
            ),
          ],
        ],
      );
    } else {
      final dotColor = provider.isPlayer1Turn
          ? AppTheme.playerA
          : AppTheme.playerB;
      final turnText = provider.isSolo
          ? 'Solo mode'
          : provider.isNetworkGame
              ? (provider.isMyTurn ? 'Your turn' : 'Opponent turn')
              : (provider.isPlayer1Turn
                  ? 'Player 1 turn'
                  : 'Player 2 turn');
      statusWidget = _statusPill(turnText, dotColor);
    }

    final hasWinner =
        provider.isGameOver && provider.player1Score != provider.player2Score;
    final win1 = provider.player1Score > provider.player2Score;
    final iWon =
        provider.isNetworkGame &&
        ((provider.myRole == 'host' && win1) ||
            (provider.myRole == 'client' && !win1));

    final isWinner = provider.isSolo
        ? provider.isGameOver
        : (provider.isNetworkGame ? (provider.isGameOver && iWon) : hasWinner);
    final winSubtitle = provider.isSolo
        ? 'Completed in ${provider.moves} moves'
        : (provider.isNetworkGame
            ? 'You matched more groups'
            : (win1 ? 'Player 1 matched more groups' : 'Player 2 matched more groups'));

    final cols = provider.gridColumns;
    final total = provider.totalCards;

    return GameShell(
      title: 'Memory Match',
      rules:
          'Flip cards to find matching ${provider.difficulty == MemoryDifficulty.high ? 'triplets' : 'pairs'}. Every match earns another turn.',
      statusWidget: statusWidget,
      progressValue: playableCount == 0 ? 0 : matchedCount / playableCount,
      progressLabel: 'Cards matched',
      progressTrailing: '$matchedCount / $playableCount',
      isWinner: isWinner,
      winSubtitle: winSubtitle,
      isOnlineGame: _isOnline,
      isInProgress: !provider.isGameOver &&
          (provider.flipped.contains(true) || provider.matched.contains(true)),
      onReset: canReset ? doReset : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.cards.isNotEmpty &&
              (!provider.isNetworkGame || provider.myRole == 'host'))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: MemoryDifficulty.values.map((diff) {
                  final active = provider.difficulty == diff;
                  final label = diff == MemoryDifficulty.high
                      ? 'Hard 7x7'
                      : diff == MemoryDifficulty.medium
                          ? 'Medium 6x6'
                          : 'Easy 4x4';
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: GestureDetector(
                      onTap: () => _changeDifficulty(diff),
                      child: AnimatedContainer(
                        duration: AppTheme.motionFast,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                          label,
                          style: AppTheme.buttonLabel.copyWith(
                            fontSize: 12,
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
            ),

          Row(
            children: provider.isSolo
                ? [
                    Expanded(
                      child: _buildPlayerScore(
                        'Groups',
                        provider.player1Score,
                        AppTheme.accent,
                        true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildPlayerScore(
                        'Moves',
                        provider.moves,
                        AppTheme.textSecondary,
                        false,
                      ),
                    ),
                  ]
                : [
                    Expanded(
                      child: _buildPlayerScore(
                        provider.isNetworkGame
                            ? (provider.myRole == 'host'
                                ? 'You (P1)'
                                : 'Opp (P1)')
                            : 'Player 1',
                        provider.player1Score,
                        AppTheme.playerA,
                        provider.isPlayer1Turn,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildPlayerScore(
                        provider.isNetworkGame
                            ? (provider.myRole == 'client'
                                ? 'You (P2)'
                                : 'Opp (P2)')
                            : 'Player 2',
                        provider.player2Score,
                        AppTheme.playerB,
                        !provider.isPlayer1Turn,
                      ),
                    ),
                  ],
          ),
          const SizedBox(height: 16),

          if (provider.cards.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.graphitePanel,
                borderRadius: AppTheme.radiusCard,
              ),
              child: AspectRatio(
                aspectRatio: cols / ((total / cols).ceil()),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: cols > 5 ? 6 : 8,
                    mainAxisSpacing: cols > 5 ? 6 : 8,
                  ),
                  itemCount: total,
                  itemBuilder: (context, index) {
                    final cardValue = provider.cards[index];
                    if (cardValue == -1) return const SizedBox.shrink();

                    final isFlipped = provider.flipped[index];
                    final isMatched = provider.matched[index];

                    return GestureDetector(
                      onTap: () async {
                        if (provider.isMyTurn &&
                            !isFlipped &&
                            !isMatched &&
                            !provider.isWaiting) {
                          AudioService.instance.cardFlip();
                          final success = await provider.handleCardTap(index);
                          if (success) {
                            if (_isOnline) {
                              final senderRole =
                                  _roomManager?.role == OnlineRole.host
                                      ? 'host'
                                      : 'client';
                              _roomManager?.sendGameState({
                                'tapIndex': index,
                                'senderRole': senderRole,
                                'ts': DateTime.now().millisecondsSinceEpoch,
                              });
                            } else if (provider.isNetworkGame) {
                              netManager.sendMessage('memory_tap', {
                                'index': index,
                              });
                            }
                          }
                        }
                      },
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        transitionBuilder: _transitionBuilder,
                        layoutBuilder: (widget, list) =>
                            Stack(children: [widget!, ...list]),
                        child: isFlipped || isMatched
                            ? Container(
                                key: ValueKey('card-$index-front'),
                                decoration: BoxDecoration(
                                  color: isMatched
                                      ? AppTheme.successSoft
                                      : AppTheme.elevatedSlate,
                                  borderRadius: BorderRadius.circular(
                                    cols > 5 ? 7 : 10,
                                  ),
                                  border: Border.all(
                                    color: isMatched
                                        ? AppTheme.success
                                        : AppTheme.accent,
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  cardValue >= 0 &&
                                          cardValue < _cardIcons.length
                                      ? _cardIcons[cardValue]
                                      : Icons.help_outline_rounded,
                                  color: isMatched
                                      ? AppTheme.success
                                      : AppTheme.textPrimary,
                                  size: cols > 5 ? 20 : 28,
                                ),
                              )
                            : Container(
                                key: ValueKey('card-$index-back'),
                                decoration: BoxDecoration(
                                  color: AppTheme.anodizedCard,
                                  borderRadius: BorderRadius.circular(
                                    cols > 5 ? 7 : 10,
                                  ),
                                  border: Border.all(
                                    color: AppTheme.borderStrong,
                                    width: 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.borderStrong,
                                    shape: BoxShape.circle,
                                  ),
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

  Widget _buildPlayerScore(
    String label,
    int score,
    Color color,
    bool isActive,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: AppTheme.panelDecoration(
        color: isActive ? AppTheme.elevatedSlate : AppTheme.anodizedCard,
        borderColor: isActive ? color.withValues(alpha: 0.65) : AppTheme.borderHairline,
        borderRadius: AppTheme.radiusControl,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.mono(
              fontSize: 11,
              color: isActive ? AppTheme.textPrimary : AppTheme.textMuted,
            ),
          ),
          Text(
            '$score',
            style: AppTheme.mono(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isActive ? color : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _transitionBuilder(Widget child, Animation<double> animation) {
    final rotateAnim = Tween<double>(begin: pi, end: 0.0).animate(animation);
    return AnimatedBuilder(
      animation: rotateAnim,
      child: child,
      builder: (context, child) {
        final isUnder = (const ValueKey(true) != child?.key);
        var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
        tilt = isUnder ? -tilt : tilt;
        final value = isUnder
            ? min(rotateAnim.value, pi / 2)
            : rotateAnim.value;
        return Transform(
          transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }
}
