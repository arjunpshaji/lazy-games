import 'package:flutter/material.dart';
import 'package:lazy_games/providers/tic_tac_toe_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  late NetworkManager _netManager;
  late TicTacToeProvider _provider;
  SupabaseRoomManager? _roomManager;
  bool _isOnline = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<TicTacToeProvider>(context, listen: false);

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;
      _isOnline = args?['online'] ?? false;
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (_isOnline) {
        _roomManager = Provider.of<SupabaseRoomManager>(context, listen: false);
        final onlineRole = _roomManager!.role == OnlineRole.host
            ? 'host'
            : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
        _roomManager!.addMessageListener(_handleOnlineMessage);
      } else if (isNetwork) {
        _provider.setupGame(isNetwork: isNetwork, role: role);
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ttt_move') {
            final idx = packet['data']['index'] as int;
            _provider.handleNetworkMove(idx);
          } else if (packet['type'] == 'ttt_reset') {
            _provider.resetBoard();
          }
        };
      } else {
        _provider.setupGame(isNetwork: false, role: role);
      }
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> packet) {
    if (packet['type'] == 'game_state_update') {
      final data = packet['data'] as Map<String, dynamic>;
      if (data['type'] == 'ttt_online_reset') {
        _provider.resetBoard();
      } else if (data.containsKey('board')) {
        final board = (data['board'] as List).cast<String>();
        final isXTurn = data['isXTurn'] as bool;
        _provider.applyOnlineState(board: board, isXTurn: isXTurn);
      }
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
    final provider = Provider.of<TicTacToeProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final movesPlayed = provider.board.where((c) => c.isNotEmpty).length;

    Widget statusWidget;
    Color dotColor;
    String label;
    if (provider.winner != null) {
      if (provider.winner == 'Draw') {
        label = 'Match draw';
        dotColor = AppTheme.textSecondary;
      } else {
        label = 'Player ${provider.winner} wins';
        dotColor = AppTheme.success;
      }
    } else {
      final currentSymbol = provider.isXTurn ? 'X' : 'O';
      dotColor = provider.isXTurn ? AppTheme.playerA : AppTheme.playerB;
      label = provider.isNetworkGame
          ? (provider.isMyTurn
              ? 'Your turn ($currentSymbol)'
              : 'Opponent turn ($currentSymbol)')
          : 'Turn: Player $currentSymbol';
    }

    statusWidget = Container(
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
            label,
            style: AppTheme.mono(fontSize: 12, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );

    final isWinner =
        provider.winner != null &&
        provider.winner != 'Draw' &&
        (!provider.isNetworkGame || provider.winner == provider.mySymbol);
    final winSubtitle = provider.isNetworkGame
        ? 'You won the match'
        : 'Player ${provider.winner} aligned three';

    return GameShell(
      title: 'Tic Tac Toe',
      rules:
          'Take turns placing X or O. Align three marks horizontally, vertically, or diagonally to win.',
      statusWidget: statusWidget,
      progressValue: movesPlayed / 9,
      progressLabel: 'Board occupancy',
      progressTrailing: '$movesPlayed / 9',
      isWinner: isWinner,
      winSubtitle: winSubtitle,
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == null && movesPlayed > 0,
      onReset:
          (provider.isNetworkGame &&
              provider.mySymbol != 'X' &&
              provider.winner != null)
          ? null
          : () {
              provider.resetBoard();
              if (_isOnline) {
                _roomManager?.sendGameState({'type': 'ttt_online_reset'});
              } else if (provider.isNetworkGame) {
                netManager.sendMessage('ttt_reset', {});
              }
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.isNetworkGame) ...[
            Text(
              'Assigned mark: ${provider.mySymbol}',
              style: AppTheme.mono(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
          ],

          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderRadius: AppTheme.radiusCard,
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: 9,
                itemBuilder: (context, index) {
                  final val = provider.board[index];
                  final isWinningCell = provider.winningLine.contains(index);

                  Color cellBg = AppTheme.obsidianCanvas;
                  Color cellBorder = AppTheme.borderHairline;
                  if (isWinningCell) {
                    cellBg = AppTheme.successSoft;
                    cellBorder = AppTheme.success;
                  } else if (val == 'X') {
                    cellBg = AppTheme.elevatedSlate;
                    cellBorder = AppTheme.borderStrong;
                  } else if (val == 'O') {
                    cellBg = AppTheme.accentSoft;
                    cellBorder = AppTheme.accent.withValues(alpha: 0.55);
                  }

                  return GestureDetector(
                    onTap: () {
                      if (provider.isMyTurn &&
                          provider.board[index] == '' &&
                          provider.winner == null) {
                        final success = provider.makeMove(index);
                        if (success) {
                          if (provider.winner == 'Draw') {
                            AudioService.instance.draw();
                          } else {
                            AudioService.instance.gameMove();
                          }
                          if (_isOnline) {
                            _roomManager?.sendGameState({
                              'board': provider.board,
                              'isXTurn': provider.isXTurn,
                            });
                          } else if (provider.isNetworkGame) {
                            netManager.sendMessage('ttt_move', {
                              'index': index,
                            });
                          }
                        }
                      }
                    },
                    child: AnimatedContainer(
                      duration: AppTheme.motionFast,
                      curve: AppTheme.calmCurve,
                      decoration: BoxDecoration(
                        color: cellBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cellBorder, width: 1.2),
                      ),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: val == ''
                              ? const SizedBox.shrink()
                              : CustomPaint(
                                  key: ValueKey('ttt-$index-$val'),
                                  size: const Size(48, 48),
                                  painter: _XOIconPainter(
                                    symbol: val,
                                    isWinning: isWinningCell,
                                  ),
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
}

class _XOIconPainter extends CustomPainter {
  final String symbol;
  final bool isWinning;

  const _XOIconPainter({required this.symbol, required this.isWinning});

  @override
  void paint(Canvas canvas, Size size) {
    final color = isWinning
        ? AppTheme.success
        : symbol == 'X'
            ? AppTheme.playerA
            : AppTheme.playerB;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    if (symbol == 'X') {
      canvas.drawLine(
        Offset(w * 0.18, h * 0.18),
        Offset(w * 0.82, h * 0.82),
        paint,
      );
      canvas.drawLine(
        Offset(w * 0.82, h * 0.18),
        Offset(w * 0.18, h * 0.82),
        paint,
      );
    } else {
      canvas.drawCircle(Offset(w / 2, h / 2), w * 0.34, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _XOIconPainter oldDelegate) =>
      oldDelegate.symbol != symbol || oldDelegate.isWinning != isWinning;
}
