import 'package:flutter/material.dart';
import 'package:lazy_games/providers/checkers_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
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
        final onlineRole = _roomManager?.role == OnlineRole.host
            ? 'host'
            : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
      } else {
        _provider.setupGame(isNetwork: isNetwork, role: role);
      }

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'checkers_move') {
            final from = packet['data']['from'] as int;
            final to = packet['data']['to'] as int;
            _provider.handleNetworkMove(from, to);
          } else if (packet['type'] == 'checkers_reset') {
            _provider.setupGame(isNetwork: true, role: role);
          }
        };
      }
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> data) {
    if (data['type'] == 'checkers_online_move') {
      final from = data['from'] as int;
      final to = data['to'] as int;
      _provider.handleNetworkMove(from, to);
    } else if (data['type'] == 'checkers_online_reset') {
      final onlineRole = _roomManager?.role == OnlineRole.host
          ? 'host'
          : 'client';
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
    final provider = Provider.of<CheckersProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final p1Count = provider.board.where((p) => p == 1 || p == 2).length;
    final p2Count = provider.board.where((p) => p == 3 || p == 4).length;
    final captured = (24 - (p1Count + p2Count)).clamp(0, 24);

    String statusText;
    Color dotColor;
    if (provider.winner != 0) {
      if (provider.isNetworkGame) {
        final iWon =
            (provider.myRole == 'host' && provider.winner == 1) ||
            (provider.myRole == 'client' && provider.winner == 2);
        statusText = iWon ? 'You win' : 'Opponent wins';
        dotColor = iWon ? AppTheme.success : AppTheme.danger;
      } else {
        statusText =
            provider.winner == 1 ? 'Amber wins' : 'Ice wins';
        dotColor = AppTheme.success;
      }
    } else {
      dotColor = provider.isPlayer1Turn ? AppTheme.playerB : AppTheme.playerA;
      if (provider.isNetworkGame) {
        statusText = provider.isMyTurn ? 'Your turn' : 'Opponent turn';
      } else {
        statusText = provider.isPlayer1Turn
            ? 'Turn: Player 1 (Amber)'
            : 'Turn: Player 2 (Ice)';
      }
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

    final iWon =
        (provider.myRole == 'host' && provider.winner == 1) ||
        (provider.myRole == 'client' && provider.winner == 2);
    final isWinner = provider.winner != 0 && (!provider.isNetworkGame || iWon);
    final winSubtitle = provider.isNetworkGame
        ? 'All opponent pieces cleared'
        : (provider.winner == 1 ? 'Amber captured the board' : 'Ice captured the board');

    return GameShell(
      title: 'Checkers',
      rules:
          'Move diagonally forward on dark squares. Jump over opponent pieces to capture them. Reach the opposite edge to crown a King.',
      statusWidget: statusWidget,
      progressValue: captured / 24,
      progressLabel: 'Pieces captured',
      progressTrailing: 'Amber $p1Count · Ice $p2Count',
      isWinner: isWinner,
      winSubtitle: winSubtitle,
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == 0,
      onReset:
          provider.isNetworkGame &&
              provider.myRole != 'host' &&
              provider.winner != 0
          ? null
          : () {
              if (_isOnline) {
                final onlineRole = _roomManager?.role == OnlineRole.host
                    ? 'host'
                    : 'client';
                _provider.setupGame(isNetwork: true, role: onlineRole);
                _roomManager?.sendGameState({'type': 'checkers_online_reset'});
              } else if (provider.isNetworkGame) {
                _provider.setupGame(isNetwork: true, role: provider.myRole);
                netManager.sendMessage('checkers_reset', {});
              } else {
                _provider.setupGame(isNetwork: false, role: 'host');
              }
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.isNetworkGame) ...[
            Text(
              'Your pieces: ${provider.myRole == 'host' ? 'Amber' : 'Ice'}',
              style: AppTheme.mono(fontSize: 11.5, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
          ],
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.graphitePanel,
                borderRadius: AppTheme.radiusCard,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                  ),
                  itemCount: 64,
                  itemBuilder: (context, index) {
                    final row = index ~/ 8;
                    final col = index % 8;
                    final isDarkSquare = (row + col) % 2 != 0;
                    final piece = provider.board[index];
                    final isSelected = provider.selectedPiece == index;
                    final isValidMove = provider.validMoves.contains(index);

                    Color squareColor = isDarkSquare
                        ? AppTheme.obsidianCanvas
                        : AppTheme.elevatedSlate;
                    if (isValidMove) {
                      squareColor = AppTheme.successSoft;
                    }

                    return GestureDetector(
                      onTap: () {
                        if (provider.isMyTurn &&
                            provider.winner == 0 &&
                            isDarkSquare) {
                          if (isValidMove) {
                            final fromIdx = provider.selectedPiece;
                            final success = provider.makeMove(index);
                            if (success) {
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
                          color: squareColor,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accent
                                : isValidMove
                                    ? AppTheme.success.withValues(alpha: 0.6)
                                    : Colors.transparent,
                            width: (isSelected || isValidMove) ? 1.5 : 0,
                          ),
                        ),
                        child: Center(
                          child: isValidMove && piece == 0
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.success,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : _buildPiece(piece),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPiece(int piece) {
    if (piece == 0) return const SizedBox.shrink();

    final isP1 = piece == 1 || piece == 2;
    final isKing = piece == 2 || piece == 4;
    final pieceColor = isP1 ? AppTheme.playerB : AppTheme.playerA;

    return FractionallySizedBox(
      widthFactor: 0.72,
      heightFactor: 0.72,
      child: Container(
        decoration: BoxDecoration(
          color: pieceColor.withValues(alpha: 0.22),
          shape: BoxShape.circle,
          border: Border.all(color: pieceColor, width: 2),
        ),
        child: isKing
            ? Icon(Icons.star_rounded, color: pieceColor, size: 14)
            : Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: pieceColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
      ),
    );
  }
}
