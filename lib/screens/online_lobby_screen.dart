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
          AppSnackBar.showError(context, 'Ad not available. Try again.');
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
    final c = galleryColors(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
              border: Border.all(color: c.borderStrong, width: 1),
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
                          decoration: BoxDecoration(
                            color: c.surfaceRaised,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.public_rounded, color: c.accent, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Online · ${widget.gameTitle}',
                                style: bodyStyle(
                                  context,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: c.bone,
                                ),
                              ),
                              Text(
                                'Play with anyone over the internet',
                                style: bodyStyle(context, fontSize: 12, color: c.mutedText),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: c.mutedText, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(color: c.border, thickness: 1),
                    const SizedBox(height: 18),
                    _buildBody(c),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(GalleryColors c) {
    switch (_phase) {
      case _LobbyPhase.loading:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppProgressBar(value: null, label: 'Checking availability'),
            SizedBox(height: 16),
            AppLobbySkeleton(showTwoCards: true),
          ],
        );
      case _LobbyPhase.disabled:
        return _status(c, 'Online play unavailable', 'Please try again later.');
      case _LobbyPhase.webUnsupported:
        return _status(c, 'Mobile app required', 'Online play runs on Android and iOS.');
      case _LobbyPhase.adGate:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Unlock online play', style: displayStyle(context, fontSize: 30)),
            const SizedBox(height: 6),
            Text(
              'Watch a short ad to enable online play for 1 hour.',
              style: bodyStyle(context, color: c.mutedText),
            ),
            if (_adLoading) ...[
              const SizedBox(height: 14),
              const AppProgressBar(value: null, label: 'Loading ad'),
            ],
            const SizedBox(height: 20),
            GlassButton(
              isPrimary: true,
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: Text(_adLoading ? 'Loading ad...' : 'Watch ad & unlock'),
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
      case _LobbyPhase.lobby:
        return Consumer<SupabaseRoomManager>(
          builder: (context, rm, _) {
            if (rm.role == OnlineRole.host && rm.isSearching) {
              final code = rm.roomCode ?? '------';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: c.background,
                      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                      border: Border.all(color: c.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Share this room code',
                          style: bodyStyle(context, fontSize: 12.5, color: c.mutedText),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: code));
                            AppSnackBar.showSuccess(context, 'Room code $code copied');
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                code,
                                style: monoStyle(
                                  context,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w500,
                                  color: c.bone,
                                  letterSpacing: 6,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(Icons.copy_rounded, size: 18, color: c.accent),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const AppProgressBar(
                          value: null,
                          label: 'Waiting for opponent to join',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassButton(
                    isPrimary: false,
                    color: c.accent,
                    label: const Text('Cancel room'),
                    onPressed: () async {
                      await rm.leaveRoom();
                      setState(() {});
                    },
                  ),
                ],
              );
            }
            if (rm.role == OnlineRole.guest && rm.isSearching) {
              return const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppProgressBar(value: null, label: 'Joining room'),
                  SizedBox(height: 14),
                  AppLobbySkeleton(showTwoCards: false),
                ],
              );
            }
            if (_showJoinInput) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _codeController,
                    style: monoStyle(context, fontSize: 22, color: c.bone, letterSpacing: 6),
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Room code',
                      hintText: 'ABCD12',
                      counterText: '',
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                      UpperCaseTextFormatter(),
                    ],
                    onSubmitted: _joinRoom,
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    isPrimary: true,
                    label: const Text('Join room'),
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
            return Row(
              children: [
                Expanded(
                  child: _OnlineChoice(
                    icon: Icons.add_circle_outline_rounded,
                    color: c.accent,
                    title: 'Create room',
                    subtitle: 'Generate code',
                    onTap: _createRoom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OnlineChoice(
                    icon: Icons.login_rounded,
                    color: c.success,
                    title: 'Join room',
                    subtitle: 'Enter 6-char code',
                    onTap: () => setState(() => _showJoinInput = true),
                  ),
                ),
              ],
            );
          },
        );
    }
  }

  Widget _status(GalleryColors c, String title, String msg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: displayStyle(context, fontSize: 30)),
        const SizedBox(height: 6),
        Text(msg, style: bodyStyle(context, color: c.mutedText)),
        const SizedBox(height: 20),
        GlassButton(
          isPrimary: true,
          label: const Text('Close'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _OnlineChoice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OnlineChoice({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Container(
        height: 98,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.background,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: Border.all(color: c.borderStrong, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(title, style: bodyStyle(context, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.bone)),
            Text(subtitle, style: monoStyle(context, fontSize: 10, color: c.mutedText)),
          ],
        ),
      ),
    );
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
