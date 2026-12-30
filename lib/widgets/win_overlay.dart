import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:lottie/lottie.dart';

/// Modern match-complete dialog inheriting Obsidian / Bone / Vermilion tokens.
class WinOverlay extends StatelessWidget {
  final bool isVisible;
  final String title;
  final String subtitle;
  final VoidCallback? onPlayAgain;
  final bool isOnlineOrNetworkGuest;

  const WinOverlay({
    super.key,
    required this.isVisible,
    this.title = 'Match complete',
    required this.subtitle,
    this.onPlayAgain,
    this.isOnlineOrNetworkGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: AppTheme.calmCurve,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: isVisible
          ? Stack(
              key: const ValueKey('win_overlay_content'),
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: ColoredBox(color: c.modalBarrier)),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 360),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
                          border: Border.all(color: c.borderStrong, width: 1),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                width: 84,
                                height: 84,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Lottie.asset(
                                  'assets/lottie/trophy.json',
                                  repeat: false,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _cleanTitle(title),
                              textAlign: TextAlign.center,
                              style: displayStyle(context, fontSize: 38),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: bodyStyle(context, color: c.mutedText),
                            ),
                            const SizedBox(height: 24),
                            if (!isOnlineOrNetworkGuest &&
                                onPlayAgain != null) ...[
                              GlassButton(
                                label: const Text('Play again'),
                                icon: const Icon(Icons.replay_rounded),
                                isPrimary: true,
                                onPressed: onPlayAgain,
                              ),
                              const SizedBox(height: 10),
                            ] else ...[
                              Text(
                                'Waiting for host to restart...',
                                textAlign: TextAlign.center,
                                style: bodyStyle(
                                  context,
                                  fontSize: 13,
                                  color: c.mutedText,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            GlassButton(
                              label: const Text('Back to games'),
                              isPrimary: false,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }

  String _cleanTitle(String raw) {
    final cleaned = raw.replaceAll('!', '').trim();
    if (cleaned.isEmpty || cleaned.toUpperCase() == 'CONGRATULATIONS') {
      return 'Well played';
    }
    return cleaned;
  }
}
