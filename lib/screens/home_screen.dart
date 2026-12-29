import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazy_games/screens/online_lobby_screen.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/services/supabase_room_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/utils/responsive_layout.dart';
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';
  int _featuredIndex = 0;

  static const List<String> _categories = [
    'All',
    'Multiplayer',
    'Puzzle',
    'Logic',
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

  static final List<GameInfo> _featuredPool = [
    _games[1], // Sudoku
    _games[2], // 2048
    _games[4], // Connect Four
    _games[11], // Tango
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GameInfo> _filterGames() {
    final q = _query.trim().toLowerCase();
    return _games.where((g) {
      final matchesCat = _selectedCategory == 'All'
          ? true
          : _selectedCategory == 'Multiplayer'
              ? g.supportsMultiplayer
              : g.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          g.title.toLowerCase().contains(q) ||
          g.description.toLowerCase().contains(q) ||
          g.category.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);
    final crossAxisCount = isDesktop
        ? 4
        : isTablet
            ? 3
            : 2;

    final filtered = _filterGames();
    final featured = _featuredPool[_featuredIndex % _featuredPool.length];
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  children: [
                    // Clean Sticky App Header (not a website masthead)
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: c.background,
                        border: Border(
                          bottom: BorderSide(color: c.border, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'LAZY GAMES',
                            style: displayStyle(
                              context,
                              fontSize: 28,
                              height: 1.0,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: c.border, width: 1),
                            ),
                            child: Text(
                              '${filtered.length} ${filtered.length == 1 ? 'game' : 'games'}',
                              style: monoStyle(
                                context,
                                fontSize: 10.5,
                                color: c.mutedText,
                              ),
                            ),
                          ),
                          if (themeCtrl != null) ...[
                            const SizedBox(width: 10),
                            EditorialLightSwitch(
                              isDark: themeCtrl.isDark,
                              onToggle: themeCtrl.toggle,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Scrollable App Body
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Featured Quick-Pick Spotlight Card
                            _FeaturedCard(
                              game: featured,
                              onPlay: () => _showModeSelection(context, featured),
                              onShuffle: () => setState(
                                () => _featuredIndex =
                                    (_featuredIndex + 1) % _featuredPool.length,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Search Bar + Filter Row
                            TextField(
                              controller: _searchController,
                              onChanged: (v) => setState(() => _query = v),
                              style: bodyStyle(context, color: c.bone),
                              decoration: InputDecoration(
                                hintText: 'Search games...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  size: 18,
                                  color: c.mutedText,
                                ),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: c.mutedText,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _query = '');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Clean Filter Chips
                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, idx) {
                                  final cat = _categories[idx];
                                  final active = _selectedCategory == cat;
                                  return GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _selectedCategory = cat);
                                    },
                                    child: AnimatedContainer(
                                      duration: AppTheme.motionFast,
                                      curve: AppTheme.calmCurve,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active ? c.bone : c.surface,
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusChip,
                                        ),
                                        border: Border.all(
                                          color: active ? c.bone : c.border,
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
                                          color: active ? c.boneInk : c.bodyText,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Game Grid
                            if (filtered.isEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 48),
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusCard),
                                  border: Border.all(color: c.border, width: 1),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      color: c.mutedText,
                                      size: 28,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'No games match your filter',
                                      style: bodyStyle(
                                        context,
                                        fontWeight: FontWeight.w500,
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
                                      child: const Text('Reset filters'),
                                    ),
                                  ],
                                ),
                              )
                            else
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: isDesktop ? 0.92 : 0.84,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final game = filtered[index];
                                  return _GameCard(
                                    game: game,
                                    onTap: () => _showModeSelection(context, game),
                                  );
                                },
                              ),

                            const SizedBox(height: 24),
                            Center(
                              child: Text(
                                'Solo · Pass & play · Local Wi-Fi · Online',
                                style: bodyStyle(
                                  context,
                                  fontSize: 12,
                                  color: c.mutedText,
                                ),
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
        ],
      ),
    );
  }

  void _showModeSelection(BuildContext context, GameInfo game) {
    final c = galleryColors(context);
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
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
                  border: Border.all(color: c.borderStrong, width: 1),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          GameVisual(gameId: game.id, size: 50),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.title.toUpperCase(),
                                  style: displayStyle(context, fontSize: 30),
                                ),
                                Text(
                                  game.description,
                                  style: bodyStyle(
                                    context,
                                    fontSize: 12.5,
                                    color: c.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close_rounded, color: c.mutedText, size: 20),
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Divider(color: c.border, thickness: 1),
                      const SizedBox(height: 18),
                      if (game.supportsSinglePlayer && game.supportsMultiplayer) ...[
                        GlassButton(
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Play solo'),
                          isPrimary: true,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Provider.of<NetworkManager>(context, listen: false).stop();
                            Navigator.pushNamed(context, game.route,
                                arguments: {'network': false, 'isSolo': true});
                          },
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          icon: const Icon(Icons.devices_rounded),
                          label: const Text('Pass & play'),
                          isPrimary: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Provider.of<NetworkManager>(context, listen: false).stop();
                            Navigator.pushNamed(context, game.route,
                                arguments: {'network': false, 'isSolo': false});
                          },
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          icon: const Icon(Icons.wifi_rounded),
                          label: const Text('Local Wi-Fi (2 devices)'),
                          isPrimary: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showNetworkLobby(context, game);
                          },
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          icon: const Icon(Icons.public_rounded),
                          label: const Text('Online multiplayer'),
                          isPrimary: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showOnlineLobby(context, game);
                          },
                        ),
                      ] else if (game.supportsMultiplayer) ...[
                        GlassButton(
                          icon: const Icon(Icons.devices_rounded),
                          label: const Text('Pass & play'),
                          isPrimary: true,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Provider.of<NetworkManager>(context, listen: false).stop();
                            Navigator.pushNamed(context, game.route,
                                arguments: {'network': false, 'isSolo': false});
                          },
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          icon: const Icon(Icons.wifi_rounded),
                          label: const Text('Local Wi-Fi (2 devices)'),
                          isPrimary: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showNetworkLobby(context, game);
                          },
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          icon: const Icon(Icons.public_rounded),
                          label: const Text('Online multiplayer'),
                          isPrimary: false,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showOnlineLobby(context, game);
                          },
                        ),
                      ] else ...[
                        GlassButton(
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Play solo'),
                          isPrimary: true,
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Provider.of<NetworkManager>(context, listen: false).stop();
                            Navigator.pushNamed(context, game.route,
                                arguments: {'network': false, 'isSolo': true});
                          },
                        ),
                      ],
                    ],
                  ),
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

