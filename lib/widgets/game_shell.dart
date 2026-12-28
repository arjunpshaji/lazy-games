import 'package:flutter/material.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:provider/provider.dart';
import 'glass_button.dart';
import 'precision_background.dart';
import 'win_overlay.dart';

class GameShell extends StatefulWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final String rules;
  final Widget? statusWidget;
  final VoidCallback? onReset;
  final bool isWinner;
  final String? winTitle;
  final String? winSubtitle;
  final bool isInProgress;

  /// Optional live completion ratio (`0.0..1.0`) rendered as a sleek
  /// hairline progress bar right below the status telemetry row.
  final double? progressValue;

  /// Optional concise label shown above [progressValue] (e.g. `Cells filled`).
  final String? progressLabel;

  /// Optional right-aligned mono counter for [progressValue] (e.g. `24 / 81`).
  final String? progressTrailing;

  /// Set to true when the game is an online (Supabase) session.
  final bool isOnlineGame;

  const GameShell({
    super.key,
    required this.title,
    required this.child,
    required this.rules,
    this.actions,
    this.statusWidget,
    this.onReset,
    this.isWinner = false,
    this.winTitle,
    this.winSubtitle,
    this.isInProgress = true,
    this.progressValue,
    this.progressLabel,
    this.progressTrailing,
    this.isOnlineGame = false,
  });

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  bool _didFireWinSound = false;
  bool _isWaitingForApproval = false;
  bool _showWinOverlay = false;
  BuildContext? _activeDialogContext;
  late SupabaseRoomManager _roomManager;
  late NetworkManager _netManager;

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
        _showApprovalPromptDialog(_netManager);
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
          _roomManager.sendGameState({
            'type': 'reload_approve',
            'sender': myRoleStr,
          });
          if (_roomManager.role == OnlineRole.host) {
            widget.onReset?.call();
          }
        } else {
          _showOnlineApprovalPromptDialog();
        }
      } else if (type == 'reload_approve') {
        if (_isWaitingForApproval) {
          _dismissActiveDialog();
          _isWaitingForApproval = false;
          if (_roomManager.role == OnlineRole.host) {
            widget.onReset?.call();
          }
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
      _initiateOnlineReloadFlow();
      return;
    }
    final netManager = Provider.of<NetworkManager>(context, listen: false);
    if (!netManager.isConnected || !widget.isInProgress) {
      widget.onReset?.call();
      return;
    }
    _initiateReloadFlow(netManager);
  }

  void _initiateOnlineReloadFlow() {
    _isWaitingForApproval = true;
    _showWaitingDialog(
      onCancel: () {
        _dismissActiveDialog();
        final myRoleStr =
            _roomManager.role == OnlineRole.host ? 'host' : 'guest';
        _roomManager.sendGameState({
          'type': 'reload_cancel',
          'sender': myRoleStr,
        });
        _isWaitingForApproval = false;
      },
    );
    final myRoleStr = _roomManager.role == OnlineRole.host ? 'host' : 'guest';
    _roomManager.sendGameState({'type': 'reload_request', 'sender': myRoleStr});
  }

  void _initiateReloadFlow(NetworkManager netManager) {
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

  Widget _dialogCard({required Widget child}) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderColor: AppTheme.borderStrong,
              borderRadius: AppTheme.radiusSheet,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  void _showWaitingDialog({required VoidCallback onCancel}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppTheme.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Restart request sent',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const AppProgressBar(
                value: null,
                label: 'Waiting for opponent',
                color: AppTheme.accent,
                height: 3,
              ),
              const SizedBox(height: 16),
              Text(
                'Your opponent needs to approve before the board resets.',
                style: AppTheme.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassButton(
                isPrimary: false,
                color: AppTheme.danger,
                label: const Text('Cancel request'),
                onPressed: onCancel,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showApprovalPromptDialog(NetworkManager netManager) {
    _showApproveDeclineDialog(
      onDecline: () {
        _dismissActiveDialog();
        netManager.sendMessage('reload_decline', {});
      },
      onApprove: () {
        _dismissActiveDialog();
        netManager.sendMessage('reload_approve', {});
        if (netManager.role == NetworkRole.host) {
          widget.onReset?.call();
        }
      },
    );
  }

  void _showOnlineApprovalPromptDialog() {
    _showApproveDeclineDialog(
      onDecline: () {
        _dismissActiveDialog();
        final myRoleStr =
            _roomManager.role == OnlineRole.host ? 'host' : 'guest';
        _roomManager.sendGameState({
          'type': 'reload_decline',
          'sender': myRoleStr,
        });
      },
      onApprove: () {
        _dismissActiveDialog();
        final myRoleStr =
            _roomManager.role == OnlineRole.host ? 'host' : 'guest';
        _roomManager.sendGameState({
          'type': 'reload_approve',
          'sender': myRoleStr,
        });
        if (_roomManager.role == OnlineRole.host) {
          widget.onReset?.call();
        }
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
      barrierColor: AppTheme.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Restart match?',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your opponent requested a fresh board. Approve to reset now.',
                style: AppTheme.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      isPrimary: false,
                      color: AppTheme.danger,
                      label: const Text('Decline'),
                      onPressed: onDecline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassButton(
                      isPrimary: true,
                      label: const Text('Approve'),
                      onPressed: onApprove,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showConnectionClosedDialog() {
    _dismissActiveDialog();
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppTheme.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Connection closed',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your opponent left the room or disconnected.',
                style: AppTheme.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassButton(
                isPrimary: true,
                label: const Text('Return to games'),
                onPressed: () {
                  _dismissActiveDialog();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeclinedDialog() {
    showDialog(
      context: context,
      barrierColor: AppTheme.modalBarrier,
      builder: (dialogContext) {
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Request declined',
                style: AppTheme.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your opponent declined the restart request.',
                style: AppTheme.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassButton(
                isPrimary: true,
                label: const Text('Continue'),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _confirmLeave({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          barrierColor: AppTheme.modalBarrier,
          builder: (dialogContext) => _dialogCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AppTheme.headlineMd),
                const SizedBox(height: 10),
                Text(message, style: AppTheme.bodyMd),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        isPrimary: false,
                        label: const Text('Stay'),
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GlassButton(
                        isPrimary: true,
                        color: AppTheme.danger,
                        label: const Text('Leave'),
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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

  @override
  void didUpdateWidget(covariant GameShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isWinner && !oldWidget.isWinner && !_didFireWinSound) {
      _didFireWinSound = true;
      AudioService.instance.win();
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted && widget.isWinner) {
          setState(() => _showWinOverlay = true);
        }
      });
    }
    if (!widget.isWinner && oldWidget.isWinner) {
      _didFireWinSound = false;
      _showWinOverlay = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final netManager = Provider.of<NetworkManager>(context);
    final roomManager = Provider.of<SupabaseRoomManager>(context);

    return Scaffold(
      backgroundColor: AppTheme.obsidianCanvas,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(57),
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.graphitePanel,
            border: Border(
              bottom: BorderSide(color: AppTheme.borderHairline, width: 1),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 56,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.textSecondary,
                size: 20,
              ),
              tooltip: 'Back',
              onPressed: () async {
                if (widget.isOnlineGame) {
                  final leave = await _confirmLeave(
                    title: 'Leave online match?',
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
                    title: 'Leave match?',
                    message: 'This disconnects your local Wi-Fi game session.',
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
            title: Text(
              widget.title,
              style: AppTheme.headlineMd.copyWith(fontSize: 17),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.help_outline_rounded,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
                tooltip: 'Rules',
                onPressed: () => _showRules(context),
              ),
              if (widget.onReset != null)
                IconButton(
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  tooltip: 'Reset',
                  onPressed: _handleResetClick,
                ),
              ...?widget.actions,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          const PrecisionBackground(),
          SafeArea(
            top: false,
            child: Column(
              children: [
                // Connection telemetry strip
                if (widget.isOnlineGame)
                  _connectionBanner(
                    icon: Icons.public_rounded,
                    label:
                        'Online · ${roomManager.role == OnlineRole.host ? 'Host' : 'Guest'}',
                    color: AppTheme.info,
                  )
                else if (netManager.isConnected)
                  _connectionBanner(
                    icon: Icons.wifi_rounded,
                    label:
                        'Local Wi-Fi · ${netManager.role == NetworkRole.host ? 'Host' : 'Client'}',
                    color: AppTheme.success,
                  ),

                // Telemetry + optional progress bar header
                if (widget.statusWidget != null || widget.progressValue != null)
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 500),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.statusWidget != null)
                            Center(child: widget.statusWidget!),
                          if (widget.progressValue != null) ...[
                            if (widget.statusWidget != null)
                              const SizedBox(height: 10),
                            AppProgressBar(
                              value: widget.progressValue,
                              label: widget.progressLabel,
                              trailingText: widget.progressTrailing,
                              showPercent: widget.progressTrailing == null,
                              color: widget.isWinner
                                  ? AppTheme.success
                                  : AppTheme.accent,
                              height: 3.5,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                // Main game area
                Expanded(
                  child: Center(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 16.0,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          WinOverlay(
            isVisible: _showWinOverlay,
            title: widget.winTitle ?? 'Match complete',
            subtitle: widget.winSubtitle ?? 'Session cleared',
            isOnlineOrNetworkGuest:
                (widget.isOnlineGame && roomManager.role == OnlineRole.guest) ||
                (_netManager.isConnected &&
                    _netManager.role == NetworkRole.client),
            onPlayAgain: widget.onReset != null ? _handleResetClick : null,
          ),
        ],
      ),
    );
  }

  Widget _connectionBanner({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.graphitePanel,
        border: Border(
          bottom: BorderSide(color: AppTheme.borderHairline, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.mono(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showRules(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: AppTheme.modalBarrier,
      builder: (dialogContext) => _dialogCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  color: AppTheme.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'How to play ${widget.title}',
                    style: AppTheme.headlineMd.copyWith(fontSize: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  widget.rules,
                  style: AppTheme.bodyMd.copyWith(height: 1.55),
                ),
              ),
            ),
            const SizedBox(height: 20),
            GlassButton(
              isPrimary: true,
              label: const Text('Got it'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
