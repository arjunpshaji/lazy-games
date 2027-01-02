import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/models/player_avatar.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';

void main() {
  group('GameLevelConfig progression curve', () {
    test('clamps out-of-range levels and maps difficulties cleanly', () {
      final low = GameLevelConfig.forLevel(0);
      final mid = GameLevelConfig.forLevel(7);
      final high = GameLevelConfig.forLevel(99);

      expect(low.level, 1);
      expect(low.difficulty, 'Easy');
      expect(low.label, 'Stage 01');

      expect(mid.level, 7);
      expect(mid.difficulty, 'Medium');
      expect(mid.baseXp, greaterThan(low.baseXp));

      expect(high.level, GameLevelConfig.totalLevels);
      expect(high.difficulty, 'Hard');
      expect(high.baseCoins, greaterThan(mid.baseCoins));
    });
  });

  group('GameProgressRecord serialization', () {
    test('round-trips JSON cleanly and aggregates stars', () {
      const rec = GameProgressRecord(
        unlockedLevel: 4,
        levelStars: {1: 3, 2: 2, 3: 1},
        bestScore: 1450,
        wins: 3,
        plays: 5,
      );

      final decoded = GameProgressRecord.fromJson(rec.toJson());
      expect(decoded.unlockedLevel, 4);
      expect(decoded.starsForLevel(1), 3);
      expect(decoded.starsForLevel(2), 2);
      expect(decoded.starsForLevel(3), 1);
      expect(decoded.starsForLevel(15), 0);
      expect(decoded.totalStars, 6);
      expect(decoded.maxStars, 45);
      expect(decoded.bestScore, 1450);
      expect(decoded.wins, 3);
      expect(decoded.plays, 5);
    });
  });

  group('PlayerAvatar lookup', () {
    test('returns matching avatar or safely falls back to default', () {
      expect(kPlayerAvatars.length, 12);
      expect(avatarById('plum_mage').name, 'Plum Mage');
      expect(avatarById('non_existent').id, kPlayerAvatars.first.id);
      expect(avatarById(null).id, kPlayerAvatars.first.id);
    });
  });

  group('PlayerProgressProvider unit behavior', () {
    test('updateProfile trims whitespace, clamps to 20 chars, ignores blank', () async {
      final p = PlayerProgressProvider.seeded(username: 'Hero');
      await p.updateProfile(
        username: '   SuperLongPlayerName12345   ',
        avatarId: 'emerald_sage',
      );
      expect(p.username, 'SuperLongPlayerName1');
      expect(p.username.length, 20);
      expect(p.avatarId, 'emerald_sage');

      await p.updateProfile(username: '   ', avatarId: 'brass_fox');
      expect(p.username, 'SuperLongPlayerName1');
      expect(p.avatarId, 'brass_fox');
    });

    test('recordWin never downgrades existing stars and only pays star delta', () {
      final p = PlayerProgressProvider.seeded(coins: 100);
      final first = p.recordWin(gameId: 'sudoku', level: 1, stars: 3, score: 900);
      expect(first.newStarsBonusCoins, 30);
      expect(p.recordFor('sudoku').unlockedLevel, 2);

      final coinsAfterFirst = p.coins;
      final replay = p.recordWin(gameId: 'sudoku', level: 1, stars: 2, score: 400);
      expect(replay.newStarsBonusCoins, 0);
      expect(p.recordFor('sudoku').starsForLevel(1), 3);
      expect(p.recordFor('sudoku').bestScore, 900);
      expect(p.coins, coinsAfterFirst + replay.coinsEarned);
    });

    test('recordCompletion grants smaller rewards for draws vs losses', () {
      final p = PlayerProgressProvider.seeded(coins: 50, totalXp: 0);
      final loss = p.recordCompletion(gameId: '2048', score: 200, isDraw: false);
      expect(loss.xpEarned, 15);
      expect(loss.coinsEarned, 10);

      final draw = p.recordCompletion(
        gameId: 'tic_tac_toe',
        score: 0,
        isDraw: true,
        isMultiplayer: true,
      );
      expect(draw.xpEarned, 25);
      expect(draw.coinsEarned, 15);
      expect(draw.newlyUnlocked.any((a) => a.id == 'multiplayer_champ'), isTrue);
    });

    test('power-up consumption guards against going negative', () {
      final p = PlayerProgressProvider.seeded(hints: 1, undos: 0, skips: 1);
      expect(p.consumeHint(), isTrue);
      expect(p.consumeHint(), isFalse);
      expect(p.hints, 0);

      expect(p.consumeUndo(), isFalse);
      expect(p.undos, 0);

      expect(p.consumeSkip(), isTrue);
      expect(p.consumeSkip(), isFalse);
      expect(p.skips, 0);
    });

    test('buyPowerUp and buyOrEquipSkin enforce coin balance and equip owned skins', () {
      final p = PlayerProgressProvider.seeded(coins: 120);
      final emerald = kBoardSkins[1]; // 120 coins
      final royal = kBoardSkins[3]; // 240 coins

      expect(p.buyOrEquipSkin(royal), isFalse);
      expect(p.activeSkinId, 'walnut');

      expect(p.buyOrEquipSkin(emerald), isTrue);
      expect(p.activeSkinId, 'emerald_felt');
      // 120 - 120 + 50 skin_collector achievement reward = 50
      expect(p.coins, 50);

      // Re-equipping classic walnut should cost nothing
      expect(p.buyOrEquipSkin(kBoardSkins.first), isTrue);
      expect(p.activeSkinId, 'walnut');
      expect(p.coins, 50);

      // Still cannot buy skip pack (70 coins)
      expect(p.buyPowerUp(kShopPowerUps[2]), isFalse);
      expect(p.coins, 50);
    });

    test('XP curve is strictly increasing and level-up grants bonuses', () {
      int prev = -1;
      for (int lvl = 1; lvl <= 10; lvl++) {
        final req = PlayerProgressProvider.xpRequiredForLevel(lvl);
        expect(req, greaterThan(prev));
        prev = req;
      }

      final p = PlayerProgressProvider.seeded(totalXp: 90, hints: 2, undos: 2);
      final receipt = p.recordWin(gameId: 'zip', level: 1, stars: 1);
      expect(receipt.leveledUp, isTrue);
      expect(p.playerLevel, 2);
      expect(p.hints, 3);
      expect(p.undos, 3);
    });

    test('resetAllProgress restores starter inventory and clears stats', () async {
      final p = PlayerProgressProvider.seeded(totalXp: 300, coins: 900, hints: 9);
      p.recordWin(gameId: 'sudoku', level: 1, stars: 3);
      p.buyOrEquipSkin(kBoardSkins[1]);
      expect(p.totalWins, 1);

      await p.resetAllProgress();
      expect(p.totalXp, 0);
      expect(p.coins, 100);
      expect(p.hints, 3);
      expect(p.undos, 3);
      expect(p.skips, 1);
      expect(p.totalWins, 0);
      expect(p.totalStarsEarned, 0);
      expect(p.activeSkinId, 'walnut');
      expect(p.ownedSkins, {'walnut'});
      expect(p.unlockedAchievements, isEmpty);
    });
  });

  group('AudioService safety', () {
    test('playback calls safely no-op before init (no LateInitializationError)', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await AudioService.instance.gameMove();
      await AudioService.instance.wordFound();
      await AudioService.instance.cardFlip();
      await AudioService.instance.tileSlide();
      await AudioService.instance.draw();
    });
  });
}
