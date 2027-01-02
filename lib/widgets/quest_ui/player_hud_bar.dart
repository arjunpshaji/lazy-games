import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_avatar.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:provider/provider.dart';

/// Persistent top gamified Player HUD bar:
/// Tappable Avatar Crest + Level Shield + Golden XP Meter, Coins, Streak, Spin & Settings.
class PlayerHudBar extends StatelessWidget {
  final VoidCallback onTapProfile;
  final VoidCallback onTapSpin;
  final VoidCallback onTapSettings;
  final VoidCallback onTapCoins;

  const PlayerHudBar({
    super.key,
    required this.onTapProfile,
    required this.onTapSpin,
    required this.onTapSettings,
    required this.onTapCoins,
  });

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 520;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 18,
        vertical: 9,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [QuestColors.woodBase, QuestColors.woodDark],
        ),
        border: Border(
          bottom: BorderSide(color: QuestColors.woodOutline, width: 2.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x55000000),
            offset: Offset(0, 3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              // Tappable Avatar Crest + Name + LVL + Golden XP bar
              Expanded(
                child: GestureDetector(
                  onTap: onTapProfile,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AvatarCrest(avatarId: progress.avatarId, size: 40),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: QuestColors.btnGold,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: QuestColors.woodOutline,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                '${progress.playerLevel}',
                                style: monoStyle(
                                  context,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: QuestColors.parchmentInk,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: compact ? 86 : 148),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      progress.username,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: displayStyle(
                                        context,
                                        fontSize: 16,
                                        color: QuestColors.parchmentLight,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: progress.syncStatus ==
                                              CloudSyncStatus.synced
                                          ? QuestColors.btnGreenLight
                                          : QuestColors.starLit,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: double.infinity,
                                height: 9,
                                padding: const EdgeInsets.all(1.5),
                                decoration: BoxDecoration(
                                  color: QuestColors.wellInner,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: QuestColors.woodOutline,
                                    width: 1.5,
                                  ),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor:
                                      progress.levelProgress.clamp(0.06, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          QuestColors.btnGoldLight,
                                          QuestColors.btnGold,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Coins Counter Pill (opens Shop)
              GestureDetector(
                onTap: onTapCoins,
                child: _HudPill(
                  icon: Icons.monetization_on_rounded,
                  iconColor: QuestColors.starLit,
                  value: '${progress.coins}',
                ),
              ),

              if (!compact) ...[
                const SizedBox(width: 8),
                _HudPill(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: const Color(0xFFFF7A33),
                  value: '${progress.currentStreak}d',
                ),
              ],

              const SizedBox(width: 8),

              QuestIconButton(
                icon: Icons.casino_rounded,
                style: progress.canSpinToday
                    ? QuestButtonStyle.purple
                    : QuestButtonStyle.parchment,
                size: 36,
                badgeCount: progress.canSpinToday ? 1 : null,
                tooltip: 'Daily Spin',
                onPressed: onTapSpin,
              ),
              const SizedBox(width: 4),
              QuestIconButton(
                icon: Icons.settings_rounded,
                style: QuestButtonStyle.blue,
                size: 36,
                tooltip: 'Settings',
                onPressed: onTapSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;

  const _HudPill({
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: QuestColors.wellInner,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: QuestColors.woodOutline, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 5),
          Text(
            value,
            style: monoStyle(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: QuestColors.parchmentLight,
            ),
          ),
        ],
      ),
    );
  }
}
