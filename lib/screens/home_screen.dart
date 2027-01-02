import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/screens/level_select_screen.dart';
import 'package:lazy_games/screens/online_lobby_screen.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/game_visual.dart';
import 'package:lazy_games/widgets/quest_ui/codex_book_modal.dart';
import 'package:lazy_games/widgets/quest_ui/player_hud_bar.dart';
import 'package:lazy_games/widgets/quest_ui/profile_account_modal.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/settings_scroll_modal.dart';
import 'package:lazy_games/widgets/quest_ui/shop_modal.dart';
import 'package:lazy_games/widgets/quest_ui/spin_wheel_modal.dart';
import 'package:provider/provider.dart';

class GameInfo {
  final String id;
  final String title;
  final String category;
  final String description;
  final IconData icon;
  final Color color;
  final String route;
  final bool supportsSinglePlayer;
  final bool supportsMultiplayer;

  const GameInfo({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
    required this.color,
    required this.route,
    required this.supportsSinglePlayer,
    required this.supportsMultiplayer,
  });
}

enum _HubTab { play, multi, games }

/// Phase 2 Gamified Quest Hub — Carved Walnut, Parchment & Beveled Arcade UI.
/// Top Player HUD Bar (LVL/XP, Coins, Streak, Spin, Settings), Hero Quest Poster,
/// wood-framed game cards showing real earned stars & stage progress, Level Select
/// flow, Shop Stall, Trophy Codex & floating chunky bottom dock.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  _HubTab _tab = _HubTab.play;
  String _selectedCategory = 'All';
  String _query = '';
  int _heroIndex = 0;

  static const List<String> _categories = [
    'All',
    'Logic',
    'Puzzle',
    'Classic',
    'Strategy',
  ];

  static const List<GameInfo> _games = [
    GameInfo(
      id: 'tic_tac_toe',
      title: 'Tic Tac Toe',
      category: 'Classic',
      description: 'Align three marks before your opponent.',
      icon: Icons.grid_3x3_rounded,
      color: AppTheme.accent,
      route: '/tic_tac_toe',
      supportsSinglePlayer: false,
      supportsMultiplayer: true,
    ),
    GameInfo(
      id: 'sudoku',
      title: 'Sudoku',
      category: 'Logic',
      description: '9x9 grid logic — digits 1 through 9.',
      icon: Icons.grid_on_rounded,
      color: AppTheme.success,
      route: '/sudoku',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: '2048',
      title: '2048',
      category: 'Classic',
      description: 'Slide and double tiles toward 2048.',
      icon: Icons.grid_view_rounded,
      color: AppTheme.accent,
      route: '/2048',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'memory_match',
      title: 'Memory Match',
      category: 'Classic',
      description: 'Flip cards and pair matching symbols.',
      icon: Icons.style_outlined,
      color: AppTheme.info,
      route: '/memory_match',
      supportsSinglePlayer: true,
      supportsMultiplayer: true,
    ),
    GameInfo(
      id: 'connect_four',
      title: 'Connect Four',
      category: 'Strategy',
      description: 'Drop discs to link four in a line.',
      icon: Icons.view_column_rounded,
      color: AppTheme.accent,
      route: '/connect_four',
      supportsSinglePlayer: false,
      supportsMultiplayer: true,
    ),
    GameInfo(
      id: 'minesweeper',
      title: 'Minesweeper',
      category: 'Logic',
      description: 'Clear every safe cell without hitting mines.',
      icon: Icons.flag_outlined,
      color: AppTheme.danger,
      route: '/minesweeper',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'word_search',
      title: 'Word Search',
      category: 'Logic',
      description: 'Find hidden words across the letter grid.',
      icon: Icons.spellcheck_rounded,
      color: AppTheme.success,
      route: '/word_search',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'sliding_puzzle',
      title: 'Sliding Puzzle',
      category: 'Classic',
      description: 'Slide tiles back in order from 1 to 15.',
      icon: Icons.extension_outlined,
      color: AppTheme.warning,
      route: '/sliding_puzzle',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'checkers',
      title: 'Checkers',
      category: 'Strategy',
      description: 'Jump and capture across an 8x8 board.',
      icon: Icons.radio_button_checked_rounded,
      color: AppTheme.info,
      route: '/checkers',
      supportsSinglePlayer: false,
      supportsMultiplayer: true,
    ),
    GameInfo(
      id: 'mini_sudoku',
      title: 'Mini Zudoku',
      category: 'Puzzle',
      description: 'Quick 4x4 Sudoku with 2x2 boxes.',
      icon: Icons.grid_4x4_rounded,
      color: AppTheme.success,
      route: '/mini_sudoku',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'zip',
      title: 'Zip',
      category: 'Puzzle',
      description: 'Trace one continuous path through every cell.',
      icon: Icons.route_rounded,
      color: AppTheme.accent,
      route: '/zip',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'tango',
      title: 'Tango',
      category: 'Puzzle',
      description: 'Balance sun and moon — max two adjacent.',
      icon: Icons.brightness_4_outlined,
      color: AppTheme.warning,
      route: '/tango',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
    GameInfo(
      id: 'patchable',
      title: 'Patchable',
      category: 'Puzzle',
      description: 'Fit geometric pieces to fill the board.',
      icon: Icons.dashboard_outlined,
      color: AppTheme.info,
      route: '/patchable',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
  ];

  static final List<GameInfo> _heroGames = [
    _games[1], // Sudoku
    _games[12], // Patchable
    _games[2], // 2048
    _games[11], // Tango
    _games[10], // Zip
  ];

  static List<GameInfo> get _multiGames =>
      _games.where((g) => g.supportsMultiplayer).toList();
  static List<GameInfo> get _logicGames =>
      _games.where((g) => g.category == 'Logic' || g.id == 'mini_sudoku').toList();
  static List<GameInfo> get _puzzleGames =>
      _games.where((g) => g.category == 'Puzzle').toList();
  static List<GameInfo> get _classicGames =>
      _games.where((g) => g.category == 'Classic').toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GameInfo> _filteredAll() {
    final q = _query.trim().toLowerCase();
    return _games.where((g) {
      final matchesCat =
          _selectedCategory == 'All' || g.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          g.title.toLowerCase().contains(q) ||
          g.description.toLowerCase().contains(q) ||
          g.category.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  void _cycleHero(int delta) {
    setState(() {
      _heroIndex = (_heroIndex + delta + _heroGames.length) % _heroGames.length;
    });
  }

  void _openGame(GameInfo game) {
    if (game.supportsMultiplayer && !game.supportsSinglePlayer) {
      _showModeSelection(context, game);
    } else if (game.supportsSinglePlayer && game.supportsMultiplayer) {
      _showModeSelection(context, game);
    } else {
      // Solo campaign game -> open carved wooden 15-Stage Level Select!
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LevelSelectScreen(game: game)),
      );
    }
  }

  void _launchDirect(GameInfo game, {required bool isSolo}) {
    Provider.of<NetworkManager>(context, listen: false).stop();
    Navigator.of(context).pushNamed(
      game.route,
      arguments: {'network': false, 'isSolo': isSolo},
    );
  }

  void _openProfile([int tab = 0]) {
    showDialog(
      context: context,
      builder: (_) => ProfileAccountModal(initialTab: tab),
    );
  }

  void _openSpinWheel() {
    showDialog(context: context, builder: (_) => const SpinWheelModal());
  }

  void _openShop() {
    showDialog(context: context, builder: (_) => const ShopModal());
  }

  void _openCodex() {
    showDialog(context: context, builder: (_) => const CodexBookModal());
  }

  void _openSettings() {
    showDialog(context: context, builder: (_) => const SettingsScrollModal());
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final progress = context.watch<PlayerProgressProvider>();

    return Scaffold(
      body: Stack(
        children: [
          const DiamondPatternBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                PlayerHudBar(
                  onTapProfile: _openProfile,
                  onTapSpin: _openSpinWheel,
                  onTapSettings: _openSettings,
                  onTapCoins: _openShop,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: switch (_tab) {
                        _HubTab.play => _buildPlayHub(context, width, progress),
                        _HubTab.multi => _buildMultiHub(context, width),
                        _HubTab.games => _buildCatalog(context, width, progress),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Chunky Wooden Bottom Navigation Dock (Play • Multi • Games • Shop • Codex)
          Positioned(
            left: 12,
            right: 12,
            bottom: math.max(MediaQuery.paddingOf(context).bottom, 12),
            child: Center(
              child: _QuestBottomDock(
                activeTab: _tab,
                canSpin: progress.canSpinToday,
                onSelectTab: (t) {
                  HapticFeedback.selectionClick();
                  setState(() => _tab = t);
                },
                onOpenShop: _openShop,
                onOpenCodex: _openCodex,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayHub(
    BuildContext context,
    double width,
    PlayerProgressProvider progress,
  ) {
    final hero = _heroGames[_heroIndex % _heroGames.length];
    final heroRec = progress.recordFor(hero.id);
    final cols = width >= 980
        ? 4
        : width >= 680
            ? 3
            : 2;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Featured Quest Poster inside carved WoodPanel
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _QuestHeroCard(
                  game: hero,
                  record: heroRec,
                  index: _heroIndex,
                  total: _heroGames.length,
                  compact: width < 560,
                  onPlay: () => _openGame(hero),
                  onPrev: () => _cycleHero(-1),
                  onNext: () => _cycleHero(1),
                ),
              ),

              // Daily Bonus strip (Spin Wheel + Shop shortcut)
              if (progress.canSpinToday)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                  child: GestureDetector(
                    onTap: _openSpinWheel,
                    child: ParchmentCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      borderRadius: 14,
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: QuestColors.btnPurple,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: QuestColors.woodOutline,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.casino_rounded,
                              color: Color(0xFFFFFFFF),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FREE DAILY SPIN READY!',
                                  style: displayStyle(
                                    context,
                                    fontSize: 20,
                                    color: QuestColors.parchmentInk,
                                  ),
                                ),
                                Text(
                                  'Win bonus coins, hints, undos & XP',
                                  style: bodyStyle(
                                    context,
                                    fontSize: 11.5,
                                    color: QuestColors.parchmentMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          QuestButton(
                            label: 'Spin',
                            style: QuestButtonStyle.gold,
                            fullWidth: false,
                            height: 36,
                            fontSize: 16,
                            onPressed: _openSpinWheel,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Shelf 1: Play Together (Multiplayer wood posters)
              const SizedBox(height: 18),
              _QuestShelfHeader(
                title: 'PLAY TOGETHER',
                ribbonColor: QuestColors.btnBlue,
                ribbonShadow: QuestColors.btnBlueLip,
                actionLabel: 'All vs',
                onAction: () => setState(() => _tab = _HubTab.multi),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 142,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _multiGames.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, idx) {
                    final g = _multiGames[idx];
                    return _WideVersusCard(
                      game: g,
                      onTap: () => _openGame(g),
                    );
                  },
                ),
              ),

              // Shelf 2: Logic & Grids
              const SizedBox(height: 24),
              _QuestShelfHeader(
                title: 'LOGIC & GRIDS',
                ribbonColor: QuestColors.btnGreen,
                ribbonShadow: QuestColors.btnGreenLip,
                actionLabel: 'Filter',
                onAction: () => setState(() {
                  _selectedCategory = 'Logic';
                  _tab = _HubTab.games;
                }),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuestTileGrid(
                  games: _logicGames,
                  progress: progress,
                  crossAxisCount: cols,
                  onTap: _openGame,
                ),
              ),

              // Shelf 3: Quick Puzzles
              const SizedBox(height: 24),
              _QuestShelfHeader(
                title: 'QUICK PUZZLES',
                ribbonColor: QuestColors.btnPurple,
                ribbonShadow: QuestColors.btnPurpleLip,
                actionLabel: 'Filter',
                onAction: () => setState(() {
                  _selectedCategory = 'Puzzle';
                  _tab = _HubTab.games;
                }),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuestTileGrid(
                  games: _puzzleGames,
                  progress: progress,
                  crossAxisCount: cols,
                  onTap: _openGame,
                ),
              ),

              // Shelf 4: Arcade Classics
              const SizedBox(height: 24),
              _QuestShelfHeader(
                title: 'CLASSICS',
                ribbonColor: QuestColors.ribbonRed,
                ribbonShadow: QuestColors.ribbonRedDark,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _QuestTileGrid(
                  games: _classicGames,
                  progress: progress,
                  crossAxisCount: cols,
                  onTap: _openGame,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultiHub(BuildContext context, double width) {
    final twoCol = width >= 760;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: RibbonBanner(
                  text: 'MULTIPLAYER ARENA',
                  color: QuestColors.btnBlue,
                  shadowColor: QuestColors.btnBlueLip,
                  fontSize: 26,
                  leadingIcon: Icons.people_rounded,
                ),
              ),
              const SizedBox(height: 18),
              if (twoCol)
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: _multiGames.map((g) {
                    return SizedBox(
                      width: (math.min(width, 1052) - 46) / 2,
                      child: _VersusLaunchWoodCard(
                        game: g,
                        onPassAndPlay: () => _launchDirect(g, isSolo: false),
                        onWifi: () => _showNetworkLobby(context, g),
                        onOnline: () => _showOnlineLobby(context, g),
                        onSolo: g.supportsSinglePlayer
                            ? () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => LevelSelectScreen(game: g),
                                  ),
                                )
                            : null,
                      ),
                    );
                  }).toList(),
                )
              else
                Column(
                  children: _multiGames.map((g) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _VersusLaunchWoodCard(
                        game: g,
                        onPassAndPlay: () => _launchDirect(g, isSolo: false),
                        onWifi: () => _showNetworkLobby(context, g),
                        onOnline: () => _showOnlineLobby(context, g),
                        onSolo: g.supportsSinglePlayer
                            ? () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => LevelSelectScreen(game: g),
                                  ),
                                )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatalog(
    BuildContext context,
    double width,
    PlayerProgressProvider progress,
  ) {
    final filtered = _filteredAll();
    final cols = width >= 980
        ? 4
        : width >= 680
            ? 3
            : 2;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: RibbonBanner(
                  text: 'ALL 13 GAMES',
                  color: QuestColors.btnGold,
                  shadowColor: QuestColors.btnGoldLip,
                  fontSize: 26,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: bodyStyle(
                  context,
                  fontWeight: FontWeight.w600,
                  color: QuestColors.parchmentLight,
                ),
                decoration: InputDecoration(
                  hintText: 'Search games...',
                  fillColor: QuestColors.wellInner,
                  hintStyle: bodyStyle(
                    context,
                    color: const Color(0x99F5DEB2),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: QuestColors.parchmentEdge,
                    size: 20,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: QuestColors.parchmentEdge,
                            size: 18,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: QuestColors.woodOutline,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: QuestColors.btnGold,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final cat = _categories[idx];
                    final active = _selectedCategory == cat;
                    return QuestButton(
                      label: cat,
                      fullWidth: false,
                      height: 34,
                      fontSize: 16,
                      style: active
                          ? QuestButtonStyle.gold
                          : QuestButtonStyle.parchment,
                      onPressed: () => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                ParchmentCard(
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 32,
                        color: QuestColors.parchmentMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No matching games',
                        style: displayStyle(
                          context,
                          fontSize: 24,
                          color: QuestColors.parchmentInk,
                        ),
                      ),
                      const SizedBox(height: 12),
                      QuestButton(
                        label: 'Reset filters',
                        fullWidth: false,
                        style: QuestButtonStyle.green,
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _selectedCategory = 'All';
                          });
                        },
                      ),
                    ],
                  ),
                )
              else
                _QuestTileGrid(
                  games: filtered,
                  progress: progress,
                  crossAxisCount: cols,
                  onTap: _openGame,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showModeSelection(BuildContext context, GameInfo game) {
    final cover = gameCoverColor(game.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xCC071214),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: ParchmentCard(
                      padding: const EdgeInsets.fromLTRB(20, 34, 20, 20),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: cover,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: QuestColors.woodOutline,
                                      width: 2,
                                    ),
                                  ),
                                  child: GameVisual(
                                    gameId: game.id,
                                    size: 46,
                                    onPoster: true,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    game.description,
                                    style: bodyStyle(
                                      context,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: QuestColors.parchmentMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            if (game.supportsSinglePlayer) ...[
                              QuestButton(
                                label: 'Solo Campaign',
                                icon: Icons.star_rounded,
                                style: QuestButtonStyle.gold,
                                onPressed: () {
                                  final nav = Navigator.of(context);
                                  Navigator.of(sheetContext).pop();
                                  nav.push(
                                    MaterialPageRoute(
                                      builder: (_) => LevelSelectScreen(game: game),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (game.supportsMultiplayer) ...[
                              QuestButton(
                                label: 'Pass & Play',
                                icon: Icons.devices_rounded,
                                style: QuestButtonStyle.green,
                                onPressed: () {
                                  final nav = Navigator.of(context);
                                  final net = Provider.of<NetworkManager>(
                                    context,
                                    listen: false,
                                  );
                                  Navigator.of(sheetContext).pop();
                                  net.stop();
                                  nav.pushNamed(
                                    game.route,
                                    arguments: {'network': false, 'isSolo': false},
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              QuestButton(
                                label: 'Local Wi-Fi',
                                icon: Icons.wifi_rounded,
                                style: QuestButtonStyle.blue,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showNetworkLobby(context, game);
                                },
                              ),
                              const SizedBox(height: 10),
                              QuestButton(
                                label: 'Online Match',
                                icon: Icons.public_rounded,
                                style: QuestButtonStyle.purple,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showOnlineLobby(context, game);
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  RibbonBanner(
                    text: game.title,
                    color: cover,
                    shadowColor: Color.lerp(cover, const Color(0xFF000000), 0.45)!,
                    fontSize: 24,
                  ),
                  Positioned(
                    right: -4,
                    top: 6,
                    child: QuestIconButton(
                      icon: Icons.close_rounded,
                      style: QuestButtonStyle.red,
                      size: 34,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showNetworkLobby(BuildContext context, GameInfo game) {
    final c = galleryColors(context);
    Provider.of<NetworkManager>(context, listen: false).stop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      barrierColor: c.modalBarrier,
      builder: (context) => NetworkLobbySheet(game: game),
    );
  }

  void _showOnlineLobby(BuildContext context, GameInfo game) {
    final c = galleryColors(context);
    Provider.of<SupabaseRoomManager>(context, listen: false).leaveRoom();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      barrierColor: c.modalBarrier,
      builder: (context) => OnlineLobbySheet(
        gameId: game.id,
        gameTitle: game.title,
        gameColor: game.color,
        gameRoute: game.route,
      ),
    );
  }
}

class _QuestHeroCard extends StatelessWidget {
  final GameInfo game;
  final GameProgressRecord record;
  final int index;
  final int total;
  final bool compact;
  final VoidCallback onPlay;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _QuestHeroCard({
    required this.game,
    required this.record,
    required this.index,
    required this.total,
    required this.compact,
    required this.onPlay,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final cover = gameCoverColor(game.id);
    final darker = Color.lerp(cover, const Color(0xFF0A0908), 0.35)!;

    return WoodPanel(
      borderRadius: 24,
      frameWidth: 8,
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cover, darker],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: EdgeInsets.all(compact ? 16 : 24),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      const _HeroPill(
                        text: 'FEATURED',
                        bg: QuestColors.btnGold,
                        fg: QuestColors.parchmentInk,
                      ),
                      if (game.supportsSinglePlayer)
                        _HeroPill(
                          text: 'STAGE ${record.unlockedLevel}/15 · ★ ${record.totalStars}',
                          bg: const Color(0x45000000),
                          fg: QuestColors.parchmentLight,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    game.title.toUpperCase(),
                    style: displayStyle(
                      context,
                      fontSize: compact ? 38 : 54,
                      color: const Color(0xFFFFF6E3),
                      height: 0.90,
                    ).copyWith(
                      shadows: const [
                        Shadow(
                          color: QuestColors.woodOutline,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    game.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      context,
                      fontSize: compact ? 12.5 : 14,
                      color: const Color(0xE8FFF6E3),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      SizedBox(
                        width: compact ? 116 : 142,
                        child: QuestButton(
                          label: 'Play',
                          icon: Icons.play_arrow_rounded,
                          style: QuestButtonStyle.green,
                          height: 42,
                          fontSize: 22,
                          onPressed: onPlay,
                        ),
                      ),
                      const SizedBox(width: 8),
                      QuestIconButton(
                        icon: Icons.chevron_left_rounded,
                        style: QuestButtonStyle.parchment,
                        size: 36,
                        onPressed: onPrev,
                      ),
                      const SizedBox(width: 4),
                      QuestIconButton(
                        icon: Icons.chevron_right_rounded,
                        style: QuestButtonStyle.parchment,
                        size: 36,
                        onPressed: onNext,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(total, (i) {
                      final active = i == index;
                      return AnimatedContainer(
                        duration: AppTheme.motionFast,
                        margin: const EdgeInsets.only(right: 5),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? QuestColors.starLit
                              : const Color(0x66FFF6E3),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            SizedBox(width: compact ? 10 : 22),
            GameVisual(
              gameId: game.id,
              size: compact ? 84 : 132,
              onPoster: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _HeroPill({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x55211008), width: 1.5),
      ),
      child: Text(
        text,
        style: monoStyle(
          context,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _QuestShelfHeader extends StatelessWidget {
  final String title;
  final Color ribbonColor;
  final Color ribbonShadow;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _QuestShelfHeader({
    required this.title,
    required this.ribbonColor,
    required this.ribbonShadow,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: RibbonBanner(
              text: title,
              color: ribbonColor,
              shadowColor: ribbonShadow,
              fontSize: 19,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: 8),
            QuestButton(
              label: actionLabel!,
              fullWidth: false,
              height: 32,
              fontSize: 15,
              style: QuestButtonStyle.parchment,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _WideVersusCard extends StatelessWidget {
  final GameInfo game;
  final VoidCallback onTap;

  const _WideVersusCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cover = gameCoverColor(game.id);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 266,
        child: WoodPanel(
          borderRadius: 18,
          frameWidth: 6,
          padding: EdgeInsets.zero,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cover, Color.lerp(cover, const Color(0xFF0A0A0A), 0.3)!],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _HeroPill(
                        text: 'MULTIPLAYER',
                        bg: QuestColors.btnGold,
                        fg: QuestColors.parchmentInk,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: displayStyle(
                              context,
                              fontSize: 26,
                              color: const Color(0xFFFFF6E3),
                            ),
                          ),
                          Text(
                            'Local · Wi-Fi · Online',
                            style: bodyStyle(
                              context,
                              fontSize: 11,
                              color: const Color(0xDDFFF6E3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GameVisual(gameId: game.id, size: 68, onPoster: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestTileGrid extends StatelessWidget {
  final List<GameInfo> games;
  final PlayerProgressProvider progress;
  final int crossAxisCount;
  final ValueChanged<GameInfo> onTap;

  const _QuestTileGrid({
    required this.games,
    required this.progress,
    required this.crossAxisCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: crossAxisCount >= 4 ? 0.80 : 0.78,
      ),
      itemCount: games.length,
      itemBuilder: (context, idx) {
        final g = games[idx];
        return _QuestGameCard(
          game: g,
          record: progress.recordFor(g.id),
          onTap: () => onTap(g),
        );
      },
    );
  }
}

/// Framed wooden & parchment game card showing real earned stars & stage progress!
class _QuestGameCard extends StatefulWidget {
  final GameInfo game;
  final GameProgressRecord record;
  final VoidCallback onTap;

  const _QuestGameCard({
    required this.game,
    required this.record,
    required this.onTap,
  });

  @override
  State<_QuestGameCard> createState() => _QuestGameCardState();
}

class _QuestGameCardState extends State<_QuestGameCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final rec = widget.record;
    final cover = gameCoverColor(g.id);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        child: WoodPanel(
          borderRadius: 18,
          frameWidth: 5,
          padding: EdgeInsets.zero,
          wellColor: QuestColors.parchmentBase,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Colored artwork lid
              Expanded(
                flex: 6,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [cover, Color.lerp(cover, const Color(0xFF0A0A0A), 0.25)!],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: GameVisual(gameId: g.id, size: 62, onPoster: true),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x55000000),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            g.supportsMultiplayer
                                ? 'VS'
                                : 'LVL ${rec.unlockedLevel}',
                            style: monoStyle(
                              context,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              color: QuestColors.starLit,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Warm parchment caption deck with real star tally
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [QuestColors.parchmentLight, QuestColors.parchmentBase],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        g.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: displayStyle(
                          context,
                          fontSize: 21,
                          color: QuestColors.parchmentInk,
                          height: 0.96,
                        ),
                      ),
                      if (g.supportsSinglePlayer)
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: QuestColors.starLit,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${rec.totalStars}/${rec.maxStars}',
                              style: monoStyle(
                                context,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: QuestColors.parchmentInk,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          '${rec.wins} wins',
                          style: monoStyle(
                            context,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: QuestColors.parchmentMuted,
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
    );
  }
}

class _VersusLaunchWoodCard extends StatelessWidget {
  final GameInfo game;
  final VoidCallback onPassAndPlay;
  final VoidCallback onWifi;
  final VoidCallback onOnline;
  final VoidCallback? onSolo;

  const _VersusLaunchWoodCard({
    required this.game,
    required this.onPassAndPlay,
    required this.onWifi,
    required this.onOnline,
    this.onSolo,
  });

  @override
  Widget build(BuildContext context) {
    final cover = gameCoverColor(game.id);
    return WoodPanel(
      borderRadius: 20,
      frameWidth: 6,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cover,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                GameVisual(gameId: game.id, size: 54, onPoster: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title.toUpperCase(),
                        style: displayStyle(
                          context,
                          fontSize: 28,
                          color: const Color(0xFFFFF6E3),
                        ),
                      ),
                      Text(
                        game.description,
                        style: bodyStyle(
                          context,
                          fontSize: 12,
                          color: const Color(0xDDFFF6E3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                QuestButton(
                  label: 'Pass & Play',
                  icon: Icons.devices_rounded,
                  style: QuestButtonStyle.green,
                  fullWidth: false,
                  height: 36,
                  fontSize: 15,
                  onPressed: onPassAndPlay,
                ),
                QuestButton(
                  label: 'Wi-Fi',
                  icon: Icons.wifi_rounded,
                  style: QuestButtonStyle.blue,
                  fullWidth: false,
                  height: 36,
                  fontSize: 15,
                  onPressed: onWifi,
                ),
                QuestButton(
                  label: 'Online',
                  icon: Icons.public_rounded,
                  style: QuestButtonStyle.purple,
                  fullWidth: false,
                  height: 36,
                  fontSize: 15,
                  onPressed: onOnline,
                ),
                if (onSolo != null)
                  QuestButton(
                    label: 'Levels',
                    icon: Icons.star_rounded,
                    style: QuestButtonStyle.gold,
                    fullWidth: false,
                    height: 36,
                    fontSize: 15,
                    onPressed: onSolo,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chunky wooden bottom navigation dock: Play • Multi • Games • Shop • Codex.
class _QuestBottomDock extends StatelessWidget {
  final _HubTab activeTab;
  final bool canSpin;
  final ValueChanged<_HubTab> onSelectTab;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenCodex;

  const _QuestBottomDock({
    required this.activeTab,
    required this.canSpin,
    required this.onSelectTab,
    required this.onOpenShop,
    required this.onOpenCodex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [QuestColors.woodBase, QuestColors.woodDark],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: QuestColors.woodOutline, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x70000000),
            offset: Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DockBtn(
            icon: Icons.home_rounded,
            label: 'Play',
            active: activeTab == _HubTab.play,
            onTap: () => onSelectTab(_HubTab.play),
          ),
          _DockBtn(
            icon: Icons.people_rounded,
            label: 'Multi',
            active: activeTab == _HubTab.multi,
            onTap: () => onSelectTab(_HubTab.multi),
          ),
          _DockBtn(
            icon: Icons.grid_view_rounded,
            label: 'Games',
            active: activeTab == _HubTab.games,
            onTap: () => onSelectTab(_HubTab.games),
          ),
          _DockBtn(
            icon: Icons.storefront_rounded,
            label: 'Shop',
            active: false,
            onTap: onOpenShop,
          ),
          _DockBtn(
            icon: Icons.menu_book_rounded,
            label: 'Codex',
            active: false,
            dot: canSpin,
            onTap: onOpenCodex,
          ),
        ],
      ),
    );
  }
}

class _DockBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool dot;
  final VoidCallback onTap;

  const _DockBtn({
    required this.icon,
    required this.label,
    required this.active,
    this.dot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [QuestColors.btnGoldLight, QuestColors.btnGold],
                )
              : null,
          borderRadius: BorderRadius.circular(13),
          border: active
              ? Border.all(color: QuestColors.woodOutline, width: 1.5)
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: active
                      ? QuestColors.parchmentInk
                      : QuestColors.parchmentLight,
                ),
                Text(
                  label.toUpperCase(),
                  style: displayStyle(
                    context,
                    fontSize: 12.5,
                    color: active
                        ? QuestColors.parchmentInk
                        : QuestColors.parchmentLight,
                    height: 1.0,
                  ),
                ),
              ],
            ),
            if (dot)
              Positioned(
                right: -4,
                top: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: QuestColors.badgeRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NetworkLobbySheet extends StatefulWidget {
  final GameInfo game;

  const NetworkLobbySheet({super.key, required this.game});

  @override
  State<NetworkLobbySheet> createState() => _NetworkLobbySheetState();
}

class _NetworkLobbySheetState extends State<NetworkLobbySheet> {
  late final TextEditingController _ipController;
  bool _showJoinInput = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController();
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final netManager = Provider.of<NetworkManager>(context);

    if (netManager.isConnected && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pop(context);
          Navigator.pushNamed(
            context,
            widget.game.route,
            arguments: {'network': true},
          );
        }
      });
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: ParchmentCard(
                  padding: const EdgeInsets.fromLTRB(20, 34, 20, 20),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (netManager.role == NetworkRole.none &&
                              !_showJoinInput) ...[
                            QuestButton(
                              label: kIsWeb ? 'Host (Mobile Only)' : 'Host Game',
                              icon: Icons.dns_outlined,
                              style: QuestButtonStyle.gold,
                              onPressed: kIsWeb
                                  ? null
                                  : () => netManager.hostGame(4040),
                            ),
                            const SizedBox(height: 10),
                            QuestButton(
                              label: 'Join Game',
                              icon: Icons.wifi_find_rounded,
                              style: QuestButtonStyle.green,
                              onPressed: () =>
                                  setState(() => _showJoinInput = true),
                            ),
                          ] else if (netManager.role == NetworkRole.host) ...[
                            const AppProgressBar(
                              value: null,
                              label: 'Waiting for opponent',
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Local IP: ${netManager.localIp ?? 'Fetching...'}',
                              textAlign: TextAlign.center,
                              style: monoStyle(
                                context,
                                fontSize: 13,
                                color: QuestColors.parchmentInk,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            QuestButton(
                              label: 'Cancel Hosting',
                              style: QuestButtonStyle.red,
                              onPressed: () => netManager.stop(),
                            ),
                          ] else ...[
                            if (netManager.isSearching) ...[
                              const AppProgressBar(
                                value: null,
                                label: 'Connecting to host',
                              ),
                            ] else ...[
                              TextField(
                                controller: _ipController,
                                style: monoStyle(
                                  context,
                                  fontSize: 14,
                                  color: c.bone,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Host IP address',
                                  hintText: '192.168.1.100',
                                ),
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9\.\:]'),
                                  ),
                                ],
                                onSubmitted: (val) =>
                                    _connect(context, netManager, val),
                              ),
                              const SizedBox(height: 12),
                              QuestButton(
                                label: 'Connect',
                                style: QuestButtonStyle.green,
                                onPressed: () => _connect(
                                  context,
                                  netManager,
                                  _ipController.text,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            QuestButton(
                              label: 'Back',
                              style: QuestButtonStyle.parchment,
                              onPressed: () async {
                                await netManager.stop();
                                setState(() => _showJoinInput = false);
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              RibbonBanner(
                text: 'LOCAL WI-FI',
                color: QuestColors.btnBlue,
                shadowColor: QuestColors.btnBlueLip,
                fontSize: 22,
              ),
              Positioned(
                right: -4,
                top: 6,
                child: QuestIconButton(
                  icon: Icons.close_rounded,
                  style: QuestButtonStyle.red,
                  size: 34,
                  onPressed: () async {
                    await netManager.stop();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _connect(
    BuildContext context,
    NetworkManager netManager,
    String rawIp,
  ) async {
    final ip = rawIp.trim();
    if (ip.isEmpty) return;
    try {
      await netManager.joinGame(ip, 4040);
    } catch (e) {
      if (context.mounted) AppSnackBar.showError(context, 'Failed to connect: $e');
    }
  }
}
