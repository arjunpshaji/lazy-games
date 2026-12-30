import 'package:flutter/material.dart';
import 'package:lazy_games/providers/zip_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:lazy_games/widgets/glass_button.dart';
import 'package:provider/provider.dart';

class ZipScreen extends StatefulWidget {
  const ZipScreen({super.key});

  @override
  State<ZipScreen> createState() => _ZipScreenState();
}

class _ZipScreenState extends State<ZipScreen> {
  bool _initialized = false;
  final GlobalKey _gridKey = GlobalKey();
  String? _feedbackMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Provider.of<ZipProvider>(context, listen: false)
            .newGame(difficulty: 'Easy');
      });
    }
  }

  int? _offsetToCell(Offset globalPos, ZipProvider provider) {
    final RenderBox? box =
        _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(globalPos);
    final col = (local.dx / (box.size.width / provider.gridSize)).floor();
    final row = (local.dy / (box.size.height / provider.gridSize)).floor();
    if (col < 0 || col >= provider.gridSize || row < 0 || row >= provider.gridSize) {
      return null;
    }
    return row * provider.gridSize + col;
  }

  void _updateFeedback(ZipProvider provider) {
    if (provider.path.isEmpty) {
      setState(() => _feedbackMessage = 'Start drawing from 1.');
      return;
    }
    final total = provider.gridSize * provider.gridSize;
    final path = provider.path;
    final endpoints = provider.endpoints;
    if (path.first != endpoints.first) {
      setState(() => _feedbackMessage = 'Path must begin at 1.');
      return;
    }
    final unvisited = <int>[];
    for (int i = 0; i < endpoints.length; i++) {
      if (!path.contains(endpoints[i])) unvisited.add(i + 1);
    }
    if (unvisited.isNotEmpty) {
      setState(() => _feedbackMessage = 'Missing stops: ${unvisited.join(', ')}');
      return;
    }
    int lastIdx = -1;
    for (final ep in endpoints) {
      final idx = path.indexOf(ep);
      if (idx != -1 && idx < lastIdx) {
        setState(() => _feedbackMessage = 'Visit numbered stops in sequence.');
        return;
      }
      lastIdx = idx;
    }
    if (path.length < total) {
      setState(() => _feedbackMessage = 'Cover every square in the grid.');
      return;
    }
    setState(() => _feedbackMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<ZipProvider>(context);
    final n = provider.gridSize;
    final total = n * n;

    return GameShell(
      title: 'Zip',
      rules:
          'Draw one continuous path starting at 1, passing each numbered stop in order, and filling every square. Drag backward to undo.',
      statusWidget: StatusBadge(
        label: provider.isWinner
            ? 'Path verified'
            : 'Connect 1 to ${provider.endpoints.length}',
        dotColor: provider.isWinner ? c.success : c.accent,
      ),
      progressValue: total == 0 ? 0 : provider.path.length / total,
      progressLabel: 'Cells covered',
      progressTrailing: '${provider.path.length} / $total',
      isWinner: provider.isWinner,
      winSubtitle: 'Continuous path across all squares.',
      isInProgress: provider.path.isNotEmpty && !provider.isWinner,
      onReset: () {
        provider.newGame(difficulty: provider.difficulty);
        setState(() => _feedbackMessage = null);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedDifficultyBar(
            options: const ['Easy', 'Medium', 'Hard'],
            selected: provider.difficulty,
            onSelected: (value) {
              provider.newGame(difficulty: value);
              setState(() => _feedbackMessage = null);
            },
          ),
          const SizedBox(height: 12),

          AspectRatio(
            aspectRatio: 1,
            child: GestureDetector(
              onPanStart: (d) {
                final cell = _offsetToCell(d.globalPosition, provider);
                if (cell != null) {
                  setState(() => _feedbackMessage = null);
                  provider.startDraw(cell);
                  AudioService.instance.gameMove();
                }
              },
              onPanUpdate: (d) {
                final cell = _offsetToCell(d.globalPosition, provider);
                if (cell != null) provider.continueDraw(cell);
              },
              onPanEnd: (_) {
                provider.endDraw();
                _updateFeedback(provider);
              },
              child: Container(
                key: _gridKey,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: c.borderStrong, width: 1.2),
                ),
                child: Column(
                  children: List.generate(n, (row) {
                    return Expanded(
                      child: Row(
                        children: List.generate(n, (col) {
                          final index = row * n + col;
                          final inPath = provider.path.contains(index);
                          final pathIdx = provider.path.indexOf(index);
                          final isHead = provider.path.isNotEmpty &&
                              provider.path.last == index;
                          final epNum = provider.endpointNumber(index);

                          Color cellColor = c.background;
                          if (isHead && inPath) {
                            cellColor = c.accent;
                          } else if (inPath) {
                            final ratio = pathIdx / total;
                            cellColor = c.bone.withValues(alpha: 0.14 + ratio * 0.25);
                          }

                          return Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: cellColor,
                                border: Border(
                                  left: col == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.border, width: 1),
                                  top: row == 0
                                      ? BorderSide.none
                                      : BorderSide(color: c.border, width: 1),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: epNum != null
                                  ? Container(
                                      width: n <= 4 ? 34 : 26,
                                      height: n <= 4 ? 34 : 26,
                                      decoration: BoxDecoration(
                                        color: isHead ? c.bone : c.accent,
                                        borderRadius: BorderRadius.circular(
                                            AppTheme.radiusChip),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '$epNum',
                                        style: monoStyle(
                                          context,
                                          fontSize: n <= 4 ? 15 : 12,
                                          fontWeight: FontWeight.w500,
                                          color: isHead
                                              ? c.boneInk
                                              : const Color(0xFF0E1612),
                                        ),
                                      ),
                                    )
                                  : null,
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

          if (_feedbackMessage != null && !provider.isWinner) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
              decoration: BoxDecoration(
                color: c.playerB.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                border: Border.all(
                  color: c.playerB.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
              child: Text(
                _feedbackMessage!,
                textAlign: TextAlign.center,
                style: bodyStyle(context, fontSize: 12.5, color: c.bone),
              ),
            ),
            const SizedBox(height: 10),
          ],

          GlassButton(
            label: const Text('Clear path'),
            icon: const Icon(Icons.undo_rounded, size: 17),
            isPrimary: false,
            onPressed: () {
              provider.resetPath();
              setState(() => _feedbackMessage = null);
            },
          ),
        ],
      ),
    );
  }
}
