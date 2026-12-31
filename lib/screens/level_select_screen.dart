import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/screens/home_screen.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/game_visual.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/quest_progress_bar.dart';
import 'package:lazy_games/widgets/quest_ui/quest_stars.dart';
import 'package:provider/provider.dart';

/// Carved wooden 15-stage Level Select board inspired by References 4 & 5.
class LevelSelectScreen extends StatelessWidget {
  final GameInfo game;

  const LevelSelectScreen({super.key, required this.game});

  void _launchStage(BuildContext context, int level) {
    final config = GameLevelConfig.forLevel(level);
    Navigator.of(context).pushNamed(
      game.route,
      arguments: {
        'network': false,
        'isSolo': true,
        'level': config.level,
        'difficulty': config.difficulty,
        'parMoves': config.parMoves,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();
    final record = progress.recordFor(game.id);
    final skin = progress.activeSkin;
    final cover = gameCoverColor(game.id);
    final nextStage = record.unlockedLevel.clamp(1, GameLevelConfig.totalLevels);
    final width = MediaQuery.sizeOf(context).width;
    final crossAxis = width >= 620 ? 5 : 3;

    return Scaffold(
      body: Stack(
        children: [
          const DiamondPatternBackground(),
          SafeArea(
            child: Column(
              children: [
                // Top wooden navigation bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Row(
                        children: [
                          QuestIconButton(
                            icon: Icons.arrow_back_rounded,
                            style: QuestButtonStyle.parchment,
                            size: 42,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: RibbonBanner(
                              text: game.title,
                              color: cover,
                              shadowColor: Color.lerp(cover, const Color(0xFF000000), 0.42)!,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: QuestColors.wellInner,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: QuestColors.woodOutline,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: QuestColors.starLit,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${record.totalStars}/${record.maxStars}',
                                  style: monoStyle(
                                    context,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: QuestColors.parchmentLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Scrollable wooden stage board
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Compact preview + star progress bar
                            WoodPanel(
                              outerColor: skin.frameOuter,
                              innerColor: skin.frameInner,
                              wellColor: skin.boardWell,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  GameVisual(
                                    gameId: game.id,
                                    size: 58,
                                    onPoster: true,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          game.description,
                                          style: bodyStyle(
                                            context,
                                            fontSize: 12.5,
                                            color: QuestColors.parchmentLight,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        QuestProgressBar(
                                          value: record.totalStars / record.maxStars,
                                          label: 'Campaign Stars',
                                          trailingText:
                                              '${record.totalStars}/${record.maxStars}',
                                          height: 14,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 15-Stage wooden level grid
                            WoodPanel(
                              outerColor: skin.frameOuter,
                              innerColor: skin.frameInner,
                              wellColor: skin.boardWell,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  Text(
                                    'LEVEL SELECTION',
                                    style: displayStyle(
                                      context,
                                      fontSize: 22,
                                      color: QuestColors.parchmentLight,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxis,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 0.90,
                                    ),
                                    itemCount: GameLevelConfig.totalLevels,
                                    itemBuilder: (context, idx) {
                                      final lvl = idx + 1;
                                      final cfg = GameLevelConfig.forLevel(lvl);
                                      final unlocked = lvl <= record.unlockedLevel;
                                      return LevelBadgeTile(
                                        level: lvl,
                                        stars: record.starsForLevel(lvl),
                                        unlocked: unlocked,
                                        isCurrent: lvl == record.unlockedLevel,
                                        difficulty: cfg.difficulty,
                                        onTap: () => _launchStage(context, lvl),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Sticky bottom Play button
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: QuestButton(
                        label: 'Play Stage ${nextStage.toString().padLeft(2, '0')}',
                        icon: Icons.play_arrow_rounded,
                        style: QuestButtonStyle.green,
                        height: 52,
                        fontSize: 24,
                        onPressed: () => _launchStage(context, nextStage),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
