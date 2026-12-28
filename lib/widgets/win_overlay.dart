import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lottie/lottie.dart';
import 'glass_button.dart';

/// Restrained Monolith Precision match-complete overlay.
/// Removes neon text shadows, glowing pink/cyan borders, and full-screen fireworks
/// noise in favor of a calm matte dialog with clean hierarchy.
class WinOverlay extends StatelessWidget {
  final bool isVisible;
  final String title;
  final String subtitle;
  final VoidCallback? onPlayAgain;
  final bool isOnlineOrNetworkGuest;

  const WinOverlay({
    super.key,
    required this.isVisible,
    this.title = 'Session complete',
    required this.subtitle,
    this.onPlayAgain,
    this.isOnlineOrNetworkGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: AppTheme.calmCurve,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: isVisible
          ? Stack(
              key: const ValueKey('win_overlay_content'),
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                    child: const ColoredBox(color: AppTheme.modalBarrier),
                  ),
                ),
                SafeArea(
                  child: OrientationBuilder(
                    builder: (context, orientation) {
                      final isLandscape = orientation == Orientation.landscape;
                      return Center(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: isLandscape ? 16 : 24,
                            vertical: isLandscape ? 8 : 16,
                          ),
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: isLandscape ? 520 : 360,
                            ),
                            padding: EdgeInsets.all(isLandscape ? 20 : 28),
                            decoration: AppTheme.panelDecoration(
                              color: AppTheme.graphitePanel,
                              borderColor: AppTheme.borderStrong,
                              borderRadius: AppTheme.radiusSheet,
                            ),
                            child: isLandscape
                                ? _buildLandscapeContent(context)
                                : _buildPortraitContent(context),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildPortraitContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.successSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.success.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Lottie.asset(
              'assets/lottie/trophy.json',
              repeat: false,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ..._textContent(),
        const SizedBox(height: 24),
        ..._buttons(context),
      ],
    );
  }

  Widget _buildLandscapeContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.successSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.success.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Lottie.asset('assets/lottie/trophy.json', repeat: false),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._textContent(),
              const SizedBox(height: 16),
              ..._buttons(context),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _textContent() {
    return [
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.successSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Result',
            style: AppTheme.mono(fontSize: 11, color: AppTheme.success),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _normalizeTitle(title),
        textAlign: TextAlign.center,
        style: AppTheme.headlineMd.copyWith(fontSize: 22),
      ),
      const SizedBox(height: 6),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: AppTheme.bodyMd.copyWith(color: AppTheme.textSecondary),
      ),
    ];
  }

  String _normalizeTitle(String raw) {
    final cleaned = raw.replaceAll('!', '').trim();
    if (cleaned.toUpperCase() == 'CONGRATULATIONS') {
      return 'Match complete';
    }
    return cleaned;
  }

  List<Widget> _buttons(BuildContext context) {
    if (!isOnlineOrNetworkGuest && onPlayAgain != null) {
      return [
        GlassButton(
          label: const Text('Play again'),
          icon: const Icon(Icons.replay_rounded),
          onPressed: onPlayAgain,
          isPrimary: true,
        ),
        const SizedBox(height: 10),
        GlassButton(
          label: const Text('Back to games'),
          onPressed: () => Navigator.of(context).pop(),
          isPrimary: false,
        ),
      ];
    }
    return [
      Text(
        'Waiting for host to start a new round',
        textAlign: TextAlign.center,
        style: AppTheme.bodySm.copyWith(color: AppTheme.textMuted),
      ),
      const SizedBox(height: 14),
      GlassButton(
        label: const Text('Back to games'),
        onPressed: () => Navigator.of(context).pop(),
        isPrimary: false,
      ),
    ];
  }
}
