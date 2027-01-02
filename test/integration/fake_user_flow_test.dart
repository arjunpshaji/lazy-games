import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/games/sudoku.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/providers/sudoku_provider.dart';
import 'package:lazy_games/screens/home_screen.dart';
import 'package:lazy_games/screens/splash_screen.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../helpers/test_fonts.dart';

/// End-to-end simulated "fake user" journey at phone viewport (412x915):
/// Splash -> Home -> Profile Setup -> Account Validation -> Daily Spin ->
/// Shop Purchase -> Codex Stats -> Sudoku Level Select -> Sudoku Stage 01.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('Complete fake user journey runs cleanly with zero exceptions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final progress = PlayerProgressProvider.seeded(
      username: 'Adventurer',
      coins: 150,
      hints: 2,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeController()),
          ChangeNotifierProvider<PlayerProgressProvider>.value(value: progress),
          ChangeNotifierProvider(create: (_) => NetworkManager()),
          ChangeNotifierProvider(create: (_) => SupabaseRoomManager()),
          ChangeNotifierProvider(create: (_) => SudokuProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.theme,
          themeMode: ThemeMode.dark,
          initialRoute: '/',
          routes: {
            '/': (_) => const SplashScreen(),
            '/home': (_) => const HomeScreen(),
            '/sudoku': (_) => const SudokuScreen(),
          },
        ),
      ),
    );

    // 1. Splash screen boots cleanly and transitions to Quest Hub
    expect(find.text('LAZY GAMES'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
    expect(find.text('Adventurer'), findsOneWidget);
    expect(find.text('FREE DAILY SPIN READY!'), findsOneWidget);

    // 2. Fake user opens Profile, renames to "Aria", selects Brass Fox, saves
    await tester.tap(find.text('Adventurer'));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER PROFILE'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Aria');
    await tester.tap(find.byTooltip('Brass Fox'));
    await tester.pump();
    await tester.tap(find.text('SAVE PROFILE'));
    await tester.pumpAndSettle();
    expect(progress.username, 'Aria');
    expect(progress.avatarId, 'brass_fox');
    expect(find.text('Aria'), findsOneWidget);

    // 3. Fake user spins the Daily Spin wheel
    await tester.tap(find.text('SPIN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SPIN FREE!'));
    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pumpAndSettle();
    expect(progress.canSpinToday, isFalse);
    await tester.tap(find.text('CLOSE'));
    await tester.pumpAndSettle();
    expect(find.text('FREE DAILY SPIN READY!'), findsNothing);

    // 4. Fake user opens Shop from bottom dock and buys Hint Pack (60 coins)
    final coinsBefore = progress.coins;
    final hintsBefore = progress.hints;
    await tester.tap(find.text('SHOP'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('60'));
    await tester.pumpAndSettle();
    expect(progress.coins, coinsBefore - 60);
    expect(progress.hints, hintsBefore + 3);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await tester.pumpAndSettle();

    // 5. Fake user opens Codex and inspects Stats tab
    await tester.tap(find.text('CODEX'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('STATS'));
    await tester.pumpAndSettle();
    expect(find.text('Aria'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await tester.pumpAndSettle();

    // 6. Fake user taps PLAY on Featured Sudoku -> Level Select -> Stage 01
    await tester.tap(find.text('PLAY').first);
    await tester.pumpAndSettle();
    expect(find.text('LEVEL SELECTION'), findsOneWidget);
    expect(find.text('PLAY STAGE 01'), findsOneWidget);

    await tester.tap(find.text('PLAY STAGE 01'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('SUDOKU'), findsOneWidget);
    expect(find.text('STAGE 01 · EASY'), findsOneWidget);

    // No uncaught Flutter layout/runtime exceptions across the entire flow
    expect(tester.takeException(), isNull);
  });
}
