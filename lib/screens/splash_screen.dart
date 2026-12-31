import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/quest_progress_bar.dart';

/// Phase 2 Splash Screen: Forest-teal diamond backdrop, carved walnut crest,
/// golden ribbon subtitle, and chunky golden loading bar.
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
    (0.32, 'Polishing game boards'),
    (0.70, 'Loading 13 games & stages'),
    (1.0, 'Ready to play!'),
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
    final (progress, statusText) = _bootSteps[_stepIndex];

    return Scaffold(
      backgroundColor: QuestColors.canvasTeal,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DiamondPatternBackground(),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Carved walnut 3x3 crest
                        WoodPanel(
                          borderRadius: 22,
                          frameWidth: 7,
                          padding: const EdgeInsets.all(14),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(3, (row) {
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: List.generate(3, (col) {
                                    final isCenter = row == 1 && col == 1;
                                    final isDim = (row + col).isOdd;
                                    return Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: isCenter
                                            ? QuestColors.starLit
                                            : isDim
                                                ? const Color(0xFF4B6C63)
                                                : QuestColors.parchmentLight,
                                        borderRadius: BorderRadius.circular(3.5),
                                        border: Border.all(
                                          color: QuestColors.woodOutline,
                                          width: 1.5,
                                        ),
                                      ),
                                    );
                                  }),
                                );
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'LAZY GAMES',
                          style: displayStyle(
                            context,
                            fontSize: 48,
                            color: QuestColors.parchmentLight,
                            letterSpacing: 0.6,
                          ).copyWith(
                            shadows: const [
                              Shadow(
                                color: QuestColors.woodOutline,
                                offset: Offset(0, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const RibbonBanner(
                          text: 'QUEST & ARCADE',
                          color: QuestColors.ribbonRed,
                          shadowColor: QuestColors.ribbonRedDark,
                          fontSize: 18,
                        ),
                        const SizedBox(height: 30),
                        QuestProgressBar(
                          value: progress,
                          label: statusText,
                          trailingText: '${(progress * 100).round()}%',
                          fillColor: progress >= 1.0
                              ? QuestColors.btnGreen
                              : QuestColors.btnGold,
                          height: 18,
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
