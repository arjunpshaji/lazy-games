import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/precision_background.dart';

/// Precision boot screen replacing the glowing Orbitron + Lottie splash.
/// Displays a calm brand mark, wordmark, and stepped determinate progress bar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  Timer? _stepTimer;
  Timer? _navTimer;

  int _stepIndex = 0;
  static const List<(double, String)> _bootSteps = [
    (0.28, 'Initializing audio engine'),
    (0.64, 'Syncing game suite'),
    (1.0, 'Ready'),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fade = CurvedAnimation(parent: _entryController, curve: AppTheme.calmCurve);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(_fade);

    _entryController.forward();

    _stepTimer = Timer.periodic(const Duration(milliseconds: 520), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_stepIndex < _bootSteps.length - 1) {
        setState(() => _stepIndex++);
      } else {
        timer.cancel();
      }
    });

    _navTimer = Timer(const Duration(milliseconds: 1850), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _navTimer?.cancel();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (progress, statusText) = _bootSteps[_stepIndex];

    return Scaffold(
      backgroundColor: AppTheme.obsidianCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PrecisionBackground(),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 64,
                              height: 64,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.anodizedCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.borderStrong,
                                  width: 1,
                                ),
                              ),
                              child: const _MonolithMark(),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Lazy Games',
                            textAlign: TextAlign.center,
                            style: AppTheme.displayLgMobile,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '13 mind and board games',
                            textAlign: TextAlign.center,
                            style: AppTheme.bodyMd.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 40),
                          AppProgressBar(
                            value: progress,
                            label: statusText,
                            showPercent: true,
                            color: progress >= 1.0
                                ? AppTheme.success
                                : AppTheme.accent,
                            height: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Text(
                'Local · Wi-Fi · Online',
                textAlign: TextAlign.center,
                style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal geometric 3x3 precision grid logo mark.
class _MonolithMark extends StatelessWidget {
  const _MonolithMark();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(3, (row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(3, (col) {
            final isAccent = row == 1 && col == 1;
            final isMuted = (row + col).isOdd;
            return Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: isAccent
                    ? AppTheme.accent
                    : isMuted
                        ? AppTheme.borderStrong
                        : AppTheme.textPrimary,
                borderRadius: BorderRadius.circular(2.5),
              ),
            );
          }),
        );
      }),
    );
  }
}
