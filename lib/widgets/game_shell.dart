import 'package:flutter/material.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:provider/provider.dart';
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
  final double? progressValue;
  final String? progressLabel;
  final String? progressTrailing;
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

  Widget _dialogCard({required Widget child}) {
    final c = galleryColors(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
              border: Border.all(color: c.borderStrong, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  void _showWaitingDialog({required VoidCallback onCancel}) {
    final c = galleryColors(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: c.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Restart request sent', style: displayStyle(context, fontSize: 30)),
              const SizedBox(height: 14),
              const AppProgressBar(value: null, label: 'Waiting for opponent'),
              const SizedBox(height: 20),
              GlassButton(
                isPrimary: false,
                color: c.accent,
                label: const Text('Cancel request'),
                onPressed: onCancel,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showApproveDeclineDialog({
    required VoidCallback onDecline,
    required VoidCallback onApprove,
  }) {
    final c = galleryColors(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: c.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Restart match?', style: displayStyle(context, fontSize: 30)),
              const SizedBox(height: 8),
              Text(
                'Your opponent wants to start a fresh board.',
                style: bodyStyle(context, color: c.mutedText),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      isPrimary: false,
                      color: c.accent,
                      label: const Text('Decline'),
                      onPressed: onDecline,
                    ),
                  ),
                  const SizedBox(width: 10),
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
    final c = galleryColors(context);
    _dismissActiveDialog();
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: c.modalBarrier,
      builder: (dialogContext) {
        _activeDialogContext = dialogContext;
        return _dialogCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Connection closed', style: displayStyle(context, fontSize: 30)),
              const SizedBox(height: 8),
              Text(
                'Your opponent left the room or disconnected.',
                style: bodyStyle(context, color: c.mutedText),
              ),
              const SizedBox(height: 22),
              GlassButton(
                isPrimary: true,
                label: const Text('Back to games'),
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
    final c = galleryColors(context);
    showDialog(
      context: context,
      barrierColor: c.modalBarrier,
      builder: (dialogContext) => _dialogCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Request declined', style: displayStyle(context, fontSize: 30)),
            const SizedBox(height: 8),
            Text(
              'Your opponent chose to keep playing this board.',
              style: bodyStyle(context, color: c.mutedText),
            ),
            const SizedBox(height: 20),
            GlassButton(
              isPrimary: true,
              label: const Text('Continue'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmLeave({
    required String title,
    required String message,
  }) async {
    final c = galleryColors(context);
    return await showDialog<bool>(
          context: context,
          barrierColor: c.modalBarrier,
          builder: (dialogContext) => _dialogCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: displayStyle(context, fontSize: 30)),
                const SizedBox(height: 8),
                Text(message, style: bodyStyle(context, color: c.mutedText)),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        isPrimary: false,
                        label: const Text('Stay'),
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassButton(
                        isPrimary: true,
                        color: c.accent,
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
      Future.delayed(const Duration(milliseconds: 560), () {
        if (mounted && widget.isWinner) setState(() => _showWinOverlay = true);
      });
    }
    if (!widget.isWinner && oldWidget.isWinner) {
      _didFireWinSound = false;
      _showWinOverlay = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final netManager = Provider.of<NetworkManager>(context);
    final roomManager = Provider.of<SupabaseRoomManager>(context);
    ThemeController? themeCtrl;
    try {
      themeCtrl = context.watch<ThemeController>();
    } catch (_) {}

    final screenH = MediaQuery.sizeOf(context).height;
    final maxBoardWidth = (screenH < 820) ? 400.0 : 470.0;

    return Scaffold(
      backgroundColor: c.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(57),
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(bottom: BorderSide(color: c.border, width: 1)),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 56,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: c.bone, size: 20),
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
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title.toUpperCase(),
                  style: displayStyle(context, fontSize: 26, height: 1.0),
                ),
              ],
            ),
            centerTitle: false,
            actions: [
              if (themeCtrl != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Center(
                    child: EditorialLightSwitch(
                      isDark: themeCtrl.isDark,
                      onToggle: themeCtrl.toggle,
                    ),
                  ),
                ),
              IconButton(
                icon: Icon(Icons.help_outline_rounded, color: c.mutedText, size: 20),
                tooltip: 'Rules',
                onPressed: () => _showRules(context),
              ),
              if (widget.onReset != null)
                IconButton(
                  icon: Icon(Icons.refresh_rounded, color: c.bone, size: 20),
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
                if (widget.isOnlineGame)
                  _banner(
                    c,
                    icon: Icons.public_rounded,
                    label:
                        'Online · ${roomManager.role == OnlineRole.host ? 'Host' : 'Guest'}',
                    color: c.info,
                  )
                else if (netManager.isConnected)
                  _banner(
                    c,
                    icon: Icons.wifi_rounded,
                    label:
                        'Local Wi-Fi · ${netManager.role == NetworkRole.host ? 'Host' : 'Client'}',
                    color: c.success,
                  ),

                if (widget.statusWidget != null || widget.progressValue != null)
                  Center(
                    child: Container(
                      constraints: BoxConstraints(maxWidth: maxBoardWidth),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.statusWidget != null)
                            Center(child: widget.statusWidget!),
                          if (widget.progressValue != null) ...[
                            if (widget.statusWidget != null)
                              const SizedBox(height: 8),
                            AppProgressBar(
                              value: widget.progressValue,
                              label: widget.progressLabel,
                              trailingText: widget.progressTrailing,
                              showPercent: widget.progressTrailing == null,
                              color: widget.isWinner ? c.success : c.accent,
                              height: 4,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Container(
                        constraints: BoxConstraints(maxWidth: maxBoardWidth),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          WinOverlay(
            isVisible: _showWinOverlay,
            title: widget.winTitle ?? 'Well played',
            subtitle: widget.winSubtitle ?? 'Match complete',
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

  Widget _banner(
    GalleryColors c, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: bodyStyle(context, fontSize: 12, color: c.mutedText)),
        ],
      ),
    );
  }

  void _showRules(BuildContext context) {
    final c = galleryColors(context);
    showDialog(
      context: context,
      barrierColor: c.modalBarrier,
      builder: (dialogContext) => _dialogCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_outlined, color: c.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'How to play ${widget.title}',
                    style: displayStyle(context, fontSize: 28),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: c.border, thickness: 1),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: Text(widget.rules, style: bodyStyle(context, height: 1.55)),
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