class _FeaturedCard extends StatelessWidget {
  final GameInfo game;
  final VoidCallback onPlay;
  final VoidCallback onShuffle;

  const _FeaturedCard({
    required this.game,
    required this.onPlay,
    required this.onShuffle,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderStrong, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Featured · ${game.category}',
                        style: monoStyle(
                          context,
                          fontSize: 10,
                          color: c.accent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: onShuffle,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.shuffle_rounded,
                          size: 15,
                          color: c.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  game.title.toUpperCase(),
                  style: displayStyle(context, fontSize: 38, height: 0.94),
                ),
                const SizedBox(height: 4),
                Text(
                  game.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(context, fontSize: 13.5, color: c.mutedText),
                ),
                const SizedBox(height: 14),
                GlassButton(
                  isFullWidth: false,
                  isPrimary: true,
                  color: c.accent,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Play now'),
                  onPressed: onPlay,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          GameVisual(gameId: game.id, size: 88),
        ],
      ),
    );
  }
}

class _GameCard extends StatefulWidget {
  final GameInfo game;
  final VoidCallback onTap;

  const _GameCard({required this.game, required this.onTap});

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final g = widget.game;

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
          scale: _pressed ? 0.975 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: AppTheme.calmCurve,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _hovered ? c.surfaceRaised : c.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(
                color: _hovered ? c.accent.withValues(alpha: 0.65) : c.border,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      g.category,
                      style: monoStyle(
                        context,
                        fontSize: 9.5,
                        color: c.mutedText,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: g.supportsMultiplayer
                            ? c.accentSoft
                            : c.surfaceRaised,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        g.supportsMultiplayer ? 'Multi' : 'Solo',
                        style: monoStyle(
                          context,
                          fontSize: 9,
                          color: g.supportsMultiplayer ? c.accent : c.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: GameVisual(gameId: g.id, size: 60),
                ),
                const Spacer(),
                Text(
                  g.title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(context, fontSize: 24, height: 0.96),
                ),
                const SizedBox(height: 3),
                Text(
                  g.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(
                    context,
                    fontSize: 12,
                    color: c.mutedText,
                    height: 1.35,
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
          Navigator.pushNamed(context, widget.game.route, arguments: {'network': true});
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
                                style: bodyStyle(context, fontSize: 12, color: c.mutedText),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: c.mutedText, size: 20),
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
                                Text('Local IP', style: bodyStyle(context, fontSize: 13, color: c.mutedText)),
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
                        color: c.accent,
                        label: const Text('Cancel hosting'),
                        onPressed: () => netManager.stop(),
                      ),
                    ] else ...[
                      if (netManager.isSearching) ...[
                        const AppProgressBar(value: null, label: 'Connecting to host'),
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
                          onPressed: () => _connect(context, netManager, _ipController.text),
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
              Text(subtitle, style: monoStyle(context, fontSize: 10, color: c.mutedText)),
            ],
          ),
        ),
      ),
    );
  }
}
