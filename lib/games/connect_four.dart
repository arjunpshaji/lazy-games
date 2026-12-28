import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/providers/connect_four_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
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
        final onlineRole = _roomManager!.role == OnlineRole.host
            ? 'host'
            : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
        _roomManager!.addMessageListener(_handleOnlineMessage);
      } else if (isNetwork) {
        _provider.setupGame(isNetwork: isNetwork, role: role);
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'c4_drop') {
            final col = packet['data']['column'] as int;
            _provider.handleNetworkDrop(col);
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
        final onlineRole = _roomManager?.role == OnlineRole.host
            ? 'host'
            : 'client';
        _provider.setupGame(isNetwork: true, role: onlineRole);
      } else if (data.containsKey('board')) {
        final board = (data['board'] as List).cast<int>();
        final isPlayer1Turn = data['isPlayer1Turn'] as bool;
        _provider.applyOnlineState(board: board, isPlayer1Turn: isPlayer1Turn);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ConnectFourProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final discsPlayed = provider.board.where((c) => c != 0).length;

    String statusText;
    Color dotColor;
    if (provider.winner != 0) {
      if (provider.winner == 3) {
        statusText = 'Match draw';
        dotColor = AppTheme.textSecondary;
      } else if (provider.isNetworkGame) {
        final iWon =
            (provider.myRole == 'host' && provider.winner == 1) ||
            (provider.myRole == 'client' && provider.winner == 2);
        statusText = iWon ? 'You win' : 'Opponent wins';
        dotColor = iWon ? AppTheme.success : AppTheme.danger;
      } else {
        statusText =
            provider.winner == 1 ? 'Player 1 wins' : 'Player 2 wins';
        dotColor = AppTheme.success;
      }
    } else {
      dotColor = provider.isPlayer1Turn ? AppTheme.playerA : AppTheme.playerB;
      if (provider.isNetworkGame) {
        statusText = provider.isMyTurn ? 'Your turn' : 'Opponent turn';
      } else {
        statusText = provider.isPlayer1Turn
            ? 'Turn: Player 1 (Ice)'
            : 'Turn: Player 2 (Amber)';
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
    final isWinner =
        provider.winner != 0 &&
        provider.winner != 3 &&
        (!provider.isNetworkGame || iWon);
    final winSubtitle = provider.isNetworkGame
        ? 'You connected four'
        : (provider.winner == 1 ? 'Player 1 connected four' : 'Player 2 connected four');

    return GameShell(
      title: 'Connect Four',
      rules:
          'Select a column to drop a disc. First player to align four discs horizontally, vertically, or diagonally wins.',
      statusWidget: statusWidget,
      progressValue: discsPlayed / 42,
      progressLabel: 'Discs placed',
      progressTrailing: '$discsPlayed / 42',
      isWinner: isWinner,
      winSubtitle: winSubtitle,
      isOnlineGame: _isOnline,
      isInProgress: provider.winner == 0 && discsPlayed > 0,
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
          if (provider.isNetworkGame) ...[
            Text(
              'Your disc: ${provider.myRole == 'host' ? 'Ceramic Ice' : 'Signal Amber'}',
              style: AppTheme.mono(fontSize: 11.5, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
          ],

          // Column drop triggers
          Row(
            children: List.generate(7, (col) {
              final canDrop = provider.isMyTurn && provider.winner == 0;
              return Expanded(
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                  color: canDrop
                      ? (provider.isPlayer1Turn
                          ? AppTheme.playerA
                          : AppTheme.playerB)
                      : AppTheme.borderStrong,
                  onPressed: () => _dropDisc(col, provider, netManager),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),

          // Matte Board Frame
          Container(
            padding: const EdgeInsets.all(10),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderColor: provider.winner != 0
                  ? AppTheme.borderStrong
                  : (provider.isPlayer1Turn
                      ? AppTheme.playerA.withValues(alpha: 0.35)
                      : AppTheme.playerB.withValues(alpha: 0.45)),
              borderRadius: AppTheme.radiusCard,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: 42,
              itemBuilder: (context, index) {
                final cell = provider.board[index];
                final isWinning = provider.winningCells.contains(index);

                Color discColor = Colors.transparent;
                if (cell == 1) discColor = AppTheme.playerA;
                if (cell == 2) discColor = AppTheme.playerB;

                final col = index % 7;
                return GestureDetector(
                  onTap: () => _dropDisc(col, provider, netManager),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.obsidianCanvas,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isWinning
                            ? AppTheme.success
                            : AppTheme.borderHairline,
                        width: isWinning ? 2.0 : 1.0,
                      ),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: AppTheme.calmCurve,
                      decoration: BoxDecoration(
                        color: isWinning ? AppTheme.success : discColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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
    final isMyTurn = _provider.isMyTurn;
    if (_provider.isNetworkGame &&
        isMyTurn &&
        !_wasMyTurn &&
        _provider.winner == 0) {
      HapticFeedback.lightImpact();
    }
    _wasMyTurn = isMyTurn;
  }

  void _dropDisc(
    int col,
    ConnectFourProvider provider,
    NetworkManager netManager,
  ) {
    if (provider.isMyTurn && provider.winner == 0) {
      final success = provider.dropDisc(col);
      if (success) {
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
}
