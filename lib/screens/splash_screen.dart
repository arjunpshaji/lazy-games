import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/precision_background.dart';

/// Clean modern splash screen inheriting the portfolio palette & fonts.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fade;
  Timer? _stepTimer;
  Timer? _navTimer;

  int _stepIndex = 0;
  static const List<(double, String)> _bootSteps = [
    (0.32, 'Starting audio'),
    (0.68, 'Loading 13 games'),
    (1.0, 'Ready'),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..forward();
    _fade = CurvedAnimation(parent: _entryController, curve: AppTheme.calmCurve);

    _stepTimer = Timer.periodic(const Duration(milliseconds: 460), (timer) {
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

    _navTimer = Timer(const Duration(milliseconds: 1650), () {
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
    final c = galleryColors(context);
    final (progress, statusText) = _bootSteps[_stepIndex];

    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PrecisionBackground(),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Minimal 3x3 arcade emblem
                        Container(
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF295645),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: c.borderStrong, width: 1),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(3, (row) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: List.generate(3, (col) {
                                  final isAccent = row == 1 && col == 1;
                                  final isDim = (row + col).isOdd;
                                  return Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: isAccent
                                          ? c.accent
                                          : isDim
                                              ? const Color(0x45FFFFFF)
                                              : const Color(0xFFF5F3EE),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  );
                                }),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'LAZY GAMES',
                          style: displayStyle(context, fontSize: 44, letterSpacing: 0.3),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tabletop & puzzle arcade',
                          style: bodyStyle(context, color: c.mutedText),
                        ),
                        const SizedBox(height: 36),
                        AppProgressBar(
                          value: progress,
                          label: statusText,
                          showPercent: true,
                          color: progress >= 1.0 ? c.success : c.accent,
                          height: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
