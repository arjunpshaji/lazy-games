import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/providers/game_2048_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  late NetworkManager _netManager;
  late Game2048Provider _provider;
  bool _netInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<Game2048Provider>(context, listen: false);
      _netInitialized = true;

      _provider.setupGame();

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == '2048_score') {
            final oppScore = packet['data']['score'] as int;
            _provider.updateOpponentScore(oppScore);
          } else if (packet['type'] == '2048_reset') {
            _provider.setupGame();
          }
        };
      }
    });
  }

  @override
  void dispose() {
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  void _onSwipe(String direction) {
    _provider.handleSwipe(direction);
    AudioService.instance.gameMove();
    final netManager = Provider.of<NetworkManager>(context, listen: false);
    if (netManager.isConnected) {
      netManager.sendMessage('2048_score', {'score': _provider.score});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<Game2048Provider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    final maxTile = provider.board.isEmpty
        ? 0
        : provider.board.reduce((a, b) => a > b ? a : b);
    final logProgress =
        maxTile <= 2 ? 0.0 : ((math.log(maxTile) / math.ln2) / 11.0).clamp(0.0, 1.0);

    return Focus(
      autofocus: true,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _onSwipe('left');
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            _onSwipe('right');
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowUp) _onSwipe('up');
          if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
            _onSwipe('down');
          }
        }
        return KeyEventResult.handled;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity == null) return;
          if (details.primaryVelocity! < -300) _onSwipe('up');
          if (details.primaryVelocity! > 300) _onSwipe('down');
        },
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity == null) return;
          if (details.primaryVelocity! < -300) _onSwipe('left');
          if (details.primaryVelocity! > 300) _onSwipe('right');
        },
        child: GameShell(
          title: '2048',
          rules:
              'Swipe or use arrow keys to slide tiles. Matching tiles merge and double. Reach the 2048 tile to clear the run.',
          statusWidget: _buildScoreHeader(provider, netManager.isConnected),
          progressValue: logProgress,
          progressLabel: 'Progress to 2048',
          progressTrailing: 'Max $maxTile / 2048',
          isWinner: provider.isWon,
          winSubtitle: 'You reached tile 2048',
          onReset: () {
            provider.setupGame();
            if (netManager.isConnected) {
              netManager.sendMessage('2048_reset', {});
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (provider.isGameOver)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 14,
                  ),
                  decoration: AppTheme.panelDecoration(
                    color: AppTheme.dangerSoft,
                    borderColor: AppTheme.danger.withValues(alpha: 0.5),
                    borderRadius: AppTheme.radiusChip,
                  ),
                  child: Text(
                    'No moves left · Tap reset to start again',
                    textAlign: TextAlign.center,
                    style: AppTheme.mono(fontSize: 12, color: AppTheme.textPrimary),
                  ),
                ),

              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppTheme.panelDecoration(
                    color: AppTheme.graphitePanel,
                    borderRadius: AppTheme.radiusCard,
                  ),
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
                      final val = provider.board[index];
                      return AnimatedContainer(
                        duration: AppTheme.motionFast,
                        curve: AppTheme.calmCurve,
                        decoration: _getTileDecoration(val),
                        alignment: Alignment.center,
                        child: Text(
                          val == 0 ? '' : '$val',
                          style: AppTheme.mono(
                            fontSize: val >= 1024
                                ? 18
                                : val >= 128
                                    ? 20
                                    : 22,
                            fontWeight: FontWeight.w600,
                            color: _getTileTextColor(val),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Swipe board or press arrow keys',
                style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreHeader(Game2048Provider provider, bool isNetwork) {
    return Row(
      children: [
        Expanded(
          child: _buildScoreBox('Score', provider.score, AppTheme.accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: isNetwork
              ? _buildScoreBox(
                  'Opponent',
                  provider.opponentScore,
                  AppTheme.info,
                )
              : _buildScoreBox('Target', 2048, AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildScoreBox(String label, int val, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusControl,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
          ),
          Text(
            '$val',
            style: AppTheme.mono(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: accentColor == AppTheme.accent
                  ? AppTheme.textPrimary
                  : accentColor,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _getTileDecoration(int val) {
    if (val == 0) {
      return BoxDecoration(
        color: AppTheme.obsidianCanvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderHairline, width: 0.8),
      );
    }

    Color bg;
    Color border;
    switch (val) {
      case 2:
        bg = AppTheme.anodizedCard;
        border = AppTheme.borderHairline;
        break;
      case 4:
        bg = AppTheme.elevatedSlate;
        border = AppTheme.borderStrong;
        break;
      case 8:
        bg = const Color(0xFF2B241E);
        border = const Color(0xFF6B4C32);
        break;
      case 16:
        bg = const Color(0xFF3A2B1F);
        border = const Color(0xFF8C5A34);
        break;
      case 32:
        bg = const Color(0xFF4A311D);
        border = AppTheme.accent.withValues(alpha: 0.7);
        break;
      case 64:
        bg = const Color(0xFF663F20);
        border = AppTheme.accent;
        break;
      case 128:
        bg = const Color(0xFF253139);
        border = AppTheme.info.withValues(alpha: 0.7);
        break;
      case 256:
        bg = const Color(0xFF2C3D48);
        border = AppTheme.info;
        break;
      case 512:
        bg = const Color(0xFF1F332B);
        border = AppTheme.success.withValues(alpha: 0.7);
        break;
      case 1024:
        bg = const Color(0xFF244235);
        border = AppTheme.success;
        break;
      case 2048:
      default:
        bg = AppTheme.accent;
        border = AppTheme.textPrimary;
        break;
    }

    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: border, width: 1.2),
    );
  }

  Color _getTileTextColor(int val) {
    if (val >= 2048) return AppTheme.obsidianCanvas;
    if (val <= 2) return AppTheme.textSecondary;
    return AppTheme.textPrimary;
  }
}
