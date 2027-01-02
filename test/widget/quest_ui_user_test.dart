import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/codex_book_modal.dart';
import 'package:lazy_games/widgets/quest_ui/player_hud_bar.dart';
import 'package:lazy_games/widgets/quest_ui/profile_account_modal.dart';
import 'package:lazy_games/widgets/quest_ui/settings_scroll_modal.dart';
import 'package:lazy_games/widgets/quest_ui/shop_modal.dart';
import 'package:lazy_games/widgets/quest_ui/spin_wheel_modal.dart';
import 'package:provider/provider.dart';
import '../helpers/test_fonts.dart';

Widget _wrapWithProviders(
  Widget child, {
  required PlayerProgressProvider progress,
  ThemeController? themeController,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<PlayerProgressProvider>.value(value: progress),
      if (themeController != null)
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
    ],
    child: MaterialApp(
      theme: AppTheme.theme,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('PlayerHudBar renders full-width XP track and responds to taps', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    var profileTaps = 0;
    var spinTaps = 0;
    var settingsTaps = 0;
    var coinTaps = 0;

    final progress = PlayerProgressProvider.seeded(
      username: 'Aria',
      totalXp: 40,
      coins: 250,
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        PlayerHudBar(
          onTapProfile: () => profileTaps++,
          onTapSpin: () => spinTaps++,
          onTapSettings: () => settingsTaps++,
          onTapCoins: () => coinTaps++,
        ),
        progress: progress,
      ),
    );

    expect(find.text('Aria'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);

    // XP track should not collapse to a dot on compact phone screens
    final trackFinder = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.constraints?.maxHeight == 9.0 &&
          w.constraints?.minWidth == double.infinity,
    );
    expect(trackFinder, findsOneWidget);

    await tester.tap(find.text('Aria'));
    await tester.tap(find.text('250'));
    await tester.tap(find.byTooltip('Daily Spin'));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();

    expect(profileTaps, 1);
    expect(coinTaps, 1);
    expect(spinTaps, 1);
    expect(settingsTaps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileAccountModal supports profile edits, avatar switch & email validation', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    final progress = PlayerProgressProvider.seeded(username: 'Adventurer');

    await tester.pumpWidget(
      _wrapWithProviders(
        const ProfileAccountModal(),
        progress: progress,
      ),
    );

    // Shortened mobile tab labels fit without truncation
    expect(find.text('PROFILE'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);

    // Switch to Account tab and validate email/password errors
    await tester.tap(find.text('ACCOUNT'));
    await tester.pumpAndSettle();
    expect(find.text('SIGN IN WITH GOOGLE'), findsOneWidget);
    expect(find.text('GOOGLE PLAY GAMES'), findsOneWidget);

    await tester.tap(find.text('SIGN IN'));
    await tester.pump();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'aria@example.com');
    await tester.enterText(find.byType(TextField).last, '123');
    await tester.tap(find.text('SIGN IN'));
    await tester.pump();
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

    // Toggle Sign Up / Sign In copy
    await tester.tap(find.text('New player? Sign up'));
    await tester.pump();
    expect(find.text('CREATE ACCOUNT'), findsOneWidget);

    // Switch back to Profile tab, edit name & select avatar
    await tester.tap(find.text('PROFILE'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aria Quest');
    await tester.tap(find.byTooltip('Plum Mage'));
    await tester.pump();
    expect(find.text('PLUM MAGE'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('ShopModal buys power-up and updates inventory counts', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    final progress = PlayerProgressProvider.seeded(coins: 200, hints: 2);

    await tester.pumpWidget(
      _wrapWithProviders(const ShopModal(), progress: progress),
    );

    expect(find.text('SHOP STALL'), findsOneWidget);
    expect(find.text('Hint Pack'), findsOneWidget);
    expect(find.text('Emerald Felt'), findsOneWidget);

    await tester.tap(find.text('60'));
    await tester.pumpAndSettle();

    expect(progress.coins, 140);
    expect(progress.hints, 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CodexBookModal switches between Trophies, Rankings, and Stats', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    final progress = PlayerProgressProvider.seeded(
      username: 'Aria',
      totalXp: 150,
      coins: 120,
    );

    await tester.pumpWidget(
      _wrapWithProviders(const CodexBookModal(), progress: progress),
    );

    expect(find.text('First Victory'), findsOneWidget);

    await tester.tap(find.text('STATS'));
    await tester.pumpAndSettle();
    expect(find.text('Aria'), findsOneWidget);
    expect(find.text('150 XP'), findsOneWidget);

    await tester.tap(find.text('RANKINGS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Aria (You)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SpinWheelModal runs spin animation and awards daily prize once', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    final progress = PlayerProgressProvider.seeded(coins: 50);

    await tester.pumpWidget(
      _wrapWithProviders(const SpinWheelModal(), progress: progress),
    );

    expect(find.text('SPIN FREE!'), findsOneWidget);
    await tester.tap(find.text('SPIN FREE!'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('SPINNING...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3600));
    expect(progress.canSpinToday, isFalse);
    expect(find.textContaining('YOU WON'), findsOneWidget);
    expect(find.text('CLOSE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsScrollModal toggles dark mode & opens reset confirmation', (
    WidgetTester tester,
  ) async {
    setPhoneSize(tester);
    final progress = PlayerProgressProvider.seeded(coins: 222);
    final themeCtrl = ThemeController();

    await tester.pumpWidget(
      _wrapWithProviders(
        const SettingsScrollModal(),
        progress: progress,
        themeController: themeCtrl,
      ),
    );

    expect(themeCtrl.isDark, isTrue);
    await tester.tap(find.text('RESET'));
    await tester.pumpAndSettle();
    expect(find.text('RESET DATA?'), findsOneWidget);
    await tester.tap(find.text('NO'));
    await tester.pumpAndSettle();
    expect(progress.coins, 222);
    expect(tester.takeException(), isNull);
  });
}
