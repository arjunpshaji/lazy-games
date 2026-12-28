import 'package:flutter/material.dart';
import 'package:lazy_games/providers/word_search_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({super.key});

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  late NetworkManager _netManager;
  late WordSearchProvider _provider;

  int _startIndex = -1;
  int _currentIndex = -1;
  List<int> _selectedPath = [];
  final GlobalKey _gridKey = GlobalKey();
  bool _netInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _netManager = Provider.of<NetworkManager>(context, listen: false);
      _provider = Provider.of<WordSearchProvider>(context, listen: false);
      _netInitialized = true;

      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isNetwork = args?['network'] ?? false;
      final role = _netManager.role == NetworkRole.host ? 'host' : 'client';

      if (isNetwork) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ws_setup') {
            final grid = List<String>.from(packet['data']['grid']);
            final words = List<String>.from(packet['data']['words']);
            final rawLocations =
                packet['data']['locations'] as Map<String, dynamic>;
            final Map<String, List<int>> locations = {};
            rawLocations.forEach((key, val) {
              locations[key] = List<int>.from(val);
            });
            _provider.setupNetworkBoard(grid, words, locations);
          } else if (packet['type'] == 'ws_found') {
            final word = packet['data']['word'] as String;
            final isPeerHost = packet['sender'] == 'host';
            final highlightColor = isPeerHost ? AppTheme.info : AppTheme.accent;
            _provider.markWordFound(word, highlightColor);
          } else if (packet['type'] == 'ws_reset') {
            _generateAndSyncNetworkGame();
          }
        };

        if (role == 'host') {
          _generateAndSyncNetworkGame();
        }
      } else {
        _provider.initBoard();
      }
    });
  }

  void _generateAndSyncNetworkGame() async {
    await _provider.initBoard();
    if (!mounted) return;
    _netManager.sendMessage('ws_setup', {
      'grid': _provider.grid,
      'words': _provider.words,
      'locations': _provider.wordLocations,
    });
  }

  @override
  void dispose() {
    if (_netInitialized) _netManager.onMessageReceived = null;
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_provider.isGameOver) return;
    final RenderBox renderBox =
        _gridKey.currentContext?.findRenderObject() as RenderBox;
    final localPos = renderBox.globalToLocal(details.globalPosition);
    final index = _getIndexFromOffset(localPos, renderBox.size);
    if (index != -1) {
      setState(() {
        _startIndex = index;
        _currentIndex = index;
        _selectedPath = [index];
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_startIndex == -1 || _provider.isGameOver) return;
    final RenderBox renderBox =
        _gridKey.currentContext?.findRenderObject() as RenderBox;
    final localPos = renderBox.globalToLocal(details.globalPosition);
    final index = _getIndexFromOffset(localPos, renderBox.size);
    if (index != -1 && index != _currentIndex) {
      setState(() {
        _currentIndex = index;
        _selectedPath = _getIndicesOnLine(_startIndex, _currentIndex);
      });
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_startIndex == -1 || _provider.isGameOver) return;

    final wordFound = _provider.checkSelection(_selectedPath);
    if (wordFound != null) {
      AudioService.instance.wordFound();
      final myColor = _netManager.role == NetworkRole.client
          ? AppTheme.accent
          : AppTheme.success;
      _provider.markWordFound(wordFound, myColor);

      if (_netManager.isConnected) {
        _netManager.sendMessage('ws_found', {'word': wordFound});
      }
    }

    setState(() {
      _startIndex = -1;
      _currentIndex = -1;
      _selectedPath = [];
    });
  }

  int _getIndexFromOffset(Offset localPos, Size size) {
    final cellW = size.width / 10;
    final cellH = size.height / 10;
    final col = (localPos.dx / cellW).floor();
    final row = (localPos.dy / cellH).floor();
    if (row >= 0 && row < 10 && col >= 0 && col < 10) {
      return row * 10 + col;
    }
    return -1;
  }

  List<int> _getIndicesOnLine(int start, int end) {
    final r1 = start ~/ 10;
    final c1 = start % 10;
    final r2 = end ~/ 10;
    final c2 = end % 10;

    final dr = r2 - r1;
    final dc = c2 - c1;

    if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) {
      return [start];
    }

    final stepR = dr == 0 ? 0 : dr.sign;
    final stepC = dc == 0 ? 0 : dc.sign;

    final List<int> path = [];
    int r = r1;
    int c = c1;
    while (true) {
      path.add(r * 10 + c);
      if (r == r2 && c == c2) break;
      r += stepR;
      c += stepC;
    }
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WordSearchProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final isNetwork = netManager.isConnected;

    final totalWords = provider.words.length;
    final foundCount = provider.foundWords.length;

    final statusWidget = Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusChip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: provider.isGameOver ? AppTheme.success : AppTheme.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            provider.isGameOver
                ? 'All words located'
                : 'Drag across letters to select',
            style: AppTheme.mono(fontSize: 12, color: AppTheme.textPrimary),
          ),
        ],
      ),
    );

    return GameShell(
      title: 'Word Search',
      rules:
          'Drag horizontally, vertically, or diagonally across adjacent letters to locate every word listed below.',
      statusWidget: statusWidget,
      progressValue: provider.isLoading || totalWords == 0
          ? null
          : foundCount / totalWords,
      progressLabel: provider.isLoading ? 'Generating word grid' : 'Words found',
      progressTrailing: provider.isLoading ? null : '$foundCount / $totalWords',
      isWinner: provider.isGameOver,
      winSubtitle: 'All $totalWords words located',
      isInProgress: !provider.isGameOver && foundCount > 0,
      onReset:
          isNetwork &&
              netManager.role != NetworkRole.host &&
              provider.isGameOver
          ? null
          : () {
              if (isNetwork) {
                _generateAndSyncNetworkGame();
                netManager.sendMessage('ws_reset', {});
              } else {
                provider.initBoard();
              }
            },
      child: provider.isLoading
          ? const AppBoardSkeleton(
              crossAxisCount: 10,
              spacing: 2,
              cellRadius: 4,
              showWordChips: true,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: AppTheme.panelDecoration(
                      color: AppTheme.graphitePanel,
                      borderRadius: AppTheme.radiusCard,
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        key: _gridKey,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 10,
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 2,
                        ),
                        itemCount: 100,
                        itemBuilder: (context, index) {
                          final letter = provider.grid[index];
                          final isCurrentSelection =
                              _selectedPath.contains(index);
                          final isHighlighted =
                              provider.highlightedCells.containsKey(index);

                          Color cellColor = AppTheme.obsidianCanvas;
                          Color letterColor = AppTheme.textSecondary;
                          if (isCurrentSelection) {
                            cellColor = AppTheme.accentSoft;
                            letterColor = AppTheme.accent;
                          } else if (isHighlighted) {
                            final h = provider.highlightedCells[index]!;
                            cellColor = h.withValues(alpha: 0.18);
                            letterColor = h;
                          }

                          return Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cellColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              letter,
                              style: AppTheme.mono(
                                fontSize: 15,
                                fontWeight: (isCurrentSelection || isHighlighted)
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: letterColor,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Word checklist panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.panelDecoration(
                    color: AppTheme.graphitePanel,
                    borderRadius: AppTheme.radiusCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target words',
                        style: AppTheme.mono(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: provider.words.map((word) {
                          final isFound = provider.foundWords.contains(word);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isFound
                                  ? AppTheme.successSoft
                                  : AppTheme.anodizedCard,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isFound
                                    ? AppTheme.success.withValues(alpha: 0.4)
                                    : AppTheme.borderHairline,
                              ),
                            ),
                            child: Text(
                              word,
                              style: AppTheme.mono(
                                fontSize: 12,
                                color: isFound
                                    ? AppTheme.success
                                    : AppTheme.textPrimary,
                              ).copyWith(
                                decoration: isFound
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
