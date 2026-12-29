import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/providers/connect_four_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class ConnectFourScreen extends StatefulWidget {
  const ConnectFourScreen({super.key});

  @override
  State<ConnectFourScreen> createState() => _ConnectFourScreenState();
}

class _ConnectFourScreenState extends State<ConnectFourScreen> {
  late NetworkManager _netManager;
  late ConnectFourProvider _provider;
  SupabaseRoomManager? _roomManager;
  bool _isOnline = false;
  bool _wasMyTurn = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<ConnectFourProvider>(context, listen: false);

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
        _provider.setupGame(isNetwork: true, role: role);
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'c4_drop') {
            _provider.handleNetworkDrop(packet['data']['column'] as int);
          } else if (packet['type'] == 'c4_reset') {
            _provider.setupGame(isNetwork: true, role: role);
          }
        };
      } else {
        _provider.setupGame(isNetwork: false, role: role);
      }
      _wasMyTurn = _provider.isMyTurn;
      _provider.addListener(_onProviderChanged);
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> packet) {
    if (packet['type'] == 'game_state_update') {
      final data = packet['data'] as Map<String, dynamic>;
      if (data['type'] == 'c4_online_reset') {
        final onlineRole =
            _roomManager?.role == OnlineRole.host ? 'host' : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
      } else if (data.containsKey('board')) {
        _provider.applyOnlineState(
          board: (data['board'] as List).cast<int>(),
          isPlayer1Turn: data['isPlayer1Turn'] as bool,
        );
      }
    }
  }

  @override
  void dispose() {
    try {
      _provider.removeListener(_onProviderChanged);
    } catch (_) {}
    _roomManager?.removeMessageListener(_handleOnlineMessage);
    _netManager.onMessageReceived = null;
    super.dispose();
  }

  void _onProviderChanged() {
    if (!mounted) return;
    if (_provider.isNetworkGame &&
        _provider.isMyTurn &&
        !_wasMyTurn &&
        _provider.winner == 0) {
      HapticFeedback.lightImpact();
    }
    _wasMyTurn = _provider.isMyTurn;
  }

  void _dropDisc(int col, ConnectFourProvider provider, NetworkManager netManager) {
    if (provider.isMyTurn && provider.winner == 0) {
      if (provider.dropDisc(col)) {
        AudioService.instance.gameMove();
        if (_isOnline) {
          _roomManager?.sendGameState({
            'board': provider.board,
            'isPlayer1Turn': provider.isPlayer1Turn,
          });
        } else if (provider.isNetworkGame) {
          netManager.sendMessage('c4_drop', {'column': col});
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<ConnectFourProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final discs = provider.board.where((e) => e != 0).length;

    String statusText;
    Color dotColor;
    if (provider.winner != 0) {
      if (provider.winner == 3) {
        statusText = 'Match Draw';
        dotColor = c.mutedText;
      } else {
        final iWon =
            (provider.myRole == 'host' && provider.winner == 1) ||
            (provider.myRole == 'client' && provider.winner == 2);
        statusText = provider.isNetworkGame
            ? (iWon ? 'You Win' : 'Opponent Wins')
            : (provider.winner == 1 ? 'Bone Wins' : 'Vermilion Wins');
        dotColor = c.success;
      }
    } else {
      dotColor = provider.isPlayer1Turn ? c.playerA : c.accent;
      statusText = provider.isNetworkGame
          ? (provider.isMyTurn ? 'Your Turn' : 'Opponent Turn')
          : (provider.isPlayer1Turn ? 'Turn · Bone' : 'Turn · Vermilion');
    }

    final iWon =
        (provider.myRole == 'host' && provider.winner == 1) ||
        (provider.myRole == 'client' && provider.winner == 2);

    return GameShell(
      title: 'Connect Four',
      rules:
          'Drop discs down any column. First to align four horizontally, vertically, or diagonally wins.',
      statusWidget: StatusBadge(label: statusText, dotColor: dotColor),
      progressValue: discs / 42,
      progressLabel: 'Discs placed',
      progressTrailing: '$discs / 42',
      isWinner: provider.winner != 0 &&
          provider.winner != 3 &&
          (!provider.isNetworkGame || iWon),
      winSubtitle: provider.winner == 1
          ? 'Bone connected four.'
          : 'Vermilion connected four.',
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == 0 && discs > 0,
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
                _roomManager?.sendGameState({'type': 'c4_online_reset'});
              } else if (provider.isNetworkGame) {
                _provider.setupGame(isNetwork: true, role: provider.myRole);
                netManager.sendMessage('c4_reset', {});
              } else {
                _provider.setupGame(isNetwork: false, role: 'host');
              }
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(7, (col) {
              final canDrop = provider.isMyTurn && provider.winner == 0;
              return Expanded(
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.arrow_drop_down_rounded, size: 28),
                  color: canDrop
                      ? (provider.isPlayer1Turn ? c.bone : c.accent)
                      : c.border,
                  onPressed: () => _dropDisc(col, provider, netManager),
                ),
              );
            }),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(
                color: provider.isPlayer1Turn
                    ? c.borderStrong
                    : c.accent.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
            child: Column(
              children: List.generate(6, (row) {
                return Row(
                  children: List.generate(7, (col) {
                    final index = row * 7 + col;
                    final cell = provider.board[index];
                    final isWin = provider.winningCells.contains(index);
                    final Color disc = cell == 1
                        ? c.playerA
                        : (cell == 2 ? c.accent : Colors.transparent);

                    return Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: GestureDetector(
                          onTap: () => _dropDisc(col, provider, netManager),
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: c.background,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isWin ? c.success : c.border,
                                width: isWin ? 2 : 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(3),
                            child: AnimatedContainer(
                              duration: AppTheme.motionFast,
                              decoration: BoxDecoration(
                                color: isWin ? c.success : disc,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
