import 'package:flutter/material.dart';

/// Immutable campaign / level metadata shared across all solo games.
class GameLevelConfig {
  final int level; // 1..15
  final String difficulty; // 'Easy' | 'Medium' | 'Hard'
  final String label;
  final int baseXp;
  final int baseCoins;
  final int parMoves;

  const GameLevelConfig({
    required this.level,
    required this.difficulty,
    required this.label,
    required this.baseXp,
    required this.baseCoins,
    required this.parMoves,
  });

  static const int totalLevels = 15;

  /// Generates a balanced 15-level progression curve (1-5 Easy, 6-10 Medium, 11-15 Hard).
  static GameLevelConfig forLevel(int level) {
    final clamped = level.clamp(1, totalLevels);
    if (clamped <= 5) {
      return GameLevelConfig(
        level: clamped,
        difficulty: 'Easy',
        label: 'Stage ${clamped.toString().padLeft(2, '0')}',
        baseXp: 40 + (clamped - 1) * 5,
        baseCoins: 15 + (clamped - 1) * 3,
        parMoves: 24 + clamped * 4,
      );
    } else if (clamped <= 10) {
      return GameLevelConfig(
        level: clamped,
        difficulty: 'Medium',
        label: 'Stage ${clamped.toString().padLeft(2, '0')}',
        baseXp: 70 + (clamped - 6) * 6,
        baseCoins: 28 + (clamped - 6) * 4,
        parMoves: 38 + (clamped - 5) * 5,
      );
    } else {
      return GameLevelConfig(
        level: clamped,
        difficulty: 'Hard',
        label: 'Stage ${clamped.toString().padLeft(2, '0')}',
        baseXp: 100 + (clamped - 11) * 8,
        baseCoins: 42 + (clamped - 11) * 5,
        parMoves: 52 + (clamped - 10) * 6,
      );
    }
  }
}

/// Cosmetic board skin purchasable with earned in-game coins.
class BoardSkin {
  final String id;
  final String name;
  final String subtitle;
  final int cost;
  final Color frameOuter;
  final Color frameInner;
  final Color boardWell;
  final Color cellSocket;
  final Color accent;

  const BoardSkin({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.cost,
    required this.frameOuter,
    required this.frameInner,
    required this.boardWell,
    required this.cellSocket,
    required this.accent,
  });
}

const List<BoardSkin> kBoardSkins = [
  BoardSkin(
    id: 'walnut',
    name: 'Walnut Classic',
    subtitle: 'Carved warm walnut tray',
    cost: 0,
    frameOuter: Color(0xFF6A4028),
    frameInner: Color(0xFF3E2315),
    boardWell: Color(0xFF281B15),
    cellSocket: Color(0xFF1D130F),
    accent: Color(0xFFF4B328),
  ),
  BoardSkin(
    id: 'emerald_felt',
    name: 'Emerald Felt',
    subtitle: 'Classic tabletop parlor',
    cost: 120,
    frameOuter: Color(0xFF2E6B52),
    frameInner: Color(0xFF1B4535),
    boardWell: Color(0xFF16382C),
    cellSocket: Color(0xFF102A21),
    accent: Color(0xFFF4B328),
  ),
  BoardSkin(
    id: 'slate_stone',
    name: 'Slate Stone',
    subtitle: 'Chiseled dark granite',
    cost: 180,
    frameOuter: Color(0xFF526273),
    frameInner: Color(0xFF313C47),
    boardWell: Color(0xFF212931),
    cellSocket: Color(0xFF171D23),
    accent: Color(0xFF5BC0EB),
  ),
  BoardSkin(
    id: 'royal_plum',
    name: 'Royal Plum',
    subtitle: 'Velvet guild edition',
    cost: 240,
    frameOuter: Color(0xFF7B4A7E),
    frameInner: Color(0xFF4B284E),
    boardWell: Color(0xFF311B33),
    cellSocket: Color(0xFF231324),
    accent: Color(0xFFFFC533),
  ),
];

/// Power-up & cosmetic item definitions for the Shop modal.
enum ShopItemKind { hints, undos, skips, skin }

