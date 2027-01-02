import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_avatar.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/play_games_service.dart';
import 'package:lazy_games/services/supabase_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:provider/provider.dart';

/// Tactile Carved Walnut & Parchment modal for:
/// 1) Profile Setup & 12-Crest Avatar Picker
/// 2) Account & Sync (Google OAuth, Email/Password Sign-In & Sign-Up, Play Games Services)
class ProfileAccountModal extends StatefulWidget {
  final int initialTab; // 0 = Profile & Avatar, 1 = Account & Sync

  const ProfileAccountModal({super.key, this.initialTab = 0});

  @override
  State<ProfileAccountModal> createState() => _ProfileAccountModalState();
}

class _ProfileAccountModalState extends State<ProfileAccountModal> {
  late int _tab;
  late TextEditingController _nameController;
  late String _selectedAvatarId;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSignUpMode = false;
  bool _authBusy = false;
  String? _authMessage;
  bool _authError = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    final p = context.read<PlayerProgressProvider>();
    _nameController = TextEditingController(text: p.username);
    _selectedAvatarId = p.avatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(PlayerProgressProvider progress) async {
    await progress.updateProfile(
      username: _nameController.text,
      avatarId: _selectedAvatarId,
      markSetupDone: true,
    );
    AudioService.instance.wordFound();
    if (!mounted) return;
    AppSnackBar.showSuccess(context, 'Profile saved & syncing!');
    Navigator.of(context).pop();
  }

