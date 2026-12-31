import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/quest_progress_bar.dart';
import 'package:lazy_games/widgets/quest_ui/result_popups.dart';
import 'package:provider/provider.dart';

/// Phase 2 GameShell — mirrors Reference 7:
/// Carved wooden header, skin-aware recessed walnut board well, bottom objective
/// + chunky golden progress bar, badged Hint/Undo/Skip power-up buttons, and
/// automatic `LevelCompletePopup` reward calculation & persistence!
class GameShell extends StatefulWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final String rules;
  final Widget? statusWidget;
  final VoidCallback? onReset;
  final VoidCallback? onHint;
  final VoidCallback? onUndo;
  final bool isWinner;
  final String? winTitle;
  final String? winSubtitle;
  final bool isInProgress;
  final double? progressValue;
  final String? progressLabel;
  final String? progressTrailing;
  final bool isOnlineGame;
  final int? score;
  final int? starsEarned;

  const GameShell({
    super.key,
    required this.title,
    required this.child,
    required this.rules,
    this.actions,
    this.statusWidget,
    this.onReset,
    this.onHint,
    this.onUndo,
    this.isWinner = false,
    this.winTitle,
    this.winSubtitle,
    this.isInProgress = true,
    this.progressValue,
    this.progressLabel,
    this.progressTrailing,
    this.isOnlineGame = false,
    this.score,
    this.starsEarned,
  });

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  bool _didFireWinSound = false;
  bool _isWaitingForApproval = false;
  bool _showWinOverlay = false;
  RewardReceipt? _lastReceipt;
  BuildContext? _activeDialogContext;
  late SupabaseRoomManager _roomManager;
  late NetworkManager _netManager;

  String get _gameId =>
      widget.title.toLowerCase().replaceAll(' ', '_').replaceAll('mini_zudoku', 'mini_sudoku');

  int? _currentLevel(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return (args?['level'] as num?)?.toInt();
  }

  @override
  void initState() {
    super.initState();
    _netManager = Provider.of<NetworkManager>(context, listen: false);
    _netManager.addMessageListener(_handleNetworkMessage);

    _roomManager = Provider.of<SupabaseRoomManager>(context, listen: false);
    if (widget.isOnlineGame) {
      _roomManager.addMessageListener(_handleOnlineMessage);
    }
  }

  @override
  void dispose() {
    _netManager.removeMessageListener(_handleNetworkMessage);
    if (widget.isOnlineGame) {
      _roomManager.removeMessageListener(_handleOnlineMessage);
      if (_roomManager.isConnected) {
        _roomManager.leaveRoom();
      }
    }
    _dismissActiveDialog();
    super.dispose();
  }

  void _handleNetworkMessage(Map<String, dynamic> packet) {
    if (!mounted) return;
    final type = packet['type'];
    if (type == 'reload_request') {
      if (_isWaitingForApproval) {
        _dismissActiveDialog();
        _isWaitingForApproval = false;
        _netManager.sendMessage('reload_approve', {});
        widget.onReset?.call();
      } else {
        _showApproveDeclineDialog(
          onDecline: () {
            _dismissActiveDialog();
            _netManager.sendMessage('reload_decline', {});
          },
          onApprove: () {
            _dismissActiveDialog();
            _netManager.sendMessage('reload_approve', {});
            if (_netManager.role == NetworkRole.host) widget.onReset?.call();
          },
        );
      }
    } else if (type == 'reload_approve') {
      if (_isWaitingForApproval) {
        _dismissActiveDialog();
        _isWaitingForApproval = false;
        widget.onReset?.call();
      }
    } else if (type == 'reload_decline') {
      if (_isWaitingForApproval) {
        _dismissActiveDialog();
        _isWaitingForApproval = false;
        _showDeclinedDialog();
      }
    } else if (type == 'reload_cancel') {
      _dismissActiveDialog();
    }
  }

  void _handleOnlineMessage(Map<String, dynamic> packet) {
    if (!mounted) return;
    if (packet['type'] == 'room_abandoned') {
      _showConnectionClosedDialog();
      return;
    }
    if (packet['type'] == 'game_state_update') {
      final data = packet['data'] as Map<String, dynamic>;
      final type = data['type'];
      final sender = data['sender'] as String?;
      final myRoleStr = _roomManager.role == OnlineRole.host ? 'host' : 'guest';
      if (sender == myRoleStr) return;

      if (type == 'reload_request') {
        if (_isWaitingForApproval) {
          _dismissActiveDialog();
          _isWaitingForApproval = false;
          _roomManager.sendGameState({'type': 'reload_approve', 'sender': myRoleStr});
          if (_roomManager.role == OnlineRole.host) widget.onReset?.call();
        } else {
          _showApproveDeclineDialog(
            onDecline: () {
              _dismissActiveDialog();
              _roomManager.sendGameState({'type': 'reload_decline', 'sender': myRoleStr});
            },
            onApprove: () {
              _dismissActiveDialog();
              _roomManager.sendGameState({'type': 'reload_approve', 'sender': myRoleStr});
              if (_roomManager.role == OnlineRole.host) widget.onReset?.call();
            },
          );
        }
      } else if (type == 'reload_approve') {
        if (_isWaitingForApproval) {
          _dismissActiveDialog();
          _isWaitingForApproval = false;
          if (_roomManager.role == OnlineRole.host) widget.onReset?.call();
        }
      } else if (type == 'reload_decline') {
        if (_isWaitingForApproval) {
          _dismissActiveDialog();
          _isWaitingForApproval = false;
          _showDeclinedDialog();
        }
      } else if (type == 'reload_cancel') {
        _dismissActiveDialog();
      }
    }
  }

  void _handleResetClick() {
    if (widget.isOnlineGame) {
      if (!_roomManager.isConnected) {
        widget.onReset?.call();
        return;
      }
      _isWaitingForApproval = true;
      final myRoleStr = _roomManager.role == OnlineRole.host ? 'host' : 'guest';
      _showWaitingDialog(
        onCancel: () {
          _dismissActiveDialog();
          _roomManager.sendGameState({'type': 'reload_cancel', 'sender': myRoleStr});
          _isWaitingForApproval = false;
        },
      );
      _roomManager.sendGameState({'type': 'reload_request', 'sender': myRoleStr});
      return;
    }
    final netManager = Provider.of<NetworkManager>(context, listen: false);
    if (!netManager.isConnected || !widget.isInProgress) {
      widget.onReset?.call();
      return;
    }
    _isWaitingForApproval = true;
    _showWaitingDialog(
      onCancel: () {
        _dismissActiveDialog();
        netManager.sendMessage('reload_cancel', {});
        _isWaitingForApproval = false;
      },
    );
    netManager.sendMessage('reload_request', {});
  }

  void _showWaitingDialog({required VoidCallback onCancel}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xCC071214),
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: ParchmentCard(
                    padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AppProgressBar(value: null, label: 'Waiting for opponent'),
                        const SizedBox(height: 18),
                        QuestButton(
                          label: 'Cancel',
                          style: QuestButtonStyle.red,
                          onPressed: onCancel,
                        ),
                      ],
                    ),
                  ),
                ),
                const RibbonBanner(text: 'RESTART SENT', fontSize: 22),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showApproveDeclineDialog({
    required VoidCallback onDecline,
    required VoidCallback onApprove,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xCC071214),
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return ConfirmParchmentDialog(
          title: 'RESTART MATCH?',
          message: 'Your opponent wants to start a fresh board.',
          noLabel: 'Decline',
          yesLabel: 'Approve',
          onNo: onDecline,
          onYes: onApprove,
        );
      },
    );
  }

  void _showConnectionClosedDialog() {
    _dismissActiveDialog();
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xCC071214),
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return ConfirmParchmentDialog(
          title: 'DISCONNECTED',
          message: 'Your opponent left the room or disconnected.',
          noLabel: 'Close',
          yesLabel: 'Exit',
          onNo: () => _dismissActiveDialog(),
          onYes: () {
            _dismissActiveDialog();
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  void _showDeclinedDialog() {
    showDialog(
      context: context,
      barrierColor: const Color(0xCC071214),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: ParchmentCard(
                  padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Your opponent chose to keep playing this board.',
                        textAlign: TextAlign.center,
                        style: bodyStyle(
                          context,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: QuestColors.parchmentInk,
                        ),
                      ),
                      const SizedBox(height: 18),
                      QuestButton(
                        label: 'Continue',
                        style: QuestButtonStyle.green,
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                ),
              ),
              const RibbonBanner(text: 'DECLINED', fontSize: 22),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmLeave({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          barrierColor: const Color(0xCC071214),
          builder: (dialogContext) => ConfirmParchmentDialog(
            title: title,
            message: message,
            noLabel: 'Stay',
            yesLabel: 'Leave',
            onNo: () => Navigator.of(dialogContext).pop(false),
            onYes: () => Navigator.of(dialogContext).pop(true),
          ),
        ) ??
        false;
  }

  void _dismissActiveDialog() {
    if (_activeDialogContext != null && _activeDialogContext!.mounted) {
      Navigator.of(_activeDialogContext!).pop();
    }
    _activeDialogContext = null;
  }

  void _awardWinIfNeeded() {
    final isMulti = widget.isOnlineGame || _netManager.isConnected;
    final lvl = _currentLevel(context) ?? 1;
    try {
      final progress = context.read<PlayerProgressProvider>();
      final receipt = progress.recordWin(
        gameId: _gameId,
        level: lvl,
        stars: widget.starsEarned ?? 3,
        score: widget.score ?? 0,
        isMultiplayer: isMulti,
      );
      _lastReceipt = receipt;
    } catch (_) {
      _lastReceipt = const RewardReceipt(
        xpEarned: 50,
        coinsEarned: 25,
        starsEarned: 3,
        newStarsBonusCoins: 0,
        score: 500,
        leveledUp: false,
        newLevel: 1,
        nextLevelUnlocked: false,
      );
    }
  }

  @override
  void didUpdateWidget(covariant GameShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isWinner && !oldWidget.isWinner && !_didFireWinSound) {
      _didFireWinSound = true;
      AudioService.instance.win();
      _awardWinIfNeeded();
      Future.delayed(const Duration(milliseconds: 520), () {
        if (mounted && widget.isWinner) setState(() => _showWinOverlay = true);
      });
    }
    if (!widget.isWinner && oldWidget.isWinner) {
      _didFireWinSound = false;
      _showWinOverlay = false;
      _lastReceipt = null;
    }
  }

  void _handleUseHint(PlayerProgressProvider? progress) {
    if (widget.onHint != null) {
      if (progress != null && !progress.consumeHint()) {
        AppSnackBar.showError(context, 'No hints left — grab some in the Shop!');
        return;
      }
      widget.onHint!.call();
      return;
    }
    if (progress != null && progress.hints <= 0) {
      AppSnackBar.showError(context, 'No hints left — grab some in the Shop!');
      return;
    }
    progress?.consumeHint();
    AppSnackBar.showSuccess(context, widget.rules.split('.').first);
  }

  void _handleUseSkip(PlayerProgressProvider? progress) {
    if (widget.onReset == null) return;
    if (progress != null && !progress.consumeSkip()) {
      AppSnackBar.showError(context, 'No skips left — visit the Shop or Daily Spin!');
      return;
    }
    AudioService.instance.tileSlide();
    _handleResetClick();
  }

  void _handleNextLevel(BuildContext context, int currentLvl) {
    final nextLvl = (currentLvl + 1).clamp(1, GameLevelConfig.totalLevels);
    final cfg = GameLevelConfig.forLevel(nextLvl);
    final routeName = ModalRoute.of(context)?.settings.name;
    if (routeName != null) {
      Navigator.of(context).pushReplacementNamed(
        routeName,
        arguments: {
          'network': false,
          'isSolo': true,
          'level': cfg.level,
          'difficulty': cfg.difficulty,
          'parMoves': cfg.parMoves,
        },
      );
    } else {
      _handleResetClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final netManager = Provider.of<NetworkManager>(context);
    final roomManager = Provider.of<SupabaseRoomManager>(context);
    PlayerProgressProvider? progress;
    try {
      progress = context.watch<PlayerProgressProvider>();
    } catch (_) {}

    final skin = progress?.activeSkin ?? kBoardSkins.first;
    final lvl = _currentLevel(context);
    final isNetworkAny = widget.isOnlineGame || netManager.isConnected;
    final screenH = MediaQuery.sizeOf(context).height;
    final maxBoardWidth = (screenH < 820) ? 404.0 : 468.0;

    return Scaffold(
      backgroundColor: QuestColors.canvasEspresso,
      body: Stack(
        children: [
          const DiamondPatternBackground(useEspresso: true),
          SafeArea(
            child: Column(
              children: [
                // Carved wooden top bar (Ref 7 top tray aesthetic)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [QuestColors.woodBase, QuestColors.woodDark],
                    ),
                    border: Border(
                      bottom: BorderSide(color: QuestColors.woodOutline, width: 2.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      QuestIconButton(
                        icon: Icons.arrow_back_rounded,
                        style: QuestButtonStyle.parchment,
                        size: 38,
                        tooltip: 'Back',
                        onPressed: () async {
                          if (widget.isOnlineGame) {
                            final leave = await _confirmLeave(
                              title: 'LEAVE MATCH?',
                              message: 'This ends your active online game session.',
                            );
                            if (leave) {
                              await roomManager.leaveRoom();
                              if (context.mounted) Navigator.of(context).pop();
                            }
                            return;
                          }
                          if (netManager.isConnected) {
                            final leave = await _confirmLeave(
                              title: 'LEAVE MATCH?',
                              message: 'This disconnects your local Wi-Fi session.',
                            );
                            if (leave) {
                              await netManager.stop();
                              if (context.mounted) Navigator.of(context).pop();
                            }
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: displayStyle(
                                context,
                                fontSize: 24,
                                color: QuestColors.parchmentLight,
                                height: 1.0,
                              ),
                            ),
                            if (lvl != null)
                              Text(
                                'STAGE ${lvl.toString().padLeft(2, '0')} · ${GameLevelConfig.forLevel(lvl).difficulty.toUpperCase()}',
                                style: monoStyle(
                                  context,
                                  fontSize: 9.5,
                                  color: QuestColors.starLit,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (progress != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: QuestColors.wellInner,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: QuestColors.woodOutline,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                size: 14,
                                color: QuestColors.starLit,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${progress.coins}',
                                style: monoStyle(
                                  context,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: QuestColors.parchmentLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      QuestIconButton(
                        icon: Icons.help_outline_rounded,
                        style: QuestButtonStyle.blue,
                        size: 38,
                        tooltip: 'Rules',
                        onPressed: () => _showRules(context),
                      ),
                      if (widget.onReset != null) ...[
                        const SizedBox(width: 6),
                        QuestIconButton(
                          icon: Icons.refresh_rounded,
                          style: QuestButtonStyle.gold,
                          size: 38,
                          tooltip: 'Reset',
                          onPressed: _handleResetClick,
                        ),
                      ],
                    ],
                  ),
                ),

                if (widget.isOnlineGame)
                  _netBanner(
                    Icons.public_rounded,
                    'Online · ${roomManager.role == OnlineRole.host ? 'Host' : 'Guest'}',
                    QuestColors.btnBlueLight,
                  )
                else if (netManager.isConnected)
                  _netBanner(
                    Icons.wifi_rounded,
                    'Local Wi-Fi · ${netManager.role == NetworkRole.host ? 'Host' : 'Client'}',
                    QuestColors.btnGreenLight,
                  ),

                // Center playable board inside carved skin-aware WoodPanel (Ref 7!)
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxBoardWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.statusWidget != null) ...[
                              Center(child: widget.statusWidget!),
                              const SizedBox(height: 8),
                            ],
                            WoodPanel(
                              outerColor: skin.frameOuter,
                              innerColor: skin.frameInner,
                              wellColor: skin.boardWell,
                              frameWidth: 7,
                              borderRadius: 20,
                              padding: const EdgeInsets.all(10),
                              child: widget.child,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Ref 7 Bottom Objective Bar + Chunky Golden Progress + Badged Power-Ups!
                if (widget.progressValue != null || !isNetworkAny)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: const BoxDecoration(
                      color: Color(0x66120B08),
                      border: Border(
                        top: BorderSide(color: Color(0x55000000), width: 1.5),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxBoardWidth),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: widget.progressValue != null
                                  ? QuestProgressBar(
                                      value: widget.progressValue!,
                                      label: widget.progressLabel ?? 'Progress',
                                      trailingText: widget.progressTrailing ??
                                          '${(widget.progressValue! * 100).round()}%',
                                      fillColor: widget.isWinner
                                          ? QuestColors.btnGreen
                                          : QuestColors.btnGold,
                                      height: 20,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            if (!isNetworkAny && widget.onReset != null) ...[
                              const SizedBox(width: 12),
                              QuestIconButton(
                                icon: Icons.lightbulb_rounded,
                                style: QuestButtonStyle.blue,
                                size: 42,
                                badgeCount: progress?.hints ?? 0,
                                tooltip: 'Hint',
                                onPressed: () => _handleUseHint(progress),
                              ),
                              const SizedBox(width: 6),
                              QuestIconButton(
                                icon: Icons.fast_forward_rounded,
                                style: QuestButtonStyle.green,
                                size: 42,
                                badgeCount: progress?.skips ?? 0,
                                tooltip: 'New board',
                                onPressed: () => _handleUseSkip(progress),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          if (_showWinOverlay && _lastReceipt != null)
            LevelCompletePopup(
              title: widget.winTitle ?? 'WON!',
              subtitle: widget.winSubtitle ?? 'Board cleared with style.',
              receipt: _lastReceipt!,
              level: lvl,
              isOnlineOrNetworkGuest:
                  (widget.isOnlineGame && roomManager.role == OnlineRole.guest) ||
                  (_netManager.isConnected &&
                      _netManager.role == NetworkRole.client),
              onReplay: widget.onReset != null ? _handleResetClick : null,
              onNextLevel: (lvl != null &&
                      lvl < GameLevelConfig.totalLevels &&
                      !isNetworkAny)
                  ? () => _handleNextLevel(context, lvl)
                  : null,
              onLevels: lvl != null ? () => Navigator.of(context).pop() : null,
              onHome: () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );
  }

  Widget _netBanner(IconData icon, String label, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
      color: QuestColors.wellInner,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: monoStyle(context, fontSize: 10.5, color: color),
          ),
        ],
      ),
    );
  }

  void _showRules(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: const Color(0xCC071214),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: ParchmentCard(
                  padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        child: SingleChildScrollView(
                          child: Text(
                            widget.rules,
                            style: bodyStyle(
                              context,
                              fontSize: 13.5,
                              height: 1.55,
                              fontWeight: FontWeight.w500,
                              color: QuestColors.parchmentInk,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      QuestButton(
                        label: 'Got it!',
                        style: QuestButtonStyle.green,
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                ),
              ),
              RibbonBanner(
                text: 'HOW TO PLAY',
                color: QuestColors.btnBlue,
                shadowColor: QuestColors.btnBlueLip,
                fontSize: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
