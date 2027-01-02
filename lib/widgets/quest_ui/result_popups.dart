import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/quest_stars.dart';

/// Parchment & ribbon `WON!` / `LEVEL COMPLETE!` victory popup (Refs 2, 3, 4, 5, 6).
class LevelCompletePopup extends StatelessWidget {
  final String title;
  final String subtitle;
  final RewardReceipt receipt;
  final int? level;
  final VoidCallback? onReplay;
  final VoidCallback? onNextLevel;
  final VoidCallback? onLevels;
  final VoidCallback? onHome;
  final bool isOnlineOrNetworkGuest;

  const LevelCompletePopup({
    super.key,
    this.title = 'WON!',
    required this.subtitle,
    required this.receipt,
    this.level,
    this.onReplay,
    this.onNextLevel,
    this.onLevels,
    this.onHome,
    this.isOnlineOrNetworkGuest = false,
  });

  @override
  Widget build(BuildContext context) {
    final bannerText = level != null ? 'STAGE ${level.toString().padLeft(2, '0')} CLEAR' : title;

    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(
          child: ColoredBox(color: Color(0xCC071214)),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated 3 golden stars crowning the parchment plaque
                    StarRatingRow(
                      stars: receipt.starsEarned,
                      size: 44,
                      centerElevated: true,
                      animate: true,
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: ParchmentCard(
                            padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  style: bodyStyle(
                                    context,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: QuestColors.parchmentMuted,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Score box
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: QuestColors.wellSurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: QuestColors.woodOutline,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'SCORE',
                                        style: displayStyle(
                                          context,
                                          fontSize: 20,
                                          color: QuestColors.parchmentEdge,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${receipt.score}',
                                        style: displayStyle(
                                          context,
                                          fontSize: 30,
                                          color: QuestColors.starLit,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Rewards row (+Coins / +XP)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _RewardChip(
                                      icon: Icons.monetization_on_rounded,
                                      color: QuestColors.starLit,
                                      label: '+${receipt.totalCoins}',
                                    ),
                                    const SizedBox(width: 10),
                                    _RewardChip(
                                      icon: Icons.bolt_rounded,
                                      color: QuestColors.btnPurpleLight,
                                      label: '+${receipt.xpEarned} XP',
                                    ),
                                  ],
                                ),

                                if (receipt.leveledUp) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: QuestColors.btnPurple,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: QuestColors.woodOutline,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      'LEVEL UP! LVL ${receipt.newLevel} · +100 COINS · +1 HINT',
                                      textAlign: TextAlign.center,
                                      style: monoStyle(
                                        context,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFFFFFFF),
                                      ),
                                    ),
                                  ),
                                ],

                                if (receipt.newlyUnlocked.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x3374B133),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: QuestColors.btnGreenLip,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      'TROPHY: ${receipt.newlyUnlocked.first.title.toUpperCase()} (+${receipt.newlyUnlocked.first.rewardCoins})',
                                      textAlign: TextAlign.center,
                                      style: monoStyle(
                                        context,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: QuestColors.parchmentInk,
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 18),

                                // Chunky action icon row (Replay / Next / Levels) matching Refs 2 & 5
                                if (!isOnlineOrNetworkGuest) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (onReplay != null) ...[
                                        QuestIconButton(
                                          icon: Icons.replay_rounded,
                                          style: QuestButtonStyle.gold,
                                          size: 52,
                                          tooltip: 'Replay',
                                          onPressed: onReplay,
                                        ),
                                        const SizedBox(width: 12),
                                      ],
                                      if (onNextLevel != null) ...[
                                        QuestIconButton(
                                          icon: Icons.arrow_forward_rounded,
                                          style: QuestButtonStyle.green,
                                          size: 56,
                                          tooltip: 'Next Stage',
                                          onPressed: onNextLevel,
                                        ),
                                        const SizedBox(width: 12),
                                      ],
                                      QuestIconButton(
                                        icon: onLevels != null
                                            ? Icons.grid_view_rounded
                                            : Icons.home_rounded,
                                        style: QuestButtonStyle.blue,
                                        size: 52,
                                        tooltip: onLevels != null ? 'Levels' : 'Home',
                                        onPressed: onLevels ?? onHome ?? () => Navigator.of(context).pop(),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  Text(
                                    'Waiting for host to restart...',
                                    textAlign: TextAlign.center,
                                    style: bodyStyle(
                                      context,
                                      fontSize: 12.5,
                                      color: QuestColors.parchmentMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  QuestButton(
                                    label: 'Back to hub',
                                    style: QuestButtonStyle.blue,
                                    onPressed: onHome ?? () => Navigator.of(context).pop(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        // Ribbon banner straddling the top edge
                        RibbonBanner(
                          text: bannerText,
                          color: QuestColors.btnGreen,
                          shadowColor: QuestColors.btnGreenLip,
                          fontSize: 28,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Crimson-ribbon `GAME OVER!` / Retry popup (Refs 3 & 6).
class GameOverPopup extends StatelessWidget {
  final int score;
  final RewardReceipt receipt;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const GameOverPopup({
    super.key,
    required this.score,
    required this.receipt,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xCC071214))),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: ParchmentCard(
                        padding: const EdgeInsets.fromLTRB(22, 38, 22, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Almost there! Give it another shot.',
                              textAlign: TextAlign.center,
                              style: bodyStyle(
                                context,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: QuestColors.parchmentMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: QuestColors.wellSurface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: QuestColors.woodOutline, width: 2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'SCORE  $score',
                                style: displayStyle(
                                  context,
                                  fontSize: 28,
                                  color: QuestColors.starLit,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _RewardChip(
                                  icon: Icons.monetization_on_rounded,
                                  color: QuestColors.starLit,
                                  label: '+${receipt.totalCoins}',
                                ),
                                const SizedBox(width: 10),
                                _RewardChip(
                                  icon: Icons.bolt_rounded,
                                  color: QuestColors.btnPurpleLight,
                                  label: '+${receipt.xpEarned} XP',
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            QuestButton(
                              label: 'Try again',
                              icon: Icons.replay_rounded,
                              style: QuestButtonStyle.gold,
                              onPressed: onRetry,
                            ),
                            const SizedBox(height: 10),
                            QuestButton(
                              label: 'Exit',
                              style: QuestButtonStyle.red,
                              height: 44,
                              onPressed: onExit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const RibbonBanner(
                      text: 'GAME OVER!',
                      color: QuestColors.ribbonRed,
                      shadowColor: QuestColors.ribbonRedDark,
                      fontSize: 28,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tactile parchment confirm dialog with chunky red `NO` / green `YES` buttons (Refs 3 & 4).
class ConfirmParchmentDialog extends StatelessWidget {
  final String title;
  final String message;
  final String noLabel;
  final String yesLabel;
  final VoidCallback onNo;
  final VoidCallback onYes;

  const ConfirmParchmentDialog({
    super.key,
    required this.title,
    required this.message,
    this.noLabel = 'No',
    this.yesLabel = 'Yes',
    required this.onNo,
    required this.onYes,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: ParchmentCard(
                padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: bodyStyle(
                        context,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: QuestColors.parchmentInk,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: QuestButton(
                            label: noLabel,
                            style: QuestButtonStyle.red,
                            height: 44,
                            onPressed: onNo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuestButton(
                            label: yesLabel,
                            style: QuestButtonStyle.green,
                            height: 44,
                            onPressed: onYes,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            RibbonBanner(text: title, fontSize: 22),
          ],
        ),
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _RewardChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x283B2316),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: QuestColors.parchmentEdge, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: displayStyle(
              context,
              fontSize: 20,
              color: QuestColors.parchmentInk,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