class ShopItem {
  final String id;
  final String title;
  final String subtitle;
  final int cost;
  final int amount;
  final ShopItemKind kind;
  final Color color;
  final IconData icon;
  final String? skinId;

  const ShopItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.amount,
    required this.kind,
    required this.color,
    required this.icon,
    this.skinId,
  });
}

const List<ShopItem> kShopPowerUps = [
  ShopItem(
    id: 'hint_pack',
    title: 'Hint Pack',
    subtitle: '+3 smart hints',
    cost: 60,
    amount: 3,
    kind: ShopItemKind.hints,
    color: Color(0xFF2B92CF),
    icon: Icons.lightbulb_rounded,
  ),
  ShopItem(
    id: 'undo_pack',
    title: 'Undo Pack',
    subtitle: '+3 step undos',
    cost: 50,
    amount: 3,
    kind: ShopItemKind.undos,
    color: Color(0xFF74B133),
    icon: Icons.undo_rounded,
  ),
  ShopItem(
    id: 'skip_pack',
    title: 'Skip Token',
    subtitle: '+2 fresh boards',
    cost: 70,
    amount: 2,
    kind: ShopItemKind.skips,
    color: Color(0xFFF4B328),
    icon: Icons.fast_forward_rounded,
  ),
];

/// 8-wedge Daily Spin Wheel reward definition.
enum SpinPrizeKind { coins, hints, undos, skips, xp }

class SpinPrize {
  final String label;
  final SpinPrizeKind kind;
  final int amount;
  final Color wedgeColor;
  final IconData icon;

  const SpinPrize({
    required this.label,
    required this.kind,
    required this.amount,
    required this.wedgeColor,
    required this.icon,
  });
}

const List<SpinPrize> kDailySpinPrizes = [
  SpinPrize(
    label: '50',
    kind: SpinPrizeKind.coins,
    amount: 50,
    wedgeColor: Color(0xFFF4B328),
    icon: Icons.monetization_on_rounded,
  ),
  SpinPrize(
    label: '+1',
    kind: SpinPrizeKind.hints,
    amount: 1,
    wedgeColor: Color(0xFF2B92CF),
    icon: Icons.lightbulb_rounded,
  ),
  SpinPrize(
    label: '80',
    kind: SpinPrizeKind.xp,
    amount: 80,
    wedgeColor: Color(0xFF7E4AA6),
    icon: Icons.bolt_rounded,
  ),
  SpinPrize(
    label: '100',
    kind: SpinPrizeKind.coins,
    amount: 100,
    wedgeColor: Color(0xFFE86A33),
    icon: Icons.savings_rounded,
  ),
  SpinPrize(
    label: '+2',
    kind: SpinPrizeKind.undos,
    amount: 2,
    wedgeColor: Color(0xFF74B133),
    icon: Icons.undo_rounded,
  ),
  SpinPrize(
    label: '30',
    kind: SpinPrizeKind.coins,
    amount: 30,
    wedgeColor: Color(0xFFC73D2F),
    icon: Icons.monetization_on_rounded,
  ),
  SpinPrize(
    label: '+1',
    kind: SpinPrizeKind.skips,
    amount: 1,
    wedgeColor: Color(0xFF3A8F9B),
    icon: Icons.fast_forward_rounded,
  ),
  SpinPrize(
    label: '150',
    kind: SpinPrizeKind.coins,
    amount: 150,
    wedgeColor: Color(0xFFD99416),
    icon: Icons.workspace_premium_rounded,
  ),
];

/// Trophy badge displayed in the Open-Book Codex.
class AchievementDef {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int rewardCoins;

  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.rewardCoins,
  });
}

