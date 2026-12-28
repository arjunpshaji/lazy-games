import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/services/ad_free_service.dart';
import 'package:lazy_games/services/admob_service.dart';
import 'package:lazy_games/services/app_config_service.dart';
import 'package:lazy_games/services/entitlement_service.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:provider/provider.dart';

enum _LobbyPhase { loading, disabled, webUnsupported, adGate, lobby }

/// Bottom sheet for the online (internet) multiplayer lobby.
class OnlineLobbySheet extends StatefulWidget {
  final String gameId;
  final String gameTitle;
  final Color gameColor;
  final String gameRoute;

  const OnlineLobbySheet({
    super.key,
    required this.gameId,
    required this.gameTitle,
    required this.gameColor,
    required this.gameRoute,
  });

  @override
  State<OnlineLobbySheet> createState() => _OnlineLobbySheetState();
}

class _OnlineLobbySheetState extends State<OnlineLobbySheet> {
  late final TextEditingController _codeController;
  late final SupabaseRoomManager _roomManager;

  _LobbyPhase _phase = _LobbyPhase.loading;
  bool _showJoinInput = false;
  bool _navigated = false;
  bool _adLoading = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _roomManager = context.read<SupabaseRoomManager>();
    _roomManager.addMessageListener(_onRoomMessage);
    _checkAccess();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _roomManager.removeMessageListener(_onRoomMessage);
    super.dispose();
  }

  void _onRoomMessage(Map<String, dynamic> packet) {
    if (!mounted) return;
    if (packet['type'] == 'room_connected' && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pop(context);
          Navigator.pushNamed(
            context,
            widget.gameRoute,
            arguments: {'online': true},
          );
        }
      });
    }
  }

  Future<void> _checkAccess() async {
    final enabled = await AppConfigService.instance.fetchAndCacheConfig(
      forceRefresh: true,
    );
    if (!enabled) {
      setState(() => _phase = _LobbyPhase.disabled);
      return;
    }

    if (kIsWeb) {
      if (AppConfigService.instance.isAdFreeFeatureEnabled) {
        _onEntitlementGranted();
      } else {
        setState(() => _phase = _LobbyPhase.webUnsupported);
      }
      return;
    }

    final isAdFree = await AdFreeService.instance.isAdFree(forceRefresh: true);
    if (isAdFree) {
      _onEntitlementGranted();
      return;
    }

    final hasAccess = await EntitlementService.instance.hasOnlineAccess();
    if (hasAccess) {
      _onEntitlementGranted();
    } else {
      setState(() => _phase = _LobbyPhase.adGate);
      if (AdMobService.instance.isSupported) {
        AdMobService.instance.loadRewardedAd();
      }
    }
  }

  void _onEntitlementGranted() {
    if (mounted) setState(() => _phase = _LobbyPhase.lobby);
  }

  Future<void> _watchAd() async {
    setState(() => _adLoading = true);
    await AdMobService.instance.showRewardedAd(
      onRewarded: () async {
        await EntitlementService.instance.unlockForOneHour();
        if (mounted) _onEntitlementGranted();
      },
      onFailed: () {
        if (mounted) {
          setState(() => _adLoading = false);
          AppSnackBar.showError(context, 'Ad not available. Please try again.');
        }
      },
    );
    if (mounted) setState(() => _adLoading = false);
  }

  Future<void> _createRoom() async {
    await _roomManager.createRoom(widget.gameId);
    if (_roomManager.lastError != null && mounted) {
      AppSnackBar.showError(context, _roomManager.lastError!);
    }
  }

  Future<void> _joinRoom(String code) async {
    if (code.trim().isEmpty) return;
    await _roomManager.joinRoom(code);
    if (_roomManager.lastError != null && mounted) {
      AppSnackBar.showError(context, _roomManager.lastError!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderColor: AppTheme.borderStrong,
              borderRadius: AppTheme.radiusSheet,
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: AppTheme.keycapDecoration(
                            borderRadius: AppTheme.radiusChip,
                          ),
                          child: const Icon(
                            Icons.public_rounded,
                            color: AppTheme.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Online · ${widget.gameTitle}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.headlineMd.copyWith(
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                'Play with anyone over the internet',
                                style: AppTheme.bodySm.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),
                    _buildBody(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_phase) {
      case _LobbyPhase.loading:
        return _buildLoading();
      case _LobbyPhase.disabled:
        return _buildStatusState(
          icon: Icons.wifi_off_rounded,
          color: AppTheme.danger,
          title: 'Online play unavailable',
          description:
              'Online multiplayer is temporarily paused. Try again shortly.',
        );
      case _LobbyPhase.webUnsupported:
        return _buildStatusState(
          icon: Icons.smartphone_rounded,
          color: AppTheme.warning,
          title: 'Mobile app required',
          description:
              'Online multiplayer runs on the Android and iOS builds.',
        );
      case _LobbyPhase.adGate:
        return _buildAdGate();
      case _LobbyPhase.lobby:
        return _buildLobby();
    }
  }

  Widget _buildLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        AppProgressBar(
          value: null,
          label: 'Checking room availability',
          color: AppTheme.accent,
          height: 3,
        ),
        SizedBox(height: 18),
        AppLobbySkeleton(showTwoCards: true),
      ],
    );
  }

  Widget _buildStatusState({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
        const SizedBox(height: 16),
        Text(title, style: AppTheme.headlineMd, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(description, style: AppTheme.bodyMd, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        GlassButton(
          isPrimary: true,
          label: const Text('Close'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildAdGate() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 48,
            height: 48,
            decoration: AppTheme.keycapDecoration(borderRadius: 14),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: AppTheme.accent,
              size: 22,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Unlock online play',
          style: AppTheme.headlineMd,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Watch a short ad to enable online multiplayer for 1 hour.',
          style: AppTheme.bodyMd,
          textAlign: TextAlign.center,
        ),
        if (_adLoading) ...[
          const SizedBox(height: 16),
          const AppProgressBar(
            value: null,
            label: 'Preparing rewarded ad',
            color: AppTheme.accent,
            height: 3,
          ),
        ],
        const SizedBox(height: 24),
        GlassButton(
          isPrimary: true,
          icon: const Icon(Icons.play_circle_outline_rounded),
          label: Text(_adLoading ? 'Loading ad' : 'Watch ad and unlock'),
          onPressed: _adLoading ? null : _watchAd,
        ),
        const SizedBox(height: 10),
        GlassButton(
          isPrimary: false,
          label: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildLobby() {
    return Consumer<SupabaseRoomManager>(
      builder: (context, rm, _) {
        if (rm.role == OnlineRole.host && rm.isSearching) {
          return _buildHostWaiting(rm);
        }
        if (rm.role == OnlineRole.guest && rm.isSearching) {
          return _buildGuestConnecting();
        }
        if (_showJoinInput) {
          return _buildJoinInput();
        }
        return _buildCreateJoin();
      },
    );
  }

  Widget _buildCreateJoin() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: _createRoom,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: Container(
              height: 100,
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.anodizedCard,
                borderColor: AppTheme.borderStrong,
                borderRadius: AppTheme.radiusCard,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppTheme.accent,
                    size: 22,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create room',
                    style: AppTheme.titleCard.copyWith(fontSize: 14),
                  ),
                  Text(
                    'Generate code',
                    style: AppTheme.mono(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _showJoinInput = true),
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: Container(
              height: 100,
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.anodizedCard,
                borderColor: AppTheme.borderStrong,
                borderRadius: AppTheme.radiusCard,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.login_rounded,
                    color: AppTheme.success,
                    size: 22,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Join room',
                    style: AppTheme.titleCard.copyWith(fontSize: 14),
                  ),
                  Text(
                    'Enter 6-char code',
                    style: AppTheme.mono(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHostWaiting(SupabaseRoomManager rm) {
    final code = rm.roomCode ?? '------';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.panelDecoration(
            color: AppTheme.anodizedCard,
            borderRadius: AppTheme.radiusCard,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Share room code',
                textAlign: TextAlign.center,
                style: AppTheme.bodySm.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => _copyCode(code),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.elevatedSlate,
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    border: Border.all(
                      color: AppTheme.accent.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        code,
                        style: AppTheme.mono(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.copy_rounded,
                        color: AppTheme.accent,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const AppProgressBar(
                value: null,
                label: 'Waiting for opponent to join',
                color: AppTheme.accent,
                height: 3,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassButton(
          isPrimary: false,
          color: AppTheme.danger,
          label: const Text('Cancel room'),
          onPressed: () async {
            await rm.leaveRoom();
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildGuestConnecting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        AppProgressBar(
          value: null,
          label: 'Connecting to room',
          color: AppTheme.success,
          height: 3,
        ),
        SizedBox(height: 16),
        AppLobbySkeleton(showTwoCards: false),
      ],
    );
  }

  Widget _buildJoinInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Room code',
          style: AppTheme.bodySm.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _codeController,
          style: AppTheme.mono(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            letterSpacing: 6,
          ),
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          maxLength: 6,
          decoration: const InputDecoration(
            hintText: 'ABCD12',
            counterText: '',
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            UpperCaseTextFormatter(),
          ],
          onSubmitted: _joinRoom,
        ),
        const SizedBox(height: 14),
        GlassButton(
          isPrimary: true,
          label: const Text('Join game'),
          onPressed: () => _joinRoom(_codeController.text),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            setState(() => _showJoinInput = false);
            _codeController.clear();
          },
          child: const Text('Back'),
        ),
      ],
    );
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    AppSnackBar.showSuccess(context, 'Room code $code copied');
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
