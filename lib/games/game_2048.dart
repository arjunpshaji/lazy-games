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
      if (args?['network'] == true) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == '2048_score') {
            _provider.updateOpponentScore(packet['data']['score'] as int);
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
    final c = galleryColors(context);
    final provider = Provider.of<Game2048Provider>(context);
    final netManager = Provider.of<NetworkManager>(context);

    final maxTile = provider.board.isEmpty
        ? 0
        : provider.board.reduce((a, b) => a > b ? a : b);
    final logProgress =
        maxTile <= 2 ? 0.0 : ((math.log(maxTile) / math.ln2) / 11.0).clamp(0.0, 1.0);

    return Focus(
      autofocus: true,
      onKeyEvent: (_, KeyEvent event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) _onSwipe('left');
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) _onSwipe('right');
          if (event.logicalKey == LogicalKeyboardKey.arrowUp) _onSwipe('up');
          if (event.logicalKey == LogicalKeyboardKey.arrowDown) _onSwipe('down');
        }
        return KeyEventResult.handled;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragEnd: (d) {
          if (d.primaryVelocity == null) return;
          if (d.primaryVelocity! < -300) _onSwipe('up');
          if (d.primaryVelocity! > 300) _onSwipe('down');
        },
        onHorizontalDragEnd: (d) {
          if (d.primaryVelocity == null) return;
          if (d.primaryVelocity! < -300) _onSwipe('left');
          if (d.primaryVelocity! > 300) _onSwipe('right');
        },
        child: GameShell(
          title: '2048',
          rules:
              'Swipe or press arrow keys to slide tiles. Matching numbers merge and double. Reach 2048 to clear the run.',
          statusWidget: Row(
            children: [
              Expanded(child: _scoreCell(c, 'Score', provider.score, c.bone)),
              const SizedBox(width: 8),
              Expanded(
                child: netManager.isConnected
                    ? _scoreCell(c, 'Opponent', provider.opponentScore, c.accent)
                    : _scoreCell(c, 'Target', 2048, c.mutedText),
              ),
            ],
          ),
          progressValue: logProgress,
          progressLabel: 'Progress to 2048',
          progressTrailing: 'Max $maxTile / 2048',
          isWinner: provider.isWon,
          winSubtitle: 'Tile 2048 reached.',
          onReset: () {
            provider.setupGame();
            if (netManager.isConnected) netManager.sendMessage('2048_reset', {});
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (provider.isGameOver)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                  decoration: BoxDecoration(
                    color: c.playerB,
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  ),
                  child: Text(
                    'No moves left · Reset to retry',
                    textAlign: TextAlign.center,
                    style: bodyStyle(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              AspectRatio(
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
                            final val = provider.board[row * 4 + col];
                            final (bg, fg) = _tileColors(c, val);
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: AnimatedContainer(
                                  duration: AppTheme.motionFast,
                                  decoration: BoxDecoration(
                                    gradient: val == 0
                                        ? null
                                        : LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color.lerp(bg, const Color(0xFFFFFFFF), 0.22)!,
                                              bg,
                                            ],
                                          ),
                                    color: val == 0 ? QuestColors.wellInner : null,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: val == 0
                                          ? const Color(0x44000000)
                                          : QuestColors.woodOutline,
                                      width: val == 0 ? 1.5 : 2,
                                    ),
                                    boxShadow: val == 0
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Color.lerp(bg, const Color(0xFF000000), 0.42)!,
                                              offset: const Offset(0, 3),
                                              blurRadius: 0,
                                            ),
                                          ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    val == 0 ? '' : '$val',
                                    style: displayStyle(
                                      context,
                                      fontSize: val >= 1024
                                          ? 28
                                          : val >= 128
                                              ? 32
                                              : 38,
                                      color: fg,
                                      height: 1.0,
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
              const SizedBox(height: 10),
              Text(
                'Swipe or use arrow keys',
                style: bodyStyle(context, fontSize: 12, color: c.mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreCell(GalleryColors c, String label, int val, Color numColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bodyStyle(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.mutedText,
            ),
          ),
          Text(
            '$val',
            style: monoStyle(
              context,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: numColor,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _tileColors(GalleryColors c, int val) {
    if (val == 0) return (c.background, Colors.transparent);
    if (val == 2) return (c.surfaceRaised, c.mutedText);
    if (val == 4) return (c.surfaceRaised, c.bone);
    if (val == 8) return (c.bone.withValues(alpha: 0.78), c.boneInk);
    if (val == 16) return (c.bone, c.boneInk);
    if (val == 32) return (c.playerB.withValues(alpha: 0.72), const Color(0xFFFFFFFF));
    if (val == 64) return (c.playerB, const Color(0xFFFFFFFF));
    if (val == 128) return (c.info, const Color(0xFFFFFFFF));
    if (val == 256) return (c.accent, const Color(0xFF0E1612));
    if (val == 512) return (c.warning, const Color(0xFF0E1612));
    return (c.accent, const Color(0xFF0E1612));
  }
}
