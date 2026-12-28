import 'package:flutter/material.dart';
import 'package:lazy_games/providers/zip_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/game_shell.dart';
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
    final size = box.size;
    final cellW = size.width / provider.gridSize;
    final cellH = size.height / provider.gridSize;
    final col = (local.dx / cellW).floor();
    final row = (local.dy / cellH).floor();
    if (col < 0 || col >= provider.gridSize) return null;
    if (row < 0 || row >= provider.gridSize) return null;
    return row * provider.gridSize + col;
  }

  void _updateFeedback(ZipProvider provider) {
    if (provider.path.isEmpty) {
      setState(() => _feedbackMessage = 'Start drawing from 1');
      return;
    }

    final total = provider.gridSize * provider.gridSize;
    final path = provider.path;
    final endpoints = provider.endpoints;

    if (path.first != endpoints.first) {
      setState(() => _feedbackMessage = 'Path must begin at 1');
      return;
    }

    final unvisited = <int>[];
    for (int i = 0; i < endpoints.length; i++) {
      if (!path.contains(endpoints[i])) {
        unvisited.add(i + 1);
      }
    }
    if (unvisited.isNotEmpty) {
      setState(
        () => _feedbackMessage = 'Missing stops: ${unvisited.join(', ')}',
      );
      return;
    }

    int lastIdx = -1;
    bool inOrder = true;
    for (final ep in endpoints) {
      final idx = path.indexOf(ep);
      if (idx != -1) {
        if (idx < lastIdx) {
          inOrder = false;
          break;
        }
        lastIdx = idx;
      }
    }
    if (!inOrder) {
      setState(() => _feedbackMessage = 'Connect numbered stops in order');
      return;
    }

    if (path.length < total) {
      setState(() => _feedbackMessage = 'Every square must be covered');
      return;
    }

    setState(() => _feedbackMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ZipProvider>(context);
    final total = provider.gridSize * provider.gridSize;

    final statusWidget = Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: AppTheme.panelDecoration(
        color: AppTheme.anodizedCard,
        borderRadius: AppTheme.radiusChip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: provider.isWinner ? AppTheme.success : AppTheme.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            provider.isWinner
                ? 'Path complete'
                : 'Connect 1 to ${provider.endpoints.length} in order',
            style: AppTheme.mono(
              fontSize: 12,
              color: provider.isWinner ? AppTheme.success : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );

    return GameShell(
      title: 'Zip',
      rules:
          'Draw a continuous path starting from 1, visiting each numbered stop in order, and covering every cell in the grid. Drag backwards to undo.',
      statusWidget: statusWidget,
      progressValue: total == 0 ? 0 : provider.path.length / total,
      progressLabel: 'Cells covered',
      progressTrailing: '${provider.path.length} / $total',
      isWinner: provider.isWinner,
      winSubtitle: 'Continuous path verified',
      isInProgress: provider.path.isNotEmpty && !provider.isWinner,
      onReset: () {
        provider.newGame(difficulty: provider.difficulty);
        setState(() => _feedbackMessage = null);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['Easy', 'Medium', 'Hard'].map((diff) {
              final active = provider.difficulty == diff;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: GestureDetector(
                  onTap: () {
                    provider.newGame(difficulty: diff);
                    setState(() => _feedbackMessage = null);
                  },
                  child: AnimatedContainer(
                    duration: AppTheme.motionFast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.elevatedSlate
                          : AppTheme.anodizedCard,
                      borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                      border: Border.all(
                        color: active
                            ? AppTheme.accent.withValues(alpha: 0.7)
                            : AppTheme.borderHairline,
                      ),
                    ),
                    child: Text(
                      diff,
                      style: AppTheme.buttonLabel.copyWith(
                        fontSize: 13,
                        color: active
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: AppTheme.panelDecoration(
              color: AppTheme.graphitePanel,
              borderRadius: AppTheme.radiusCard,
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                onPanStart: (details) {
                  final cell = _offsetToCell(details.globalPosition, provider);
                  if (cell != null) {
                    setState(() => _feedbackMessage = null);
                    provider.startDraw(cell);
                    AudioService.instance.gameMove();
                  }
                },
                onPanUpdate: (details) {
                  final cell = _offsetToCell(details.globalPosition, provider);
                  if (cell != null) provider.continueDraw(cell);
                },
                onPanEnd: (_) {
                  provider.endDraw();
                  _updateFeedback(provider);
                },
                child: GridView.builder(
                  key: _gridKey,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: provider.gridSize,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: total,
                  itemBuilder: (context, index) {
                    final inPath = provider.path.contains(index);
                    final pathIdx = provider.path.indexOf(index);
                    final isHead =
                        provider.path.isNotEmpty && provider.path.last == index;
                    final epNum = provider.endpointNumber(index);
                    final isEndpoint = epNum != null;

                    Color cellColor;
                    if (isHead && inPath) {
                      cellColor = AppTheme.accent;
                    } else if (inPath) {
                      final ratio = pathIdx / total;
                      cellColor = AppTheme.accent.withValues(
                        alpha: 0.16 + ratio * 0.36,
                      );
                    } else {
                      cellColor = AppTheme.obsidianCanvas;
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: cellColor,
                        borderRadius: BorderRadius.circular(
                          provider.gridSize <= 4 ? 10 : 7,
                        ),
                        border: Border.all(
                          color: isEndpoint
                              ? (isHead
                                  ? AppTheme.textPrimary
                                  : AppTheme.accent)
                              : AppTheme.borderHairline,
                          width: isEndpoint ? 1.5 : 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: isEndpoint
                          ? Text(
                              '$epNum',
                              style: AppTheme.mono(
                                fontSize: provider.gridSize <= 4 ? 20 : 15,
                                fontWeight: FontWeight.w600,
                                color: isHead
                                    ? AppTheme.obsidianCanvas
                                    : AppTheme.textPrimary,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (_feedbackMessage != null && !provider.isWinner) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              decoration: AppTheme.panelDecoration(
                color: AppTheme.dangerSoft,
                borderColor: AppTheme.danger.withValues(alpha: 0.45),
                borderRadius: AppTheme.radiusChip,
              ),
              child: Text(
                _feedbackMessage!,
                style: AppTheme.bodySm.copyWith(color: AppTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 10),
          ],

          TextButton.icon(
            onPressed: () {
              provider.resetPath();
              setState(() => _feedbackMessage = null);
            },
            icon: const Icon(
              Icons.undo_rounded,
              size: 18,
              color: AppTheme.textSecondary,
            ),
            label: Text(
              'Clear path',
              style: AppTheme.buttonLabel.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
