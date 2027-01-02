import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:provider/provider.dart';

/// Wooden Shop stall modal: spend earned Coins on Power-Ups & cosmetic Board Skins (Ref 4).
class ShopModal extends StatelessWidget {
  const ShopModal({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 640),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: WoodPanel(
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 16),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Balance + Current inventory strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: QuestColors.wellInner,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: QuestColors.woodOutline,
                            width: 2,
                          ),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceAround,
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            _StatBadge(
                              icon: Icons.monetization_on_rounded,
                              color: QuestColors.starLit,
                              label: '${progress.coins}',
                            ),
                            _StatBadge(
                              icon: Icons.lightbulb_rounded,
                              color: QuestColors.btnBlueLight,
                              label: '${progress.hints}',
                            ),
                            _StatBadge(
                              icon: Icons.undo_rounded,
                              color: QuestColors.btnGreenLight,
                              label: '${progress.undos}',
                            ),
                            _StatBadge(
                              icon: Icons.fast_forward_rounded,
                              color: QuestColors.btnGoldLight,
                              label: '${progress.skips}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'POWER-UPS',
                        style: displayStyle(
                          context,
                          fontSize: 22,
                          color: QuestColors.parchmentLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: kShopPowerUps.map((item) {
                            final canBuy = progress.coins >= item.cost;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ParchmentCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 10,
                                  ),
                                  borderRadius: 12,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: item.color,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(
                                                color: QuestColors.woodOutline,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Icon(
                                              item.icon,
                                              color: const Color(0xFFFFFFFF),
                                              size: 22,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.title,
                                            textAlign: TextAlign.center,
                                            style: displayStyle(
                                              context,
                                              fontSize: 16,
                                              color: QuestColors.parchmentInk,
                                            ),
                                          ),
                                          Text(
                                            item.subtitle,
                                            textAlign: TextAlign.center,
                                            style: bodyStyle(
                                              context,
                                              fontSize: 10,
                                              color: QuestColors.parchmentMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: QuestButton(
                                          label: '${item.cost}',
                                          icon: Icons.monetization_on_rounded,
                                          style: canBuy
                                              ? QuestButtonStyle.gold
                                              : QuestButtonStyle.parchment,
                                          height: 32,
                                          fontSize: 15,
                                          onPressed: canBuy
                                              ? () {
                                                  if (progress.buyPowerUp(item)) {
                                                    AudioService.instance.wordFound();
                                                    AppSnackBar.showSuccess(
                                                      context,
                                                      '${item.title} added!',
                                                    );
                                                  }
                                                }
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 18),
                      Text(
                        'BOARD SKINS',
                        style: displayStyle(
                          context,
                          fontSize: 22,
                          color: QuestColors.parchmentLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...kBoardSkins.map((skin) {
                        final owned = progress.ownedSkins.contains(skin.id);
                        final active = progress.activeSkinId == skin.id;
                        final canBuy = owned || progress.coins >= skin.cost;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ParchmentCard(
                            padding: const EdgeInsets.all(10),
                            borderRadius: 12,
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: skin.boardWell,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: skin.frameOuter,
                                      width: 5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: skin.accent,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        skin.name,
                                        style: displayStyle(
                                          context,
                                          fontSize: 19,
                                          color: QuestColors.parchmentInk,
                                        ),
                                      ),
                                      Text(
                                        skin.subtitle,
                                        style: bodyStyle(
                                          context,
                                          fontSize: 11.5,
                                          color: QuestColors.parchmentMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 96,
                                  child: QuestButton(
                                    label: active
                                        ? 'Equipped'
                                        : (owned ? 'Equip' : '${skin.cost}'),
                                    icon: (!owned && !active)
                                        ? Icons.monetization_on_rounded
                                        : null,
                                    style: active
                                        ? QuestButtonStyle.green
                                        : (owned
                                            ? QuestButtonStyle.blue
                                            : (canBuy
                                                ? QuestButtonStyle.gold
                                                : QuestButtonStyle.parchment)),
                                    height: 36,
                                    fontSize: 15,
                                    onPressed: (!active && canBuy)
                                        ? () {
                                            progress.buyOrEquipSkin(skin);
                                            AudioService.instance.wordFound();
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
            const RibbonBanner(
              text: 'SHOP STALL',
              color: QuestColors.ribbonRed,
              shadowColor: QuestColors.ribbonRedDark,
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
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _StatBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: monoStyle(
            context,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: QuestColors.parchmentLight,
          ),
        ),
      ],
    );
  }
}
