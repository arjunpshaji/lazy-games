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

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _entryFade;
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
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
      description: 'Align three marks in a row before your opponent.',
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
      description: 'Fill the 9x9 grid with digits 1 to 9 per row, col, and box.',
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
      description: 'Slide and merge matching tiles to reach 2048.',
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
      description: 'Flip cards and match identical icon groups in fewer moves.',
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
      description: 'Drop discs down columns to connect four in a line.',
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
      description: 'Clear every safe cell without detonating hidden mines.',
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
      description: 'Locate every hidden word across the letter grid.',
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
      description: 'Slide numbered tiles back into order from 1 to 15.',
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
      description: 'Capture opponent pieces across an 8x8 board.',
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
      description: 'Fast 4x4 Sudoku with 2x2 boxes using digits 1 to 4.',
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
      description: 'Trace one continuous path through every numbered stop.',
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
      description: 'Balance suns and moons with no three identical in a row.',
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
      description: 'Fit geometric polyomino pieces to complete the board.',
      icon: Icons.dashboard_outlined,
      color: AppTheme.info,
      route: '/patchable',
      supportsSinglePlayer: true,
      supportsMultiplayer: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _entryFade = CurvedAnimation(
      parent: _entryController,
      curve: AppTheme.calmCurve,
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredGames = _selectedCategory == 'All'
        ? _games
        : _games.where((g) => g.category == _selectedCategory).toList();
    final multiplayerCount =
        filteredGames.where((g) => g.supportsMultiplayer).length;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    final crossAxisCount = isDesktop
        ? 3
        : isTablet
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: AppTheme.obsidianCanvas,
      body: Stack(
        children: [
          const PrecisionBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: FadeTransition(
                  opacity: _entryFade,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Precision asymmetric header
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lazy Games',
                                      style: isDesktop
                                          ? AppTheme.displayLg
                                          : AppTheme.displayLgMobile,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_games.length} mind and board games',
                                      style: AppTheme.bodyMd,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: AppTheme.panelDecoration(
                                  color: AppTheme.graphitePanel,
                                  borderRadius: AppTheme.radiusChip,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${filteredGames.length} / ${_games.length}',
                                      style: AppTheme.mono(
                                        fontSize: 12,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Compact suite progress & quick mode legend strip
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: AppTheme.panelDecoration(
                              color: AppTheme.graphitePanel,
                              borderRadius: AppTheme.radiusCard,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppProgressBar(
                                  value: filteredGames.length / _games.length,
                                  label: _selectedCategory == 'All'
                                      ? 'Catalog filter'
                                      : 'Filtered: $_selectedCategory',
                                  trailingText:
                                      '$multiplayerCount multiplayer · ${filteredGames.length - multiplayerCount} solo',
                                  color: AppTheme.accent,
                                  height: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Segmented category filter rail
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, idx) {
                                final cat = _categories[idx];
                                final isSelected = _selectedCategory == cat;
                                return GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedCategory = cat);
                                  },
                                  child: AnimatedContainer(
                                    duration: AppTheme.motionFast,
                                    curve: AppTheme.calmCurve,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppTheme.elevatedSlate
                                          : AppTheme.graphitePanel,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusChip,
                                      ),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppTheme.accent.withValues(
                                                alpha: 0.65,
                                              )
                                            : AppTheme.borderHairline,
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      cat,
                                      style: AppTheme.buttonLabel.copyWith(
                                        fontSize: 13,
                                        color: isSelected
                                            ? AppTheme.textPrimary
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      // Responsive Game Grid
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: isDesktop ? 1.08 : 0.86,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final game = filteredGames[index];
                              return _GameCard(
                                game: game,
                                onTap: () => _showModeSelection(context, game),
                              );
                            },
                            childCount: filteredGames.length,
                          ),
                        ),
                      ),

                      // Quiet footer
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                          child: Column(
                            children: [
                              const Divider(),
                              const SizedBox(height: 16),
                              Text(
                                'Local · Wi-Fi · Online',
                                style: AppTheme.mono(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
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
          ),
        ],
      ),
    );
  }

  void _showModeSelection(BuildContext context, GameInfo game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppTheme.modalBarrier,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: AppTheme.panelDecoration(
                  color: AppTheme.graphitePanel,
                  borderColor: AppTheme.borderStrong,
                  borderRadius: AppTheme.radiusSheet,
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
                            GameVisual(gameId: game.id, size: 44),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    game.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.headlineMd,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Select play mode',
                                    style: AppTheme.bodySm.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppTheme.textSecondary,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 20),
                        if (game.supportsSinglePlayer &&
                            game.supportsMultiplayer) ...[
                          GlassButton(
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Play solo'),
                            isPrimary: true,
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              Provider.of<NetworkManager>(
                                context,
                                listen: false,
                              ).stop();
                              Navigator.pushNamed(
                                context,
                                game.route,
                                arguments: {'network': false, 'isSolo': true},
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          GlassButton(
                            icon: const Icon(Icons.devices_rounded),
                            label: const Text('Pass and play'),
                            isPrimary: false,
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              Provider.of<NetworkManager>(
                                context,
                                listen: false,
                              ).stop();
                              Navigator.pushNamed(
                                context,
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
                            label: const Text('Pass and play'),
                            isPrimary: true,
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              Provider.of<NetworkManager>(
                                context,
                                listen: false,
                              ).stop();
                              Navigator.pushNamed(
                                context,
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
                              Provider.of<NetworkManager>(
                                context,
                                listen: false,
                              ).stop();
                              Navigator.pushNamed(
                                context,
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
              ),
            ),
          ),
        );
      },
    );
  }

  void _showNetworkLobby(BuildContext context, GameInfo game) {
    Provider.of<NetworkManager>(context, listen: false).stop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      barrierColor: AppTheme.modalBarrier,
      builder: (context) => NetworkLobbySheet(game: game),
    );
  }

  void _showOnlineLobby(BuildContext context, GameInfo game) {
    Provider.of<SupabaseRoomManager>(context, listen: false).leaveRoom();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppTheme.modalBarrier,
      builder: (context) => OnlineLobbySheet(
        gameId: game.id,
        gameTitle: game.title,
        gameColor: game.color,
        gameRoute: game.route,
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
    final game = widget.game;
    final activeBorder = _hovered || _pressed
        ? AppTheme.borderStrong
        : AppTheme.borderHairline;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: AppTheme.calmCurve,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: AppTheme.calmCurve,
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.panelDecoration(
              color: _hovered ? AppTheme.elevatedSlate : AppTheme.anodizedCard,
              borderColor: activeBorder,
              borderRadius: AppTheme.radiusCard,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top metadata row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      game.category,
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Tooltip(
                      message: game.supportsMultiplayer
                          ? 'Multiplayer available'
                          : 'Solo play',
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: game.supportsMultiplayer
                              ? AppTheme.accent
                              : AppTheme.borderStrong,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: GameVisual(
                    gameId: game.id,
                    color: game.color,
                    size: 56,
                  ),
                ),
                const Spacer(),
                Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.titleCard,
                ),
                const SizedBox(height: 4),
                Text(
                  game.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodySm.copyWith(
                    color: AppTheme.textSecondary,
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
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderColor: AppTheme.borderStrong,
              borderRadius: AppTheme.radiusSheet,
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
                          decoration: AppTheme.keycapDecoration(
                            borderRadius: AppTheme.radiusChip,
                          ),
                          child: const Icon(
                            Icons.wifi_rounded,
                            color: AppTheme.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Local Wi-Fi · ${widget.game.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.headlineMd.copyWith(
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                'Same wireless network required',
                                style: AppTheme.bodySm.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                          onPressed: () async {
                            await netManager.stop();
                            if (context.mounted) Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),
                    if (netManager.role == NetworkRole.none &&
                        !_showJoinInput) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _LobbyChoiceCard(
                              icon: Icons.dns_outlined,
                              label: 'Host game',
                              subtitle: kIsWeb ? 'Mobile only' : 'Create lobby',
                              enabled: !kIsWeb,
                              onTap: kIsWeb
                                  ? null
                                  : () => netManager.hostGame(4040),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LobbyChoiceCard(
                              icon: Icons.wifi_find_rounded,
                              label: 'Join game',
                              subtitle: 'Enter host IP',
                              enabled: true,
                              onTap: () =>
                                  setState(() => _showJoinInput = true),
                            ),
                          ),
                        ],
                      ),
                    ] else if (netManager.role == NetworkRole.host) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AppTheme.panelDecoration(
                          color: AppTheme.anodizedCard,
                          borderRadius: AppTheme.radiusCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AppProgressBar(
                              value: null,
                              label: 'Waiting for opponent',
                              color: AppTheme.accent,
                              height: 3,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Local IP',
                                  style: AppTheme.bodySm.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                Text(
                                  netManager.localIp ?? 'Fetching',
                                  style: AppTheme.mono(
                                    fontSize: 15,
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Port',
                                  style: AppTheme.bodySm.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                Text(
                                  '4040',
                                  style: AppTheme.mono(
                                    fontSize: 13,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassButton(
                        isPrimary: false,
                        color: AppTheme.danger,
                        label: const Text('Cancel hosting'),
                        onPressed: () => netManager.stop(),
                      ),
                    ] else ...[
                      if (netManager.isSearching) ...[
                        const AppProgressBar(
                          value: null,
                          label: 'Connecting to host',
                          color: AppTheme.accent,
                          height: 3,
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        Text(
                          'Host IP address',
                          style: AppTheme.bodySm.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ipController,
                          style: AppTheme.mono(
                            fontSize: 15,
                            color: AppTheme.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: '192.168.1.100',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9\.\:]'),
                            ),
                          ],
                          onSubmitted: (val) =>
                              _connectToHost(context, netManager, val),
                        ),
                        const SizedBox(height: 14),
                        GlassButton(
                          isPrimary: true,
                          label: const Text('Connect'),
                          onPressed: () => _connectToHost(
                            context,
                            netManager,
                            _ipController.text,
                          ),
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

  Future<void> _connectToHost(
    BuildContext context,
    NetworkManager netManager,
    String rawIp,
  ) async {
    final ip = rawIp.trim();
    if (ip.isEmpty) return;
    try {
      await netManager.joinGame(ip, 4040);
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showError(context, 'Failed to connect: $e');
      }
    }
  }
}

class _LobbyChoiceCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  const _LobbyChoiceCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          height: 100,
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.panelDecoration(
            color: AppTheme.anodizedCard,
            borderColor: enabled
                ? AppTheme.borderStrong
                : AppTheme.borderHairline,
            borderRadius: AppTheme.radiusCard,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.accent, size: 22),
              const SizedBox(height: 8),
              Text(label, style: AppTheme.titleCard.copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTheme.mono(fontSize: 10, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