const List<AchievementDef> kAchievements = [
  AchievementDef(
    id: 'first_win',
    title: 'First Victory',
    description: 'Clear your first game or stage',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFFF4B328),
    rewardCoins: 30,
  ),
  AchievementDef(
    id: 'three_star',
    title: 'Perfectionist',
    description: 'Earn 3 golden stars on any stage',
    icon: Icons.star_rounded,
    color: Color(0xFFFFC533),
    rewardCoins: 40,
  ),
  AchievementDef(
    id: 'five_wins',
    title: 'Rising Tactician',
    description: 'Win 5 total games across the hub',
    icon: Icons.military_tech_rounded,
    color: Color(0xFF74B133),
    rewardCoins: 60,
  ),
  AchievementDef(
    id: 'daily_spinner',
    title: 'Lucky Wheel',
    description: 'Claim your first Daily Spin prize',
    icon: Icons.casino_rounded,
    color: Color(0xFF2B92CF),
    rewardCoins: 25,
  ),
  AchievementDef(
    id: 'skin_collector',
    title: 'Craftsman',
    description: 'Unlock a custom board skin in the Shop',
    icon: Icons.palette_rounded,
    color: Color(0xFF7E4AA6),
    rewardCoins: 50,
  ),
  AchievementDef(
    id: 'streak_3',
    title: 'Three-Day Spark',
    description: 'Play 3 consecutive days in a row',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFD14034),
    rewardCoins: 75,
  ),
  AchievementDef(
    id: 'multiplayer_champ',
    title: 'Table Rival',
    description: 'Finish a multiplayer match',
    icon: Icons.people_rounded,
    color: Color(0xFF3A8F9B),
    rewardCoins: 45,
  ),
  AchievementDef(
    id: 'level_5',
    title: 'Guild Veteran',
    description: 'Reach Player Level 5',
    icon: Icons.shield_rounded,
    color: Color(0xFFE86A33),
    rewardCoins: 100,
  ),
];

/// Per-game progression snapshot stored locally.
class GameProgressRecord {
  final int unlockedLevel;
  final Map<int, int> levelStars; // level (1..15) -> stars (0..3)
  final int bestScore;
  final int wins;
  final int plays;

  const GameProgressRecord({
    this.unlockedLevel = 1,
    this.levelStars = const {},
    this.bestScore = 0,
    this.wins = 0,
    this.plays = 0,
  });

  int get totalStars =>
      levelStars.values.fold(0, (sum, value) => sum + value);

  int get maxStars => GameLevelConfig.totalLevels * 3;

  int starsForLevel(int level) => levelStars[level] ?? 0;

  GameProgressRecord copyWith({
    int? unlockedLevel,
    Map<int, int>? levelStars,
    int? bestScore,
    int? wins,
    int? plays,
  }) {
    return GameProgressRecord(
      unlockedLevel: unlockedLevel ?? this.unlockedLevel,
      levelStars: levelStars ?? this.levelStars,
      bestScore: bestScore ?? this.bestScore,
      wins: wins ?? this.wins,
      plays: plays ?? this.plays,
    );
  }

  Map<String, dynamic> toJson() => {
        'unlockedLevel': unlockedLevel,
        'levelStars': levelStars.map((k, v) => MapEntry(k.toString(), v)),
        'bestScore': bestScore,
        'wins': wins,
        'plays': plays,
      };

  factory GameProgressRecord.fromJson(Map<String, dynamic> json) {
    final rawStars = json['levelStars'] as Map<String, dynamic>? ?? {};
    return GameProgressRecord(
      unlockedLevel: (json['unlockedLevel'] as num?)?.toInt() ?? 1,
      levelStars: rawStars.map(
        (k, v) => MapEntry(int.tryParse(k) ?? 1, (v as num?)?.toInt() ?? 0),
      ),
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      plays: (json['plays'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Summary returned when a match/stage completes so popups can animate rewards.
class RewardReceipt {
  final int xpEarned;
  final int coinsEarned;
  final int starsEarned;
  final int newStarsBonusCoins;
  final int score;
  final bool leveledUp;
  final int newLevel;
  final bool nextLevelUnlocked;
  final List<AchievementDef> newlyUnlocked;

  const RewardReceipt({
    required this.xpEarned,
    required this.coinsEarned,
    required this.starsEarned,
    required this.newStarsBonusCoins,
    required this.score,
    required this.leveledUp,
    required this.newLevel,
    required this.nextLevelUnlocked,
    this.newlyUnlocked = const [],
  });

  int get totalCoins => coinsEarned + newStarsBonusCoins;
}
