import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/main.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_progress_bar.dart';
import 'package:lazy_games/widgets/quest_ui/quest_stars.dart';
import 'package:lazy_games/widgets/quest_ui/result_popups.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Splash screen renders arcade crest and golden boot bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PlayerProgressProvider.seeded(),
        child: const LazyGamesApp(),
      ),
    );

    expect(find.text('LAZY GAMES'), findsOneWidget);
    expect(find.text('QUEST & ARCADE'), findsOneWidget);
    expect(find.byType(QuestProgressBar), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
  });

  testWidgets('Rounded skeleton loader and progress bar render cleanly in both polarities', (
    WidgetTester tester,
  ) async {
    for (final t in [AppTheme.theme, AppTheme.lightTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: t,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  AppProgressBar(
                    value: 0.44,
                    label: 'Cells filled',
                    trailingText: '36 / 81',
                  ),
                  SizedBox(height: 16),
                  AppBoardSkeleton(
                    crossAxisCount: 4,
                    spacing: 2,
                    showToolbar: true,
                    keypadCount: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Cells filled'), findsOneWidget);
      expect(find.text('36 / 81'), findsOneWidget);
    }
  });

  testWidgets('LevelCompletePopup and QuestButton render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: Scaffold(
          body: LevelCompletePopup(
            subtitle: 'Stage cleared with 3 stars!',
            level: 3,
            receipt: const RewardReceipt(
              xpEarned: 50,
              coinsEarned: 25,
              starsEarned: 3,
              newStarsBonusCoins: 30,
              score: 950,
              leveledUp: true,
              newLevel: 2,
              nextLevelUnlocked: true,
            ),
            onReplay: () {},
            onNextLevel: () {},
            onLevels: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('STAGE 03 CLEAR'), findsOneWidget);
    expect(find.text('950'), findsOneWidget);
    expect(find.text('+55'), findsOneWidget);
    expect(find.byType(StarRatingRow), findsOneWidget);
    expect(find.byType(QuestIconButton), findsNWidgets(3));
  });

  group('PlayerProgressProvider gamification logic', () {
    test('recordWin awards XP, coins, stars, unlocks next stage & levels up', () {
      final p = PlayerProgressProvider.seeded(totalXp: 80, coins: 100);
      expect(p.playerLevel, 1);

      final r = p.recordWin(gameId: 'sudoku', level: 1, stars: 3, score: 800);
      expect(r.xpEarned, 40);
      expect(r.leveledUp, isTrue);
      expect(p.playerLevel, 2);
      // 100 welcome + 15 base + 30 star bonus + 100 level-up + 30 first_win + 40 three_star
      expect(p.coins, 315);
      expect(p.recordFor('sudoku').unlockedLevel, 2);
      expect(p.recordFor('sudoku').starsForLevel(1), 3);
    });

    test('shop purchase deducts coins and adds power-ups / equips skin', () {
      final p = PlayerProgressProvider.seeded(coins: 200, hints: 1);
      final bought = p.buyPowerUp(kShopPowerUps.first); // Hint pack: 60 coins, +3
      expect(bought, isTrue);
      expect(p.hints, 4);
      expect(p.coins, 140);

      final skinBought = p.buyOrEquipSkin(kBoardSkins[1]); // Emerald felt: 120
      expect(skinBought, isTrue);
      expect(p.activeSkinId, 'emerald_felt');
    });

    test('daily spin grants reward once per calendar day', () {
      final p = PlayerProgressProvider.seeded(coins: 50);
      expect(p.canSpinToday, isTrue);
      final prize = p.claimDailySpin(forcedIndex: 0); // 50 coins + 25 trophy bonus
      expect(prize, isNotNull);
      expect(p.canSpinToday, isFalse);
      expect(p.claimDailySpin(), isNull);
    });
  });
}
