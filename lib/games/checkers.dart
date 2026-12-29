import 'package:flutter/material.dart';
import 'package:lazy_games/providers/checkers_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class CheckersScreen extends StatefulWidget {
  const CheckersScreen({super.key});

  @override
  State<CheckersScreen> createState() => _CheckersScreenState();
}

class _CheckersScreenState extends State<CheckersScreen> {
  late NetworkManager _netManager;
  late CheckersProvider _provider;
  SupabaseRoomManager? _roomManager;
  bool _isOnline = false;
  bool _netInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_netInitialized) {
      _netInitialized = true;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<CheckersProvider>(context, listen: false);

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;
      _isOnline = args?['online'] ?? false;
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (_isOnline) {
        _roomManager = Provider.of<SupabaseRoomManager>(context, listen: false);
        _roomManager?.addMessageListener(_handleOnlineMessage);
        final onlineRole =
            _roomManager?.role == OnlineRole.host ? 'host' : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
      } else {
        _provider.setupGame(isNetwork: isNetwork, role: role);
      }

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'checkers_move') {
            _provider.handleNetworkMove(
              packet['data']['from'] as int,
              packet['data']['to'] as int,
            );
          } else if (packet['type'] == 'checkers_reset') {
            _provider.setupGame(isNetwork: true, role: role);
          }
        };
      }
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> data) {
    if (data['type'] == 'checkers_online_move') {
      _provider.handleNetworkMove(data['from'] as int, data['to'] as int);
    } else if (data['type'] == 'checkers_online_reset') {
      final onlineRole =
          _roomManager?.role == OnlineRole.host ? 'host' : 'client';
      _provider.setupGame(isNetwork: true, role: onlineRole);
    }
  }

  @override
  void dispose() {
    _roomManager?.removeMessageListener(_handleOnlineMessage);
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<CheckersProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final p1 = provider.board.where((p) => p == 1 || p == 2).length;
    final p2 = provider.board.where((p) => p == 3 || p == 4).length;
    final captured = (24 - (p1 + p2)).clamp(0, 24);

    String statusText;
    if (provider.winner != 0) {
      statusText = provider.winner == 1 ? 'Vermilion Wins' : 'Bone Wins';
    } else {
      statusText = provider.isNetworkGame
          ? (provider.isMyTurn ? 'Your Turn' : 'Opponent Turn')
          : (provider.isPlayer1Turn ? 'Turn · Vermilion' : 'Turn · Bone');
    }

    final iWon =
        (provider.myRole == 'host' && provider.winner == 1) ||
        (provider.myRole == 'client' && provider.winner == 2);

    return GameShell(
      title: 'Checkers',
      rules:
          'Move diagonally forward on dark squares. Jump opponent pieces to capture. Reach the far edge to crown a King.',
      statusWidget: StatusBadge(
        label: statusText,
        dotColor: provider.winner != 0
            ? c.success
            : (provider.isPlayer1Turn ? c.accent : c.bone),
      ),
      progressValue: captured / 24,
      progressLabel: 'Captured',
      progressTrailing: 'VRM $p1 · BNE $p2',
      isWinner: provider.winner != 0 && (!provider.isNetworkGame || iWon),
      winSubtitle: provider.winner == 1
          ? 'Vermilion cleared the board.'
          : 'Bone cleared the board.',
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == 0,
      onReset:
          provider.isNetworkGame &&
              provider.myRole != 'host' &&
              provider.winner != 0
          ? null
          : () {
              if (_isOnline) {
                final onlineRole =
                    _roomManager?.role == OnlineRole.host ? 'host' : 'client';
                _provider.setupGame(isNetwork: true, role: onlineRole);
                _roomManager?.sendGameState({'type': 'checkers_online_reset'});
              } else if (provider.isNetworkGame) {
                _provider.setupGame(isNetwork: true, role: provider.myRole);
                netManager.sendMessage('checkers_reset', {});
              } else {
                _provider.setupGame(isNetwork: false, role: 'host');
              }
            },
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(color: c.borderStrong, width: 1.2),
          ),
          child: Column(
            children: List.generate(8, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(8, (col) {
                    final index = row * 8 + col;
                    final isDark = (row + col) % 2 != 0;
                    final piece = provider.board[index];
                    final isSel = provider.selectedPiece == index;
                    final isValid = provider.validMoves.contains(index);

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (provider.isMyTurn && provider.winner == 0 && isDark) {
                            if (isValid) {
                              final fromIdx = provider.selectedPiece;
                              if (provider.makeMove(index)) {
                                AudioService.instance.gameMove();
                                if (_isOnline) {
                                  _roomManager?.sendGameState({
                                    'board': provider.board,
                                    'isPlayer1Turn': provider.isPlayer1Turn,
                                  });
                                } else if (provider.isNetworkGame) {
                                  netManager.sendMessage('checkers_move', {
                                    'from': fromIdx,
                                    'to': index,
                                  });
                                }
                              }
                            } else {
                              provider.selectPiece(index);
                            }
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isValid
                                ? c.successSoft
                                : (isDark ? c.surfaceRaised : c.background),
                            border: Border.all(
                              color: isSel
                                  ? c.accent
                                  : (isValid ? c.success : Colors.transparent),
                              width: (isSel || isValid) ? 1.5 : 0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: isValid && piece == 0
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: c.success,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : _piece(c, piece),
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

  Widget _piece(GalleryColors c, int piece) {
    if (piece == 0) return const SizedBox.shrink();
    final isP1 = piece == 1 || piece == 2;
    final isKing = piece == 2 || piece == 4;
    final col = isP1 ? c.accent : c.playerA;

    return FractionallySizedBox(
      widthFactor: 0.72,
      heightFactor: 0.72,
      child: Container(
        decoration: BoxDecoration(
          color: col,
          shape: BoxShape.circle,
          border: Border.all(
            color: isP1 ? const Color(0xFFEDEAE3) : c.boneInk,
            width: 1.5,
          ),
        ),
        child: isKing
            ? Icon(
                Icons.star_rounded,
                size: 13,
                color: isP1 ? const Color(0xFFEDEAE3) : c.boneInk,
              )
            : null,
      ),
    );
  }
}
