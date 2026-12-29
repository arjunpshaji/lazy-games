import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lazy_games/providers/memory_match_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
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
  bool _initialized = false;

  static const List<IconData> _cardIcons = [
    Icons.bolt_sharp,
    Icons.flight_sharp,
    Icons.diamond_outlined,
    Icons.rocket_launch_outlined,
    Icons.palette_outlined,
    Icons.music_note_sharp,
    Icons.workspace_premium_outlined,
    Icons.extension_outlined,
    Icons.pets_outlined,
    Icons.filter_drama_outlined,
    Icons.flash_on_sharp,
    Icons.local_florist_outlined,
    Icons.park_outlined,
    Icons.auto_awesome_outlined,
    Icons.hexagon_outlined,
    Icons.whatshot_outlined,
    Icons.category_outlined,
    Icons.public_sharp,
  ];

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
      final diff = _diffFromArgs(args);
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (_isOnline) {
        _roomManager = Provider.of<SupabaseRoomManager>(context, listen: false);
        final onlineRole =
            _roomManager!.role == OnlineRole.host ? 'host' : 'client';
        _roomManager!.addMessageListener(_handleOnlineMessage);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (onlineRole == 'host') {
            _generateAndSyncOnlineGame(diff);
          } else {
            final init = _roomManager?.gameState?['cards'] as List?;
            _provider.setupGame(
              isNetwork: true,
              role: onlineRole,
              isSolo: false,
              preShuffledCards: init?.cast<int>() ?? [],
            );
          }
        });
      } else if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'memory_setup') {
            _provider.setupGame(
              isNetwork: true,
              role: role,
              isSolo: false,
              preShuffledCards: List<int>.from(packet['data']['cards']),
            );
          } else if (packet['type'] == 'memory_tap') {
            _provider.handleNetworkTap(packet['data']['index'] as int);
          } else if (packet['type'] == 'memory_reset') {
            _generateAndSyncNetworkGame(_provider.difficulty);
          }
        };
        if (role == 'host') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _generateAndSyncNetworkGame(diff);
          });
        }
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _provider.setupGame(
              isNetwork: false,
              role: role,
              isSolo: isSolo,
              difficulty: diff,
            );
          }
        });
      }
    }
  }

  MemoryDifficulty _diffFromArgs(Map<String, dynamic>? args) {
    switch (args?['difficulty']) {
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
    final onlineRole =
        _roomManager?.role == OnlineRole.host ? 'host' : 'client';
    if (packet['type'] == 'game_state_update') {
      final data = packet['data'] as Map<String, dynamic>;
      if (data['type'] == 'memory_online_reset' && onlineRole == 'host') {
        _generateAndSyncOnlineGame(_provider.difficulty);
      } else if (data.containsKey('cards') && onlineRole != 'host') {
        _provider.setupGame(
          isNetwork: true,
          role: onlineRole,
          isSolo: false,
          preShuffledCards: (data['cards'] as List).cast<int>(),
        );
      } else if (data.containsKey('tapIndex')) {
        if (data['senderRole'] != null && data['senderRole'] != onlineRole) {
          _provider.handleNetworkTap(data['tapIndex'] as int);
        }
      }
    }
  }

  void _generateAndSyncOnlineGame(MemoryDifficulty diff) {
    _provider.setupGame(
      isNetwork: true,
      role: _roomManager?.role == OnlineRole.host ? 'host' : 'client',
      isSolo: false,
      difficulty: diff,
    );
    _roomManager?.sendGameState({
      'cards': _provider.cards,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void _generateAndSyncNetworkGame(MemoryDifficulty diff) {
    _provider.setupGame(isNetwork: true, role: 'host', isSolo: false, difficulty: diff);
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
  void dispose() {
    _roomManager?.removeMessageListener(_handleOnlineMessage);
    _netManager.onMessageReceived = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<MemoryMatchProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final playable = provider.cards.where((v) => v != -1).length;
    final matched = provider.matched.where((m) => m).length;
    final cols = provider.gridColumns;
    final total = provider.totalCards;
    final rows = (total / cols).ceil();

    final canReset = !(provider.isNetworkGame &&
        provider.myRole != 'host' &&
        provider.isGameOver);

    void doReset() {
      if (_isOnline) {
        _roomManager?.sendGameState({
          'type': 'memory_online_reset',
          'ts': DateTime.now().millisecondsSinceEpoch,
        });
        if (_roomManager?.role == OnlineRole.host) {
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

    final win1 = provider.player1Score > provider.player2Score;
    final isDraw =
        !provider.isSolo && provider.player1Score == provider.player2Score;
    final iWon = provider.isNetworkGame &&
        ((provider.myRole == 'host' && win1) ||
            (provider.myRole == 'client' && !win1));

    return GameShell(
      title: 'Memory Match',
      rules:
          'Flip slabs to match identical ${provider.difficulty == MemoryDifficulty.high ? 'triplets' : 'pairs'}. Matching grants another turn.',
      statusWidget: StatusBadge(
        label: provider.isGameOver
            ? (provider.isSolo
                ? 'Complete · ${provider.moves} moves'
                : (isDraw ? 'Match draw' : (win1 ? 'Player 1 wins' : 'Player 2 wins')))
            : (provider.isSolo
                ? 'Solo · ${provider.moves} moves'
                : (provider.isPlayer1Turn ? 'Turn · P1' : 'Turn · P2')),
        dotColor: provider.isGameOver ? c.success : c.accent,
      ),
      progressValue: playable == 0 ? 0 : matched / playable,
      progressLabel: 'Matched',
      progressTrailing: '$matched / $playable',
      isWinner: provider.isSolo
          ? provider.isGameOver
          : (provider.isNetworkGame
              ? (provider.isGameOver && iWon)
              : (provider.isGameOver && !isDraw)),
      winSubtitle: provider.isSolo
          ? 'Cleared in ${provider.moves} moves.'
          : (win1 ? 'Player 1 matched more.' : 'Player 2 matched more.'),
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
              padding: const EdgeInsets.only(bottom: 12),
              child: SegmentedDifficultyBar(
                options: const ['4×4', '6×6', '7×7'],
                selected: provider.difficulty == MemoryDifficulty.high
                    ? '7×7'
                    : (provider.difficulty == MemoryDifficulty.medium
                        ? '6×6'
                        : '4×4'),
                onSelected: (label) {
                  final diff = label == '7×7'
                      ? MemoryDifficulty.high
                      : (label == '6×6'
                          ? MemoryDifficulty.medium
                          : MemoryDifficulty.easy);
                  _changeDifficulty(diff);
                },
              ),
            ),

          if (provider.cards.isNotEmpty)
            AspectRatio(
              aspectRatio: cols / rows,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: c.borderStrong, width: 1.2),
                ),
                child: Column(
                  children: List.generate(rows, (r) {
                    return Expanded(
                      child: Row(
                        children: List.generate(cols, (col) {
                          final index = r * cols + col;
                          if (index >= total || provider.cards[index] == -1) {
                            return const Expanded(child: SizedBox.shrink());
                          }
                          final cardVal = provider.cards[index];
                          final isFlipped = provider.flipped[index];
                          final isMatched = provider.matched[index];

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: GestureDetector(
                                onTap: () async {
                                  if (provider.isMyTurn &&
                                      !isFlipped &&
                                      !isMatched &&
                                      !provider.isWaiting) {
                                    AudioService.instance.cardFlip();
                                    if (await provider.handleCardTap(index)) {
                                      if (_isOnline) {
                                        final sr =
                                            _roomManager?.role == OnlineRole.host
                                                ? 'host'
                                                : 'client';
                                        _roomManager?.sendGameState({
                                          'tapIndex': index,
                                          'senderRole': sr,
                                          'ts': DateTime.now()
                                              .millisecondsSinceEpoch,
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
                                  duration: const Duration(milliseconds: 220),
                                  transitionBuilder: _flipTransition,
                                  child: isFlipped || isMatched
                                      ? Container(
                                          key: ValueKey('m-$index-f'),
                                          decoration: BoxDecoration(
                                            color: isMatched ? c.bone : c.accent,
                                            borderRadius: BorderRadius.circular(
                                                AppTheme.radiusChip),
                                            border: Border.all(
                                              color: isMatched ? c.bone : c.accent,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            cardVal >= 0 &&
                                                    cardVal < _cardIcons.length
                                                ? _cardIcons[cardVal]
                                                : Icons.help_outline_rounded,
                                            color: isMatched
                                                ? c.boneInk
                                                : const Color(0xFFEDEAE3),
                                            size: cols > 5 ? 18 : 26,
                                          ),
                                        )
                                      : Container(
                                          key: ValueKey('m-$index-b'),
                                          decoration: BoxDecoration(
                                            color: c.background,
                                            borderRadius: BorderRadius.circular(
                                                AppTheme.radiusChip),
                                            border: Border.all(
                                              color: c.borderStrong,
                                              width: 1,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color: c.borderStrong,
                                              shape: BoxShape.circle,
                                            ),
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
        ],
      ),
    );
  }

  Widget _flipTransition(Widget child, Animation<double> anim) {
    final rot = Tween<double>(begin: pi, end: 0.0).animate(anim);
    return AnimatedBuilder(
      animation: rot,
      child: child,
      builder: (context, child) {
        final isUnder = (const ValueKey(true) != child?.key);
        final v = isUnder ? min(rot.value, pi / 2) : rot.value;
        return Transform(
          transform: Matrix4.rotationY(v),
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }
}
