import 'package:flutter/material.dart';
import 'package:lazy_games/models/player_avatar.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/supabase_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:provider/provider.dart';

/// Open-Book Trophy Codex, Live Leaderboard & Stats modal.
class CodexBookModal extends StatefulWidget {
  final int initialTab; // 0 = Trophies, 1 = Leaderboard, 2 = Stats

  const CodexBookModal({super.key, this.initialTab = 0});

  @override
  State<CodexBookModal> createState() => _CodexBookModalState();
}

class _CodexBookModalState extends State<CodexBookModal> {
  late int _tab;
  List<LeaderboardEntry> _entries = [];
  bool _loadingBoard = false;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    if (_tab == 1) _fetchLeaderboard();
  }

  Future<void> _fetchLeaderboard() async {
    setState(() => _loadingBoard = true);
    try {
      final rows = await SupabaseService.instance.fetchLeaderboard(limit: 25);
      if (!mounted) return;
      setState(() {
        _entries = rows;
        _loadedOnce = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadedOnce = true);
    } finally {
      if (mounted) setState(() => _loadingBoard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<PlayerProgressProvider>();
    final unlocked = progress.unlockedAchievements;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 650),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: WoodPanel(
                outerColor: const Color(0xFF7D2E29),
                innerColor: const Color(0xFF4F1A17),
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: QuestButton(
                            label: 'Trophies',
                            style: _tab == 0
                                ? QuestButtonStyle.gold
                                : QuestButtonStyle.parchment,
                            height: 36,
                            fontSize: 15,
                            onPressed: () => setState(() => _tab = 0),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: QuestButton(
                            label: 'Rankings',
                            style: _tab == 1
                                ? QuestButtonStyle.gold
                                : QuestButtonStyle.parchment,
                            height: 36,
                            fontSize: 15,
                            onPressed: () {
                              setState(() => _tab = 1);
                              if (!_loadedOnce) _fetchLeaderboard();
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: QuestButton(
                            label: 'Stats',
                            style: _tab == 2
                                ? QuestButtonStyle.gold
                                : QuestButtonStyle.parchment,
                            height: 36,
                            fontSize: 15,
                            onPressed: () => setState(() => _tab = 2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: ParchmentCard(
                        padding: const EdgeInsets.all(14),
                        child: switch (_tab) {
                          0 => _buildTrophies(unlocked),
                          1 => _buildLeaderboard(progress),
                          _ => _buildStats(progress),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const RibbonBanner(
              text: 'GUILD CODEX',
              color: QuestColors.btnGold,
              shadowColor: QuestColors.btnGoldLip,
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

  Widget _buildTrophies(Set<String> unlocked) {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: kAchievements.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final a = kAchievements[idx];
        final done = unlocked.contains(a.id);
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: done ? const Color(0x2874B133) : const Color(0x183B2316),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: done ? QuestColors.btnGreenLip : QuestColors.parchmentEdge,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: done ? a.color : const Color(0xFF7A685B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: QuestColors.woodOutline, width: 1.5),
                ),
                child: Icon(
                  done ? a.icon : Icons.lock_rounded,
                  color: const Color(0xFFFFFFFF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: displayStyle(
                        context,
                        fontSize: 18,
                        color: QuestColors.parchmentInk,
                      ),
                    ),
                    Text(
                      a.description,
                      style: bodyStyle(
                        context,
                        fontSize: 11.5,
                        color: QuestColors.parchmentMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                done ? 'EARNED' : '+${a.rewardCoins}',
                style: monoStyle(
                  context,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: done
                      ? QuestColors.btnGreenLip
                      : QuestColors.parchmentMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeaderboard(PlayerProgressProvider progress) {
    if (_loadingBoard) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CircularProgressIndicator(color: QuestColors.btnGoldLip),
        ),
      );
    }

    final myId = SupabaseService.instance.userId;
    if (_entries.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RankRow(
            rank: 1,
            avatarId: progress.avatarId,
            username: progress.username,
            xp: progress.totalXp,
            stars: progress.totalStarsEarned,
            isMe: true,
          ),
          const SizedBox(height: 12),
          Text(
            'Win a game to appear on the live global board!',
            textAlign: TextAlign.center,
            style: bodyStyle(
              context,
              fontSize: 12,
              color: QuestColors.parchmentMuted,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: _entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final e = _entries[idx];
        return _RankRow(
          rank: idx + 1,
          avatarId: e.avatarId,
          username: e.username,
          xp: e.totalXp,
          stars: e.totalStars,
          isMe: e.userId == myId,
        );
      },
    );
  }

  Widget _buildStats(PlayerProgressProvider progress) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatsRow('Hero', progress.username),
        _StatsRow('Player Level', 'LVL ${progress.playerLevel}'),
        _StatsRow('Total XP', '${progress.totalXp} XP'),
        _StatsRow('Coins', '${progress.coins}'),
        _StatsRow('Total Wins', '${progress.totalWins}'),
        _StatsRow('Total Stars', '${progress.totalStarsEarned}'),
        _StatsRow('Best Streak', '${progress.bestStreak} days'),
        _StatsRow(
          'Skins Owned',
          '${progress.ownedSkins.length}/${kBoardSkins.length}',
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  final int rank;
  final String avatarId;
  final String username;
  final int xp;
  final int stars;
  final bool isMe;

  const _RankRow({
    required this.rank,
    required this.avatarId,
    required this.username,
    required this.xp,
    required this.stars,
    required this.isMe,
  });

  Color _rankColor() {
    if (rank == 1) return const Color(0xFFF4B328);
    if (rank == 2) return const Color(0xFFB5BDC4);
    if (rank == 3) return const Color(0xFFCD7F32);
    return QuestColors.woodBase;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? const Color(0x30F4B328) : const Color(0x163B2316),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe ? QuestColors.btnGoldLip : QuestColors.parchmentEdge,
          width: isMe ? 2 : 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _rankColor(),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: QuestColors.woodOutline, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: monoStyle(
                context,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: rank <= 3 ? QuestColors.parchmentInk : const Color(0xFFFFF4DC),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AvatarCrest(avatarId: avatarId, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '$username (You)' : username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    context,
                    fontSize: 18,
                    color: QuestColors.parchmentInk,
                  ),
                ),
                Text(
                  '★ $stars stars',
                  style: monoStyle(
                    context,
                    fontSize: 9.5,
                    color: QuestColors.parchmentMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$xp XP',
            style: displayStyle(
              context,
              fontSize: 20,
              color: QuestColors.parchmentInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatsRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x303B2316), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bodyStyle(
              context,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: QuestColors.parchmentMuted,
            ),
          ),
          Text(
            value,
            style: displayStyle(
              context,
              fontSize: 21,
              color: QuestColors.parchmentInk,
            ),
          ),
        ],
      ),
    );
  }
}