  Future<void> _handleEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _authError = true;
        _authMessage = 'Please enter a valid email address.';
      });
      return;
    }
    if (password.length < 6) {
      setState(() {
        _authError = true;
        _authMessage = 'Password must be at least 6 characters.';
      });
      return;
    }

    setState(() {
      _authBusy = true;
      _authMessage = null;
      _authError = false;
    });

    try {
      if (_isSignUpMode) {
        final res = await SupabaseService.instance.signUpWithEmail(
          email,
          password,
          username: _nameController.text,
        );
        if (!mounted) return;
        setState(() {
          _authError = false;
          _authMessage = res.session != null
              ? 'Account created! Progress synced.'
              : 'Check your email to confirm your account.';
        });
      } else {
        await SupabaseService.instance.signInWithEmail(email, password);
        if (!mounted) return;
        await context.read<PlayerProgressProvider>().syncFromCloud();
        if (!mounted) return;
        setState(() {
          _authError = false;
          _authMessage = 'Signed in & cloud progress loaded!';
        });
      }
      AudioService.instance.wordFound();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _authError = true;
        _authMessage = e.toString().replaceAll('AuthException(', '').replaceAll(')', '');
      });
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _handleResetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _authError = true;
        _authMessage = 'Enter your email above first.';
      });
      return;
    }
    setState(() => _authBusy = true);
    try {
      await SupabaseService.instance.sendPasswordReset(email);
      if (!mounted) return;
      setState(() {
        _authError = false;
        _authMessage = 'Password reset link sent to $email.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _authError = true;
        _authMessage = 'Could not send reset email: $e';
      });
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _authBusy = true;
      _authMessage = null;
      _authError = false;
    });
    try {
      await SupabaseService.instance.signInWithGoogle();
      if (!mounted) return;
      setState(() {
        _authError = false;
        _authMessage = 'Continue in the Google sign-in window.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _authError = true;
        _authMessage =
            'Google Sign-In needs OAuth enabled in Supabase Auth settings.';
      });
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _handlePlayGames() async {
    if (!PlayGamesService.instance.isPlatformSupported) {
      setState(() {
        _authError = false;
        _authMessage =
            'Play Games Services activates on Android (and Game Center on iOS).';
      });
      return;
    }
    setState(() => _authBusy = true);
    final ok = await context.read<PlayerProgressProvider>().connectPlayGames();
    if (!mounted) return;
    setState(() {
      _authBusy = false;
      _authError = !ok;
      _authMessage = ok
          ? 'Connected to Play Games!'
          : 'Play Games not configured on this device yet.';
    });
  }

  Future<void> _handleSignOut() async {
    setState(() => _authBusy = true);
    await SupabaseService.instance.signOutToGuest();
    if (!mounted) return;
    setState(() {
      _authBusy = false;
      _authError = false;
      _authMessage = 'Signed out. Playing as Guest.';
    });
  }

  String _syncLabel(CloudSyncStatus s) {
    switch (s) {
      case CloudSyncStatus.synced:
        return 'Synced';
      case CloudSyncStatus.syncing:
        return 'Syncing...';
      case CloudSyncStatus.error:
        return 'Offline';
      case CloudSyncStatus.local:
        return 'Local';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 680),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: WoodPanel(
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: QuestButton(
                            label: 'Profile',
                            style: _tab == 0
                                ? QuestButtonStyle.gold
                                : QuestButtonStyle.parchment,
                            height: 38,
                            fontSize: 16,
                            onPressed: () => setState(() => _tab = 0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: QuestButton(
                            label: 'Account',
                            style: _tab == 1
                                ? QuestButtonStyle.gold
                                : QuestButtonStyle.parchment,
                            height: 38,
                            fontSize: 16,
                            onPressed: () => setState(() => _tab = 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ParchmentCard(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                          child: _tab == 0
                              ? _buildProfileTab(context, progress)
                              : _buildAccountTab(context, progress),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const RibbonBanner(
              text: 'PLAYER PROFILE',
              color: QuestColors.btnGold,
              shadowColor: QuestColors.btnGoldLip,
              fontSize: 24,
            ),
            Positioned(
              right: -4,
              top: 6,
              child: QuestIconButton(
                icon: Icons.close_rounded,
                style: QuestButtonStyle.red,
                size: 36,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(
    BuildContext context,
    PlayerProgressProvider progress,
  ) {
    final activeAv = avatarById(_selectedAvatarId);
    final syncColor = progress.syncStatus == CloudSyncStatus.synced
        ? QuestColors.btnGreenLip
        : QuestColors.parchmentMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero Avatar Preview + Display Name
        Row(
          children: [
            AvatarCrest(avatarId: _selectedAvatarId, size: 70, selected: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeAv.name.toUpperCase(),
                    style: displayStyle(
                      context,
                      fontSize: 22,
                      color: QuestColors.parchmentInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        progress.syncStatus == CloudSyncStatus.synced
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_queue_rounded,
                        size: 14,
                        color: syncColor,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'LVL ${progress.playerLevel} · ${_syncLabel(progress.syncStatus)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: monoStyle(
                            context,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: syncColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        Text(
          'DISPLAY NAME',
          style: monoStyle(
            context,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: QuestColors.parchmentMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          maxLength: 20,
          style: bodyStyle(
            context,
            fontWeight: FontWeight.w700,
            color: QuestColors.parchmentLight,
          ),
          decoration: InputDecoration(
            hintText: 'Enter hero name...',
            counterText: '',
            fillColor: QuestColors.wellSurface,
            hintStyle: bodyStyle(context, color: const Color(0x99F5DEB2)),
            prefixIcon: const Icon(
              Icons.badge_rounded,
              color: QuestColors.starLit,
              size: 18,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: QuestColors.woodOutline,
                width: 2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: QuestColors.btnGold,
                width: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        Text(
          'CHOOSE CREST AVATAR',
          style: monoStyle(
            context,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: QuestColors.parchmentMuted,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: kPlayerAvatars.length,
          itemBuilder: (_, idx) {
            final av = kPlayerAvatars[idx];
            final sel = av.id == _selectedAvatarId;
            return Tooltip(
              message: av.name,
              child: Center(
                child: AvatarCrest(
                  avatarId: av.id,
                  size: 56,
                  selected: sel,
                  onTap: () {
                    AudioService.instance.buttonTap();
                    setState(() => _selectedAvatarId = av.id);
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        QuestButton(
          label: 'Save Profile',
          icon: Icons.check_rounded,
          style: QuestButtonStyle.green,
          onPressed: () => _saveProfile(progress),
        ),
      ],
    );
  }

  Widget _buildAccountTab(
    BuildContext context,
    PlayerProgressProvider progress,
  ) {
    final supa = SupabaseService.instance;
    final linked = supa.isLinkedAccount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Current Account Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: QuestColors.wellSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: QuestColors.woodOutline, width: 2),
          ),
          child: Row(
            children: [
              AvatarCrest(avatarId: progress.avatarId, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supa.authProviderLabel.toUpperCase(),
                      style: displayStyle(
                        context,
                        fontSize: 18,
                        color: QuestColors.starLit,
                      ),
                    ),
                    Text(
                      supa.currentEmail ?? 'Guest cloud save',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(
                        context,
                        fontSize: 11.5,
                        color: QuestColors.parchmentLight,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sync now',
                icon: const Icon(Icons.sync_rounded, color: QuestColors.starLit),
                onPressed: _authBusy ? null : () => progress.syncFromCloud(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_authMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _authError
                  ? const Color(0x28D14034)
                  : const Color(0x2874B133),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _authError
                    ? QuestColors.btnRed
                    : QuestColors.btnGreenLip,
                width: 1.5,
              ),
            ),
            child: Text(
              _authMessage!,
              style: bodyStyle(
                context,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: QuestColors.parchmentInk,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (!linked) ...[
          // Social / Platform Sign-In buttons
          QuestButton(
            label: 'Sign in with Google',
            icon: Icons.g_mobiledata_rounded,
            style: QuestButtonStyle.blue,
            height: 44,
            onPressed: _authBusy ? null : _handleGoogleSignIn,
          ),
          const SizedBox(height: 8),
          QuestButton(
            label: PlayGamesService.instance.isSignedIn
                ? 'Play Games Connected'
                : 'Google Play Games',
            icon: Icons.sports_esports_rounded,
            style: PlayGamesService.instance.isSignedIn
                ? QuestButtonStyle.green
                : QuestButtonStyle.purple,
            height: 44,
            onPressed: _authBusy ? null : _handlePlayGames,
          ),
          const SizedBox(height: 14),

          // Divider
          Row(
            children: [
              const Expanded(child: Divider(color: Color(0x443B2316))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'OR EMAIL',
                  style: monoStyle(
                    context,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: QuestColors.parchmentMuted,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: Color(0x443B2316))),
            ],
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: bodyStyle(context, color: QuestColors.parchmentLight),
            decoration: InputDecoration(
              hintText: 'Email address',
              fillColor: QuestColors.wellSurface,
              hintStyle: bodyStyle(context, color: const Color(0x99F5DEB2)),
              prefixIcon: const Icon(
                Icons.email_outlined,
                color: QuestColors.parchmentEdge,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: true,
            style: bodyStyle(context, color: QuestColors.parchmentLight),
            decoration: InputDecoration(
              hintText: 'Password (min 6 chars)',
              fillColor: QuestColors.wellSurface,
              hintStyle: bodyStyle(context, color: const Color(0x99F5DEB2)),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: QuestColors.parchmentEdge,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 12),
          QuestButton(
            label: _authBusy
                ? 'Working...'
                : (_isSignUpMode ? 'Create Account' : 'Sign In'),
            style: QuestButtonStyle.green,
            height: 44,
            onPressed: _authBusy ? null : _handleEmailAuth,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => setState(() => _isSignUpMode = !_isSignUpMode),
                child: Text(
                  _isSignUpMode ? 'Have an account? Sign in' : 'New player? Sign up',
                  style: bodyStyle(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: QuestColors.parchmentInk,
                  ),
                ),
              ),
              if (!_isSignUpMode)
                TextButton(
                  onPressed: _authBusy ? null : _handleResetPassword,
                  child: Text(
                    'Forgot?',
                    style: bodyStyle(
                      context,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: QuestColors.parchmentMuted,
                    ),
                  ),
                ),
            ],
          ),
        ] else ...[
          QuestButton(
            label: 'Sync Cloud Now',
            icon: Icons.cloud_sync_rounded,
            style: QuestButtonStyle.green,
            height: 44,
            onPressed: _authBusy ? null : () => progress.syncFromCloud(),
          ),
          const SizedBox(height: 10),
          QuestButton(
            label: 'Google Play Games',
            icon: Icons.sports_esports_rounded,
            style: QuestButtonStyle.purple,
            height: 44,
            onPressed: _authBusy ? null : _handlePlayGames,
          ),
          const SizedBox(height: 10),
          QuestButton(
            label: 'Sign Out to Guest',
            icon: Icons.logout_rounded,
            style: QuestButtonStyle.red,
            height: 44,
            onPressed: _authBusy ? null : _handleSignOut,
          ),
        ],
      ],
    );
  }
}
