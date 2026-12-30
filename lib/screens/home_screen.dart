import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/screens/online_lobby_screen.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_snackbar.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_visual.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:lazy_games/widgets/precision_background.dart';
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

enum _ArcadeTab { discover, multi, solo, sound }

/// Lazy Games — Tabletop Arcade Edition.
/// A real games-launcher experience: full-width hero game poster, distinct matte
/// tabletop cover tiles organized into curated shelves, direct multiplayer cards,
/// searchable catalog, tactile FX soundboard, and a floating bottom pill dock.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  _ArcadeTab _tab = _ArcadeTab.discover;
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
    _games[4], // Connect Four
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

  void _launchDirect(GameInfo game, {required bool isSolo}) {
    Provider.of<NetworkManager>(context, listen: false).stop();
    Navigator.of(context).pushNamed(
      game.route,
      arguments: {'network': false, 'isSolo': isSolo},
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final width = MediaQuery.sizeOf(context).width;
    ThemeController? themeCtrl;
    try {
      themeCtrl = context.watch<ThemeController>();
    } catch (_) {}

    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        children: [
          const PrecisionBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _ArcadeHeader(
                  soundEnabled: AudioService.instance.soundEnabled,
                  onToggleSound: () {
                    setState(() {
                      AudioService.instance.soundEnabled =
                          !AudioService.instance.soundEnabled;
                    });
                    if (AudioService.instance.soundEnabled) {
                      AudioService.instance.buttonTap();
                    }
                  },
                  onTapSearch: () => setState(() => _tab = _ArcadeTab.solo),
                  themeCtrl: themeCtrl,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: AppTheme.calmCurve,
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: switch (_tab) {
                        _ArcadeTab.discover => _buildDiscoverView(context, c, width),
                        _ArcadeTab.multi => _buildMultiView(context, c, width),
                        _ArcadeTab.solo => _buildCatalogView(context, c, width),
                        _ArcadeTab.sound => _buildSoundView(context, c, width),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating bottom pill navigation dock
          Positioned(
            left: 16,
            right: 16,
            bottom: math.max(MediaQuery.paddingOf(context).bottom, 14),
            child: Center(
              child: _FloatingArcadeDock(
                active: _tab,
                onSelect: (tab) {
                  HapticFeedback.selectionClick();
                  setState(() => _tab = tab);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverView(
    BuildContext context,
    GalleryColors c,
    double width,
  ) {
    final hero = _heroGames[_heroIndex % _heroGames.length];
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
              // Hero Game Poster
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: _HeroGamePoster(
                  game: hero,
                  index: _heroIndex,
                  total: _heroGames.length,
                  compact: width < 560,
                  onPlay: () => _showModeSelection(context, hero),
                  onPrev: () => _cycleHero(-1),
                  onNext: () => _cycleHero(1),
                ),
              ),

              // Shelf 1: Play Together (Horizontal Wide Cards)
              const SizedBox(height: 22),
              _ShelfHeader(
                title: 'PLAY TOGETHER',
                subtitle: 'Pass & play · Local Wi-Fi · Online',
                actionLabel: 'See all',
                onAction: () => setState(() => _tab = _ArcadeTab.multi),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 148,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _multiGames.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, idx) {
                    final g = _multiGames[idx];
                    return _WideMultiplayerCard(
                      game: g,
                      onTap: () => _showModeSelection(context, g),
                    );
                  },
                ),
              ),

              // Shelf 2: Logic & Grids
              const SizedBox(height: 26),
              _ShelfHeader(
                title: 'LOGIC & GRIDS',
                subtitle: 'Deep focus puzzles, zero timers',
                actionLabel: 'Browse all',
                onAction: () => setState(() {
                  _selectedCategory = 'Logic';
                  _tab = _ArcadeTab.solo;
                }),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PosterGrid(
                  games: _logicGames,
                  crossAxisCount: cols,
                  onTap: (g) => _showModeSelection(context, g),
                ),
              ),

              // Shelf 3: Quick Puzzles & Paths
              const SizedBox(height: 26),
              _ShelfHeader(
                title: 'QUICK PUZZLES',
                subtitle: 'Fresh bite-sized boards',
                actionLabel: 'See puzzles',
                onAction: () => setState(() {
                  _selectedCategory = 'Puzzle';
                  _tab = _ArcadeTab.solo;
                }),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PosterGrid(
                  games: _puzzleGames,
                  crossAxisCount: cols,
                  onTap: (g) => _showModeSelection(context, g),
                ),
              ),

              // Shelf 4: Arcade Classics
              const SizedBox(height: 26),
              _ShelfHeader(
                title: 'ARCADE CLASSICS',
                subtitle: 'Timeless favorites, rebuilt cleanly',
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PosterGrid(
                  games: _classicGames,
                  crossAxisCount: cols,
                  onTap: (g) => _showModeSelection(context, g),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultiView(
    BuildContext context,
    GalleryColors c,
    double width,
  ) {
    final twoCol = width >= 760;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('MULTIPLAYER', style: displayStyle(context, fontSize: 38)),
              const SizedBox(height: 4),
              Text(
                'Challenge a friend on one device, local Wi-Fi, or online.',
                style: bodyStyle(context, color: c.mutedText),
              ),
              const SizedBox(height: 20),
              if (twoCol)
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: _multiGames.map((g) {
                    return SizedBox(
                      width: (math.min(width, 1080) - 54) / 2,
                      child: _MultiplayerLaunchCard(
                        game: g,
                        onPassAndPlay: () => _launchDirect(g, isSolo: false),
                        onWifi: () => _showNetworkLobby(context, g),
                        onOnline: () => _showOnlineLobby(context, g),
                        onSolo: g.supportsSinglePlayer
                            ? () => _launchDirect(g, isSolo: true)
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
                      child: _MultiplayerLaunchCard(
                        game: g,
                        onPassAndPlay: () => _launchDirect(g, isSolo: false),
                        onWifi: () => _showNetworkLobby(context, g),
                        onOnline: () => _showOnlineLobby(context, g),
                        onSolo: g.supportsSinglePlayer
                            ? () => _launchDirect(g, isSolo: true)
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

  Widget _buildCatalogView(
    BuildContext context,
    GalleryColors c,
    double width,
  ) {
    final filtered = _filteredAll();
    final cols = width >= 980
        ? 4
        : width >= 680
            ? 3
            : 2;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ALL GAMES', style: displayStyle(context, fontSize: 38)),
                        const SizedBox(height: 2),
                        Text(
                          '${filtered.length} ${filtered.length == 1 ? 'game' : 'games'} ready offline',
                          style: bodyStyle(context, color: c.mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: bodyStyle(context, color: c.bone),
                decoration: InputDecoration(
                  hintText: 'Search 13 games...',
                  fillColor: c.surface,
                  prefixIcon: Icon(Icons.search_rounded, size: 19, color: c.mutedText),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, size: 18, color: c.mutedText),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    borderSide: BorderSide(color: c.border, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    borderSide: BorderSide(color: c.accent, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final cat = _categories[idx];
                    final active = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: AppTheme.motionFast,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: active ? c.accent : c.surface,
                          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                          border: Border.all(
                            color: active ? c.accent : c.border,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          cat,
                          style: bodyStyle(
                            context,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active ? const Color(0xFF121316) : c.bodyText,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: c.border, width: 1),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded, color: c.mutedText, size: 30),
                      const SizedBox(height: 10),
                      Text(
                        'No matching games',
                        style: bodyStyle(
                          context,
                          fontWeight: FontWeight.w600,
                          color: c.bone,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _selectedCategory = 'All';
                          });
                        },
                        child: Text(
                          'Reset filters',
                          style: bodyStyle(
                            context,
                            fontWeight: FontWeight.w600,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                _PosterGrid(
                  games: filtered,
                  crossAxisCount: cols,
                  onTap: (g) => _showModeSelection(context, g),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoundView(
    BuildContext context,
    GalleryColors c,
    double width,
  ) {
    final soundOn = AudioService.instance.soundEnabled;
    final hapticsOn = AudioService.instance.hapticsEnabled;
    final pads = <(String, IconData, Color, VoidCallback)>[
      ('Move', Icons.touch_app_rounded, const Color(0xFF295645), () => AudioService.instance.gameMove()),
      ('Card Flip', Icons.style_rounded, const Color(0xFF683F5E), () => AudioService.instance.cardFlip()),
      ('Tile Slide', Icons.swap_horiz_rounded, const Color(0xFF8F4B2F), () => AudioService.instance.tileSlide()),
      ('Word Hit', Icons.spellcheck_rounded, const Color(0xFF235D66), () => AudioService.instance.wordFound()),
      ('Draw', Icons.balance_rounded, const Color(0xFF2A4E73), () => AudioService.instance.draw()),
      ('Victory', Icons.emoji_events_rounded, const Color(0xFFB87B22), () => AudioService.instance.win()),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('AUDIO & HAPTICS', style: displayStyle(context, fontSize: 38)),
              const SizedBox(height: 4),
              Text(
                'Synthesized arcade sound effects and tactile feedback.',
                style: bodyStyle(context, color: c.mutedText),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ToggleTile(
                      icon: soundOn
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      title: 'Sound FX',
                      state: soundOn ? 'Active' : 'Muted',
                      active: soundOn,
                      onTap: () => setState(() {
                        AudioService.instance.soundEnabled = !soundOn;
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ToggleTile(
                      icon: Icons.vibration_rounded,
                      title: 'Haptics',
                      state: hapticsOn ? 'Active' : 'Off',
                      active: hapticsOn,
                      onTap: () {
                        setState(() {
                          AudioService.instance.hapticsEnabled = !hapticsOn;
                        });
                        if (!hapticsOn) HapticFeedback.mediumImpact();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('SOUNDBOARD', style: displayStyle(context, fontSize: 24)),
              const SizedBox(height: 4),
              Text(
                'Tap any pad to audition the live game FX.',
                style: bodyStyle(context, fontSize: 13, color: c.mutedText),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: width >= 540 ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                ),
                itemCount: pads.length,
                itemBuilder: (context, idx) {
                  final (label, icon, tint, onTap) = pads[idx];
                  return _SoundPad(
                    label: label,
                    icon: icon,
                    color: tint,
                    enabled: soundOn,
                    onTap: onTap,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showModeSelection(BuildContext context, GameInfo game) {
    final c = galleryColors(context);
    final cover = gameCoverColor(game.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: c.modalBarrier,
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
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
                  border: Border.all(color: c.borderStrong, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Bold colored tabletop cover strip
                    Container(
                      color: cover,
                      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                      child: Row(
                        children: [
                          GameVisual(gameId: game.id, size: 54, onPoster: true),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.title.toUpperCase(),
                                  style: displayStyle(
                                    context,
                                    fontSize: 32,
                                    color: const Color(0xFFF5F3EE),
                                  ),
                                ),
                                Text(
                                  game.description,
                                  style: bodyStyle(
                                    context,
                                    fontSize: 12.5,
                                    color: const Color(0xD9F5F3EE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFFF5F3EE),
                              size: 20,
                            ),
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (game.supportsSinglePlayer &&
                                game.supportsMultiplayer) ...[
                              GlassButton(
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Play solo'),
                                isPrimary: true,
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
                                    arguments: {'network': false, 'isSolo': true},
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                icon: const Icon(Icons.devices_rounded),
                                label: const Text('Pass & play'),
                                isPrimary: false,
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
                              GlassButton(
                                icon: const Icon(Icons.wifi_rounded),
                                label: const Text('Local Wi-Fi (2 devices)'),
                                isPrimary: false,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showNetworkLobby(context, game);
                                },
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                icon: const Icon(Icons.public_rounded),
                                label: const Text('Online multiplayer'),
                                isPrimary: false,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showOnlineLobby(context, game);
                                },
                              ),
                            ] else if (game.supportsMultiplayer) ...[
                              GlassButton(
                                icon: const Icon(Icons.devices_rounded),
                                label: const Text('Pass & play'),
                                isPrimary: true,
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
                              GlassButton(
                                icon: const Icon(Icons.wifi_rounded),
                                label: const Text('Local Wi-Fi (2 devices)'),
                                isPrimary: false,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showNetworkLobby(context, game);
                                },
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                icon: const Icon(Icons.public_rounded),
                                label: const Text('Online multiplayer'),
                                isPrimary: false,
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                  _showOnlineLobby(context, game);
                                },
                              ),
                            ] else ...[
                              GlassButton(
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Play solo'),
                                isPrimary: true,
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
                                    arguments: {'network': false, 'isSolo': true},
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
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

/// Compact 60px top header for the arcade launcher.
class _ArcadeHeader extends StatelessWidget {
  final bool soundEnabled;
  final VoidCallback onToggleSound;
  final VoidCallback onTapSearch;
  final ThemeController? themeCtrl;

  const _ArcadeHeader({
    required this.soundEnabled,
    required this.onToggleSound,
    required this.onTapSearch,
    required this.themeCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: c.background,
        border: Border(bottom: BorderSide(color: c.border, width: 1)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            children: [
              // Brass/Sage 3x3 arcade emblem
              Container(
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF295645),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(3, (r) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(3, (col) {
                        final isMid = r == 1 && col == 1;
                        return Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isMid
                                ? const Color(0xFFE8B04B)
                                : const Color(0xFFF5F3EE),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Text('LAZY GAMES', style: displayStyle(context, fontSize: 28, height: 1.0)),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.search_rounded, size: 20, color: c.mutedText),
                tooltip: 'Search games',
                onPressed: onTapSearch,
              ),
              IconButton(
                icon: Icon(
                  soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  size: 20,
                  color: soundEnabled ? c.accent : c.mutedText,
                ),
                tooltip: soundEnabled ? 'Mute FX' : 'Enable FX',
                onPressed: onToggleSound,
              ),
              if (themeCtrl != null) ...[
                const SizedBox(width: 4),
                EditorialLightSwitch(
                  isDark: themeCtrl!.isDark,
                  onToggle: themeCtrl!.toggle,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width bold matte game-box poster hero with cycling spotlight & PLAY CTA.
class _HeroGamePoster extends StatelessWidget {
  final GameInfo game;
  final int index;
  final int total;
  final bool compact;
  final VoidCallback onPlay;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _HeroGamePoster({
    required this.game,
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
    final darker = Color.lerp(cover, const Color(0xFF0A0A0D), 0.34)!;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: AppTheme.calmCurve,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cover, darker],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x28FFFFFF), width: 1),
      ),
      child: Stack(
        children: [
          // Subtle diagonal tabletop grid texture
          Positioned.fill(
            child: CustomPaint(painter: _TabletopSheenPainter()),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 20 : 28),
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
                          _PosterChip(
                            label: 'FEATURED',
                            bg: const Color(0xFFE8B04B),
                            fg: const Color(0xFF141518),
                          ),
                          _PosterChip(
                            label: game.supportsMultiplayer
                                ? 'MULTIPLAYER'
                                : game.category.toUpperCase(),
                            bg: const Color(0x30FFFFFF),
                            fg: const Color(0xFFF5F3EE),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        game.title.toUpperCase(),
                        style: displayStyle(
                          context,
                          fontSize: compact ? 42 : 58,
                          color: const Color(0xFFF5F3EE),
                          height: 0.90,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        game.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(
                          context,
                          fontSize: compact ? 13.5 : 15,
                          color: const Color(0xE0F5F3EE),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: onPlay,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F3EE),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusPill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 19,
                                    color: Color(0xFF141518),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'PLAY',
                                    style: bodyStyle(
                                      context,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF141518),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _PosterArrowBtn(
                            icon: Icons.chevron_left_rounded,
                            onTap: onPrev,
                          ),
                          const SizedBox(width: 6),
                          _PosterArrowBtn(
                            icon: Icons.chevron_right_rounded,
                            onTap: onNext,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Page indicator dots
                      Row(
                        children: List.generate(total, (i) {
                          final active = i == index;
                          return AnimatedContainer(
                            duration: AppTheme.motionFast,
                            margin: const EdgeInsets.only(right: 6),
                            width: active ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFF5F3EE)
                                  : const Color(0x55F5F3EE),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 14 : 28),
                GameVisual(
                  gameId: game.id,
                  size: compact ? 92 : 148,
                  onPoster: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _PosterChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text(
        label,
        style: monoStyle(
          context,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: fg,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _PosterArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _PosterArrowBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0x28000000),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x45FFFFFF), width: 1),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 20, color: const Color(0xFFF5F3EE)),
      ),
    );
  }
}

class _TabletopSheenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x10FFFFFF)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width + size.height; x += 38) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height * 0.55, size.height), p);
    }
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.50),
      size.height * 0.62,
      Paint()..color = const Color(0x14FFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant _TabletopSheenPainter old) => false;
}

class _ShelfHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ShelfHeader({
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: displayStyle(context, fontSize: 28, height: 0.96)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: bodyStyle(context, fontSize: 12.5, color: c.mutedText),
                ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: bodyStyle(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 16, color: c.accent),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Wide horizontal tabletop poster card for the `PLAY TOGETHER` shelf.
class _WideMultiplayerCard extends StatefulWidget {
  final GameInfo game;
  final VoidCallback onTap;

  const _WideMultiplayerCard({required this.game, required this.onTap});

  @override
  State<_WideMultiplayerCard> createState() => _WideMultiplayerCardState();
}

class _WideMultiplayerCardState extends State<_WideMultiplayerCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final cover = gameCoverColor(g.id);
    final darker = Color.lerp(cover, const Color(0xFF0A0A0D), 0.28)!;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: AppTheme.calmCurve,
        child: Container(
          width: 268,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cover, darker],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x28FFFFFF), width: 1),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PosterChip(
                      label: g.supportsSinglePlayer ? '1–2 PLAYERS' : '2 PLAYERS',
                      bg: const Color(0x2EFFFFFF),
                      fg: const Color(0xFFF5F3EE),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.title.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(
                            context,
                            fontSize: 28,
                            color: const Color(0xFFF5F3EE),
                            height: 0.95,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Local · Wi-Fi · Online',
                          style: bodyStyle(
                            context,
                            fontSize: 11.5,
                            color: const Color(0xCCF5F3EE),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GameVisual(gameId: g.id, size: 74, onPoster: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterGrid extends StatelessWidget {
  final List<GameInfo> games;
  final int crossAxisCount;
  final ValueChanged<GameInfo> onTap;

  const _PosterGrid({
    required this.games,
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
        childAspectRatio: crossAxisCount >= 4 ? 0.86 : 0.84,
      ),
      itemCount: games.length,
      itemBuilder: (context, idx) {
        final g = games[idx];
        return _ArcadeTileCard(game: g, onTap: () => onTap(g));
      },
    );
  }
}

/// Iconic matte game-box poster tile (colored artwork top + crisp caption deck).
class _ArcadeTileCard extends StatefulWidget {
  final GameInfo game;
  final VoidCallback onTap;

  const _ArcadeTileCard({required this.game, required this.onTap});

  @override
  State<_ArcadeTileCard> createState() => _ArcadeTileCardState();
}

class _ArcadeTileCardState extends State<_ArcadeTileCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final g = widget.game;
    final cover = gameCoverColor(g.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : (_hovered ? 1.015 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: AppTheme.calmCurve,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(
                color: _hovered ? c.accent.withValues(alpha: 0.7) : c.border,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colored matte tabletop box artwork top
                Expanded(
                  flex: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cover,
                          Color.lerp(cover, const Color(0xFF0A0A0D), 0.25)!,
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: GameVisual(
                            gameId: g.id,
                            size: 68,
                            onPoster: true,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x38000000),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              g.supportsMultiplayer ? 'Multi' : 'Solo',
                              style: monoStyle(
                                context,
                                fontSize: 8.5,
                                color: const Color(0xFFF5F3EE),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Caption footer deck
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          g.title.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(context, fontSize: 22, height: 0.96),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          g.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: bodyStyle(
                            context,
                            fontSize: 11.5,
                            color: c.mutedText,
                            height: 1.3,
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
      ),
    );
  }
}

/// Direct-launch multiplayer card on the `Multi` tab.
class _MultiplayerLaunchCard extends StatelessWidget {
  final GameInfo game;
  final VoidCallback onPassAndPlay;
  final VoidCallback onWifi;
  final VoidCallback onOnline;
  final VoidCallback? onSolo;

  const _MultiplayerLaunchCard({
    required this.game,
    required this.onPassAndPlay,
    required this.onWifi,
    required this.onOnline,
    this.onSolo,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final cover = gameCoverColor(game.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: cover,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                GameVisual(gameId: game.id, size: 58, onPoster: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title.toUpperCase(),
                        style: displayStyle(
                          context,
                          fontSize: 30,
                          color: const Color(0xFFF5F3EE),
                        ),
                      ),
                      Text(
                        game.description,
                        style: bodyStyle(
                          context,
                          fontSize: 12.5,
                          color: const Color(0xDDF5F3EE),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActionModeChip(
                  icon: Icons.devices_rounded,
                  label: 'Pass & play',
                  primary: true,
                  onTap: onPassAndPlay,
                ),
                _ActionModeChip(
                  icon: Icons.wifi_rounded,
                  label: 'Local Wi-Fi',
                  onTap: onWifi,
                ),
                _ActionModeChip(
                  icon: Icons.public_rounded,
                  label: 'Online',
                  onTap: onOnline,
                ),
                if (onSolo != null)
                  _ActionModeChip(
                    icon: Icons.person_outline_rounded,
                    label: 'Solo',
                    onTap: onSolo!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _ActionModeChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: primary ? c.bone : c.surfaceRaised,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(color: primary ? c.bone : c.borderStrong, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: primary ? c.boneInk : c.bone),
            const SizedBox(width: 6),
            Text(
              label,
              style: bodyStyle(
                context,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: primary ? c.boneInk : c.bone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String state;
  final bool active;
  final VoidCallback onTap;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.state,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: AppTheme.motionFast,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active ? c.accentSoft : c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? c.accent : c.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: active ? c.accent : c.mutedText),
            const SizedBox(height: 12),
            Text(
              title,
              style: bodyStyle(
                context,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.bone,
              ),
            ),
            Text(
              state,
              style: monoStyle(
                context,
                fontSize: 10.5,
                color: active ? c.accent : c.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundPad extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _SoundPad({
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_SoundPad> createState() => _SoundPadState();
}

class _SoundPadState extends State<_SoundPad> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        widget.onTap();
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: AppTheme.calmCurve,
        child: AnimatedOpacity(
          duration: AppTheme.motionFast,
          opacity: widget.enabled ? 1.0 : 0.45,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _pressed ? const Color(0xFFF5F3EE) : const Color(0x28FFFFFF),
                width: _pressed ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(widget.icon, size: 22, color: const Color(0xFFF5F3EE)),
                Text(
                  widget.label.toUpperCase(),
                  style: displayStyle(
                    context,
                    fontSize: 24,
                    color: const Color(0xFFF5F3EE),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating pill bottom navigation dock — clean arcade launcher ergonomics.
class _FloatingArcadeDock extends StatelessWidget {
  final _ArcadeTab active;
  final ValueChanged<_ArcadeTab> onSelect;

  const _FloatingArcadeDock({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    const items = [
      (_ArcadeTab.discover, 'Discover', Icons.explore_rounded),
      (_ArcadeTab.multi, 'Multi', Icons.people_rounded),
      (_ArcadeTab.solo, 'Games', Icons.grid_view_rounded),
      (_ArcadeTab.sound, 'FX', Icons.graphic_eq_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: c.borderStrong, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x52000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          final (tab, label, icon) = item;
          final isActive = active == tab;
          return GestureDetector(
            onTap: () => onSelect(tab),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: AppTheme.calmCurve,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? c.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: isActive ? const Color(0xFF121316) : c.mutedText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: bodyStyle(
                      context,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? const Color(0xFF121316) : c.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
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
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
              border: Border.all(color: c.borderStrong, width: 1),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.surfaceRaised,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.wifi_rounded, color: c.accent, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Local Wi-Fi · ${widget.game.title}',
                                style: bodyStyle(
                                  context,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: c.bone,
                                ),
                              ),
                              Text(
                                'Connect two devices on the same network',
                                style: bodyStyle(
                                  context,
                                  fontSize: 12,
                                  color: c.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: c.mutedText,
                            size: 20,
                          ),
                          onPressed: () async {
                            await netManager.stop();
                            if (context.mounted) Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(color: c.border, thickness: 1),
                    const SizedBox(height: 18),
                    if (netManager.role == NetworkRole.none && !_showJoinInput) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _ChoiceCard(
                              icon: Icons.dns_outlined,
                              title: 'Host game',
                              subtitle: kIsWeb ? 'Mobile only' : 'Port 4040',
                              enabled: !kIsWeb,
                              onTap: kIsWeb ? null : () => netManager.hostGame(4040),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ChoiceCard(
                              icon: Icons.wifi_find_rounded,
                              title: 'Join game',
                              subtitle: 'Enter host IP',
                              enabled: true,
                              onTap: () => setState(() => _showJoinInput = true),
                            ),
                          ),
                        ],
                      ),
                    ] else if (netManager.role == NetworkRole.host) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: c.background,
                          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                          border: Border.all(color: c.border, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AppProgressBar(
                              value: null,
                              label: 'Waiting for opponent',
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Local IP',
                                  style: bodyStyle(
                                    context,
                                    fontSize: 13,
                                    color: c.mutedText,
                                  ),
                                ),
                                Text(
                                  netManager.localIp ?? 'Fetching...',
                                  style: monoStyle(
                                    context,
                                    fontSize: 14,
                                    color: c.accent,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      GlassButton(
                        isPrimary: false,
                        color: c.playerB,
                        label: const Text('Cancel hosting'),
                        onPressed: () => netManager.stop(),
                      ),
                    ] else ...[
                      if (netManager.isSearching) ...[
                        const AppProgressBar(
                          value: null,
                          label: 'Connecting to host',
                        ),
                        const SizedBox(height: 12),
                      ] else ...[
                        TextField(
                          controller: _ipController,
                          style: monoStyle(context, fontSize: 14, color: c.bone),
                          decoration: const InputDecoration(
                            labelText: 'Host IP address',
                            hintText: '192.168.1.100',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9\.\:]')),
                          ],
                          onSubmitted: (val) => _connect(context, netManager, val),
                        ),
                        const SizedBox(height: 12),
                        GlassButton(
                          isPrimary: true,
                          label: const Text('Connect'),
                          onPressed: () =>
                              _connect(context, netManager, _ipController.text),
                        ),
                      ],
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () async {
                          await netManager.stop();
                          setState(() => _showJoinInput = false);
                        },
                        child: const Text('Back'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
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

class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          height: 98,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.background,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(
              color: enabled ? c.borderStrong : c.border,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: c.accent, size: 22),
              const SizedBox(height: 8),
              Text(
                title,
                style: bodyStyle(
                  context,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: c.bone,
                ),
              ),
              Text(
                subtitle,
                style: monoStyle(context, fontSize: 10, color: c.mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
