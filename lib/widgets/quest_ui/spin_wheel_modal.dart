import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:provider/provider.dart';

/// Interactive 8-wedge Daily Spin Wheel modal inspired by Reference 6.
class SpinWheelModal extends StatefulWidget {
  const SpinWheelModal({super.key});

  @override
  State<SpinWheelModal> createState() => _SpinWheelModalState();
}

class _SpinWheelModalState extends State<SpinWheelModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Animation<double>? _rotation;
  bool _spinning = false;
  SpinPrize? _wonPrize;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spin(PlayerProgressProvider progress) {
    if (_spinning || !progress.canSpinToday) return;
    final targetIdx = math.Random().nextInt(kDailySpinPrizes.length);
    const slice = (2 * math.pi) / 8;
    // Land target wedge cleanly under top pointer (-pi/2)
    final targetAngle = (2 * math.pi * 5) + ((8 - targetIdx) * slice - slice / 2);

    setState(() {
      _spinning = true;
      _wonPrize = null;
      _rotation = Tween<double>(begin: 0, end: targetAngle).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
    });

    AudioService.instance.buttonTap();
    _controller.forward(from: 0).then((_) {
      if (!mounted) return;
      final prize = progress.claimDailySpin(forcedIndex: targetIdx);
      AudioService.instance.wordFound();
      setState(() {
        _spinning = false;
        _wonPrize = prize;
      });
    });
  }

  String _describePrize(SpinPrize p) {
    switch (p.kind) {
      case SpinPrizeKind.coins:
        return '+${p.amount} Coins';
      case SpinPrizeKind.xp:
        return '+${p.amount} XP';
      case SpinPrizeKind.hints:
        return '+${p.amount} Hint${p.amount > 1 ? 's' : ''}';
      case SpinPrizeKind.undos:
        return '+${p.amount} Undo${p.amount > 1 ? 's' : ''}';
      case SpinPrizeKind.skips:
        return '+${p.amount} Skip${p.amount > 1 ? 's' : ''}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();
    final angle = _rotation?.value ?? 0.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: WoodPanel(
                padding: const EdgeInsets.fromLTRB(18, 30, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Wheel + Top Pointer
                    SizedBox(
                      width: 248,
                      height: 256,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            bottom: 2,
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (_, _) => Transform.rotate(
                                angle: _rotation?.value ?? angle,
                                child: const SizedBox(
                                  width: 236,
                                  height: 236,
                                  child: CustomPaint(
                                    painter: _SpinWheelPainter(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Center hub coin cap
                          Positioned(
                            bottom: 92,
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    QuestColors.btnGoldLight,
                                    QuestColors.btnGold,
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: QuestColors.woodOutline,
                                  width: 3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'SPIN',
                                style: displayStyle(
                                  context,
                                  fontSize: 16,
                                  color: QuestColors.parchmentInk,
                                ),
                              ),
                            ),
                          ),
                          // Top pointer arrow
                          Positioned(
                            top: 0,
                            child: CustomPaint(
                              size: const Size(28, 24),
                              painter: _PointerPainter(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_wonPrize != null) ...[
                      ParchmentCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_wonPrize!.icon, color: _wonPrize!.wedgeColor, size: 22),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'YOU WON ${_describePrize(_wonPrize!).toUpperCase()}!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: displayStyle(
                                  context,
                                  fontSize: 22,
                                  color: QuestColors.parchmentInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else if (!progress.canSpinToday && !_spinning) ...[
                      Text(
                        'Already spun today — come back tomorrow!',
                        textAlign: TextAlign.center,
                        style: bodyStyle(
                          context,
                          fontSize: 13,
                          color: QuestColors.parchmentLight,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (progress.canSpinToday || _spinning)
                      QuestButton(
                        label: _spinning ? 'Spinning...' : 'Spin free!',
                        icon: Icons.casino_rounded,
                        style: QuestButtonStyle.gold,
                        onPressed: _spinning ? null : () => _spin(progress),
                      )
                    else
                      QuestButton(
                        label: 'Close',
                        style: QuestButtonStyle.blue,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                  ],
                ),
              ),
            ),
            const RibbonBanner(
              text: 'DAILY SPIN',
              color: QuestColors.btnPurple,
              shadowColor: QuestColors.btnPurpleLip,
              fontSize: 24,
            ),
            Positioned(
              right: -4,
              top: 6,
              child: QuestIconButton(
                icon: Icons.close_rounded,
                style: QuestButtonStyle.red,
                size: 36,
                onPressed: _spinning ? null : () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpinWheelPainter extends CustomPainter {
  const _SpinWheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const count = 8;
    const sweep = (2 * math.pi) / count;

    // Outer wooden rim
    canvas.drawCircle(
      center,
      radius + 5,
      Paint()..color = QuestColors.woodOutline,
    );
    canvas.drawCircle(
      center,
      radius + 2,
      Paint()..color = QuestColors.woodHighlight,
    );

    for (int i = 0; i < count; i++) {
      final prize = kDailySpinPrizes[i];
      final start = -math.pi / 2 + i * sweep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 2),
        start,
        sweep,
        true,
        Paint()..color = prize.wedgeColor,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 2),
        start,
        sweep,
        true,
        Paint()
          ..color = QuestColors.woodOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Draw crisp label radially
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(start + sweep / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: prize.label,
          style: const TextStyle(
            fontFamily: 'SofiaSansExtraCondensed',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFFFFFFFF),
            shadows: [
              Shadow(color: Color(0xAA211008), offset: Offset(0, 1.5)),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(radius * 0.56 - tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Brass rim studs
    for (int i = 0; i < count; i++) {
      final a = -math.pi / 2 + i * sweep;
      final pt = Offset(
        center.dx + math.cos(a) * (radius + 1),
        center.dy + math.sin(a) * (radius + 1),
      );
      canvas.drawCircle(pt, 3.2, Paint()..color = QuestColors.starLit);
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter old) => false;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = QuestColors.ribbonRed);
    canvas.drawPath(
      path,
      Paint()
        ..color = QuestColors.woodOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) => false;
}
