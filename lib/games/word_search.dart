import 'package:flutter/material.dart';
import 'package:lazy_games/providers/word_search_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/services/network_manager.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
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
      if (args?['network'] == true) {
        _netManager.onMessageReceived = (packet) {
          if (packet['type'] == 'ws_setup') {
            final rawLoc = packet['data']['locations'] as Map<String, dynamic>;
            final locs = rawLoc.map((k, v) => MapEntry(k, List<int>.from(v)));
            _provider.setupNetworkBoard(
              List<String>.from(packet['data']['grid']),
              List<String>.from(packet['data']['words']),
              locs,
            );
          } else if (packet['type'] == 'ws_found') {
            _provider.markWordFound(
              packet['data']['word'] as String,
              packet['sender'] == 'host' ? AppTheme.info : AppTheme.accent,
            );
          } else if (packet['type'] == 'ws_reset') {
            _generateAndSyncNetworkGame();
          }
        };
        if (_netManager.role == NetworkRole.host) _generateAndSyncNetworkGame();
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

  int _indexFromOffset(Offset globalPos) {
    final RenderBox box =
        _gridKey.currentContext?.findRenderObject() as RenderBox;
    final local = box.globalToLocal(globalPos);
    final col = (local.dx / (box.size.width / 10)).floor();
    final row = (local.dy / (box.size.height / 10)).floor();
    if (row >= 0 && row < 10 && col >= 0 && col < 10) return row * 10 + col;
    return -1;
  }

  List<int> _line(int start, int end) {
    final r1 = start ~/ 10, c1 = start % 10;
    final r2 = end ~/ 10, c2 = end % 10;
    final dr = r2 - r1, dc = c2 - c1;
    if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) return [start];
    final sr = dr.sign, sc = dc.sign;
    final path = <int>[];
    var r = r1, c = c1;
    while (true) {
      path.add(r * 10 + c);
      if (r == r2 && c == c2) break;
      r += sr;
      c += sc;
    }
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<WordSearchProvider>(context);
    final netManager = Provider.of<NetworkManager>(context);
    final total = provider.words.length;
    final found = provider.foundWords.length;

    return GameShell(
      title: 'Word Search',
      rules:
          'Drag horizontally, vertically, or diagonally across letters to highlight every target word.',
      statusWidget: StatusBadge(
        label: provider.isGameOver ? 'All words located' : 'Drag to select words',
        dotColor: provider.isGameOver ? c.success : c.accent,
      ),
      progressValue: provider.isLoading || total == 0 ? null : found / total,
      progressLabel: provider.isLoading ? 'Building letter grid' : 'Words found',
      progressTrailing: provider.isLoading ? null : '$found / $total',
      isWinner: provider.isGameOver,
      winSubtitle: 'All $total target words located.',
      isInProgress: !provider.isGameOver && found > 0,
      onReset:
          netManager.isConnected &&
              netManager.role != NetworkRole.host &&
              provider.isGameOver
          ? null
          : () {
              if (netManager.isConnected) {
                _generateAndSyncNetworkGame();
                netManager.sendMessage('ws_reset', {});
              } else {
                provider.initBoard();
              }
            },
      child: provider.isLoading
          ? const AppBoardSkeleton(crossAxisCount: 10, spacing: 1, showWordChips: true)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onPanStart: (d) {
                    if (provider.isGameOver) return;
                    final idx = _indexFromOffset(d.globalPosition);
                    if (idx != -1) {
                      setState(() {
                        _startIndex = idx;
                        _currentIndex = idx;
                        _selectedPath = [idx];
                      });
                    }
                  },
                  onPanUpdate: (d) {
                    if (_startIndex == -1 || provider.isGameOver) return;
                    final idx = _indexFromOffset(d.globalPosition);
                    if (idx != -1 && idx != _currentIndex) {
                      setState(() {
                        _currentIndex = idx;
                        _selectedPath = _line(_startIndex, _currentIndex);
                      });
                    }
                  },
                  onPanEnd: (_) {
                    if (_startIndex == -1 || provider.isGameOver) return;
                    final word = provider.checkSelection(_selectedPath);
                    if (word != null) {
                      AudioService.instance.wordFound();
                      provider.markWordFound(
                        word,
                        netManager.role == NetworkRole.client ? c.accent : c.success,
                      );
                      if (netManager.isConnected) {
                        netManager.sendMessage('ws_found', {'word': word});
                      }
                    }
                    setState(() {
                      _startIndex = -1;
                      _currentIndex = -1;
                      _selectedPath = [];
                    });
                  },
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      key: _gridKey,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                        border: Border.all(color: c.borderStrong, width: 1.2),
                      ),
                      child: Column(
                        children: List.generate(10, (row) {
                          return Expanded(
                            child: Row(
                              children: List.generate(10, (col) {
                                final index = row * 10 + col;
                                final letter = provider.grid[index];
                                final isSel = _selectedPath.contains(index);
                                final isHit =
                                    provider.highlightedCells.containsKey(index);

                                Color bg = c.background;
                                Color fg = c.bodyText;
                                if (isSel) {
                                  bg = c.accent;
                                  fg = const Color(0xFFEDEAE3);
                                } else if (isHit) {
                                  final hc = provider.highlightedCells[index]!;
                                  bg = hc.withValues(alpha: 0.24);
                                  fg = c.bone;
                                }

                                return Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: bg,
                                      border: Border(
                                        left: col == 0
                                            ? BorderSide.none
                                            : BorderSide(color: c.border, width: 0.6),
                                        top: row == 0
                                            ? BorderSide.none
                                            : BorderSide(color: c.border, width: 0.6),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      letter,
                                      style: monoStyle(
                                        context,
                                        fontSize: 13,
                                        fontWeight: (isSel || isHit)
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: c.border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target words',
                        style: bodyStyle(
                          context,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: provider.words.map((word) {
                          final isFound = provider.foundWords.contains(word);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isFound ? c.bone : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusChip),
                              border: Border.all(
                                color: isFound ? c.bone : c.borderStrong,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              word,
                              style: monoStyle(
                                context,
                                fontSize: 10.5,
                                color: isFound ? c.boneInk : c.bone,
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
