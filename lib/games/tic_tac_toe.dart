import 'package:flutter/material.dart';
import 'package:lazy_games/providers/tic_tac_toe_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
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
        final onlineRole =
            _roomManager!.role == OnlineRole.host ? 'host' : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
        _roomManager!.addMessageListener(_handleOnlineMessage);
      } else if (isNetwork) {
        _provider.setupGame(isNetwork: isNetwork, role: role);
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ttt_move') {
            _provider.handleNetworkMove(packet['data']['index'] as int);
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
        _provider.applyOnlineState(
          board: (data['board'] as List).cast<String>(),
          isXTurn: data['isXTurn'] as bool,
        );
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
    final c = galleryColors(context);
    final provider = Provider.of<TicTacToeProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final moves = provider.board.where((e) => e.isNotEmpty).length;

    String label;
    Color dot = c.accent;
    if (provider.winner != null) {
      label = provider.winner == 'Draw'
          ? 'Match Draw'
          : 'Player ${provider.winner} Wins';
      dot = provider.winner == 'Draw' ? c.mutedText : c.success;
    } else {
      final sym = provider.isXTurn ? 'X' : 'O';
      dot = provider.isXTurn ? c.playerA : c.accent;
      label = provider.isNetworkGame
          ? (provider.isMyTurn ? 'Your Turn ($sym)' : 'Opponent ($sym)')
          : 'Turn · Player $sym';
    }

    final isWinner =
        provider.winner != null &&
        provider.winner != 'Draw' &&
        (!provider.isNetworkGame || provider.winner == provider.mySymbol);

    return GameShell(
      title: 'Tic Tac Toe',
      rules:
          'Take turns placing X (Bone) or O (Vermilion). Align three horizontally, vertically, or diagonally to win.',
      statusWidget: StatusBadge(label: label, dotColor: dot),
      progressValue: moves / 9,
      progressLabel: 'Occupancy',
      progressTrailing: '$moves / 9',
      isWinner: isWinner,
      winSubtitle: provider.isNetworkGame
          ? 'You aligned three.'
          : 'Player ${provider.winner} aligned three.',
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == null && moves > 0,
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
              'Your mark: ${provider.mySymbol}',
              style: bodyStyle(context, fontSize: 12.5, color: c.mutedText),
            ),
            const SizedBox(height: 12),
          ],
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
                children: List.generate(3, (row) {
                  return Expanded(
                    child: Row(
                      children: List.generate(3, (col) {
                        final index = row * 3 + col;
                        final val = provider.board[index];
                        final isWin = provider.winningLine.contains(index);

                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (provider.isMyTurn &&
                                  val == '' &&
                                  provider.winner == null) {
                                if (provider.makeMove(index)) {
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
                              decoration: BoxDecoration(
                                color: isWin ? c.bone : c.background,
                                border: Border(
                                  left: col == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.borderStrong, width: 1),
                                  top: row == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.borderStrong, width: 1),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: val == ''
                                  ? const SizedBox.shrink()
                                  : CustomPaint(
                                      size: const Size(52, 52),
                                      painter: _CrispXOPainter(
                                        symbol: val,
                                        color: isWin
                                            ? c.boneInk
                                            : (val == 'X' ? c.playerA : c.accent),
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
}

class _CrispXOPainter extends CustomPainter {
  final String symbol;
  final Color color;
  const _CrispXOPainter({required this.symbol, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (symbol == 'X') {
      canvas.drawLine(
        Offset(size.width * 0.18, size.height * 0.18),
        Offset(size.width * 0.82, size.height * 0.82),
        p,
      );
      canvas.drawLine(
        Offset(size.width * 0.82, size.height * 0.18),
        Offset(size.width * 0.18, size.height * 0.82),
        p,
      );
    } else {
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width * 0.34,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CrispXOPainter old) =>
      old.symbol != symbol || old.color != color;
}
