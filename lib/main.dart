import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Theme & Services
import 'theme/app_theme.dart';
import 'providers/player_progress_provider.dart';
import 'services/network_manager.dart';
import 'services/audio_service.dart';
import 'services/supabase_service.dart';
import 'services/supabase_room_manager.dart';
import 'services/app_config_service.dart';
import 'services/admob_service.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';

// Games & Providers
import 'providers/tic_tac_toe_provider.dart';
import 'games/tic_tac_toe.dart';
import 'providers/sudoku_provider.dart';
import 'games/sudoku.dart';
import 'providers/game_2048_provider.dart';
import 'games/game_2048.dart';
import 'providers/memory_match_provider.dart';
import 'games/memory_match.dart';
import 'providers/connect_four_provider.dart';
import 'games/connect_four.dart';
import 'providers/minesweeper_provider.dart';
import 'games/minesweeper.dart';
import 'providers/word_search_provider.dart';
import 'games/word_search.dart';
import 'providers/sliding_puzzle_provider.dart';
import 'games/sliding_puzzle.dart';
import 'providers/checkers_provider.dart';
import 'games/checkers.dart';
import 'providers/mini_sudoku_provider.dart';
import 'games/mini_sudoku.dart';
import 'providers/zip_provider.dart';
import 'games/zip.dart';
import 'providers/tango_provider.dart';
import 'games/tango.dart';
import 'providers/patchable_provider.dart';
import 'games/patchable.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await AudioService.instance.init();
  } catch (e) {
    debugPrint('[AudioService] Init error: $e');
  }

  // Only initialize the local Supabase client before runApp so offline or slow
  // networks never stall the splash screen or trigger Android ANRs.
  await SupabaseService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => PlayerProgressProvider()),
        ChangeNotifierProvider(create: (_) => NetworkManager()),
        ChangeNotifierProvider(create: (_) => SupabaseRoomManager()),
        ChangeNotifierProvider(create: (_) => TicTacToeProvider()),
        ChangeNotifierProvider(create: (_) => SudokuProvider()),
        ChangeNotifierProvider(create: (_) => Game2048Provider()),
        ChangeNotifierProvider(create: (_) => MemoryMatchProvider()),
        ChangeNotifierProvider(create: (_) => ConnectFourProvider()),
        ChangeNotifierProvider(create: (_) => MinesweeperProvider()),
        ChangeNotifierProvider(create: (_) => WordSearchProvider()),
        ChangeNotifierProvider(create: (_) => SlidingPuzzleProvider()),
        ChangeNotifierProvider(create: (_) => CheckersProvider()),
        ChangeNotifierProvider(create: (_) => MiniSudokuProvider()),
        ChangeNotifierProvider(create: (_) => ZipProvider()),
        ChangeNotifierProvider(create: (_) => TangoProvider()),
        ChangeNotifierProvider(create: (_) => PatchableProvider()),
      ],
      child: const LazyGamesApp(),
    ),
  );

  unawaited(_warmUpBackgroundServices());
}

Future<void> _warmUpBackgroundServices() async {
  unawaited(SupabaseService.instance.warmUpSession());
  unawaited(AppConfigService.instance.fetchAndCacheConfig());
  if (!kIsWeb) {
    unawaited(AdMobService.instance.initialize());
  }
}

class LazyGamesApp extends StatelessWidget {
  const LazyGamesApp({super.key});

  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  @override
  Widget build(BuildContext context) {
    ThemeMode themeMode = ThemeMode.dark;
    try {
      themeMode = context.watch<ThemeController>().mode;
    } catch (_) {
      // Fallback for isolated widget tests pumping LazyGamesApp directly.
    }

    return MaterialApp(
      title: 'Lazy Games',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.theme,
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 380),
      themeAnimationCurve: AppTheme.calmCurve,
      initialRoute: '/',
      navigatorObservers: [routeObserver],
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/tic_tac_toe': (context) => const TicTacToeScreen(),
        '/sudoku': (context) => const SudokuScreen(),
        '/2048': (context) => const Game2048Screen(),
        '/memory_match': (context) => const MemoryMatchScreen(),
        '/connect_four': (context) => const ConnectFourScreen(),
        '/minesweeper': (context) => const MinesweeperScreen(),
        '/word_search': (context) => const WordSearchScreen(),
        '/sliding_puzzle': (context) => const SlidingPuzzleScreen(),
        '/checkers': (context) => const CheckersScreen(),
        '/mini_sudoku': (context) => const MiniSudokuScreen(),
        '/zip': (context) => const ZipScreen(),
        '/tango': (context) => const TangoScreen(),
        '/patchable': (context) => const PatchableScreen(),
      },
    );
  }
}
