import 'package:flutter/material.dart';
import 'package:lazy_games/providers/patchable_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/editorial_widgets.dart';
import 'package:lazy_games/widgets/game_shell.dart';
import 'package:provider/provider.dart';

class PatchableScreen extends StatefulWidget {
  const PatchableScreen({super.key});

  @override
  State<PatchableScreen> createState() => _PatchableScreenState();
}

class _PatchableScreenState extends State<PatchableScreen> {
  bool _initialized = false;
  int? _hoverCell;
  bool _hoverValid = false;
  final GlobalKey _gridKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Provider.of<PatchableProvider>(context, listen: false)
            .newGame(difficulty: 'Easy');
      });
    }
  }

  int? _offsetToCell(Offset globalPos, PatchableProvider provider) {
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

  bool _canPlace(PatchableProvider provider, int row, int col) {
    final piece = provider.selectedPiece;
    if (piece == null) return false;
    for (final c in piece.cells) {
      final r2 = row + c[0];
      final c2 = col + c[1];
      if (r2 < 0 || r2 >= provider.gridSize || c2 < 0 || c2 >= provider.gridSize) {
        return false;
      }
      if (provider.board[r2 * provider.gridSize + c2] != -1) return false;
    }
    return true;
  }

  Set<int> _getHoverCells(PatchableProvider provider, int originCell) {
    final piece = provider.selectedPiece;
    if (piece == null) return {};
    final row = originCell ~/ provider.gridSize;
    final col = originCell % provider.gridSize;
    final cells = <int>{};
    for (final c in piece.cells) {
      final r2 = row + c[0];
      final c2 = col + c[1];
      if (r2 >= 0 && r2 < provider.gridSize && c2 >= 0 && c2 < provider.gridSize) {
        cells.add(r2 * provider.gridSize + c2);
      }
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final provider = Provider.of<PatchableProvider>(context);
    final n = provider.gridSize;
    final total = n * n;
    final filled = provider.board.where((v) => v != -1).length;
    final hoverCells = (_hoverCell != null && provider.selectedPiece != null)
        ? _getHoverCells(provider, _hoverCell!)
        : <int>{};

    return GameShell(
      title: 'Patchable',
      rules:
          'Drag or select polyomino slabs from the tray and fit them into the grid. Tap any placed piece to remove it.',
      statusWidget: StatusBadge(
        label: provider.isWinner
            ? 'Board complete'
            : '${provider.availablePieces.length} pieces left',
        dotColor: provider.isWinner ? c.success : c.accent,
      ),
      progressValue: total == 0 ? 0 : filled / total,
      progressLabel: 'Coverage',
      progressTrailing: '$filled / $total',
      isWinner: provider.isWinner,
      winSubtitle: 'All polyomino pieces fitted.',
      isInProgress: provider.placed.isNotEmpty,
      onReset: () => provider.newGame(difficulty: provider.difficulty),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedDifficultyBar(
            options: const ['Easy', 'Medium', 'Hard'],
            selected: provider.difficulty,
            onSelected: (value) => provider.newGame(difficulty: value),
          ),
          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: DragTarget<PatchPiece>(
                  onWillAcceptWithDetails: (details) {
                    provider.selectPiece(details.data);
                    return true;
                  },
                  onAcceptWithDetails: (_) {
                    if (_hoverCell != null) {
                      final r = _hoverCell! ~/ n;
                      final col = _hoverCell! % n;
                      if (provider.placePiece(r, col)) {
                        AudioService.instance.gameMove();
                      }
                    }
                    setState(() => _hoverCell = null);
                  },
                  onLeave: (_) => setState(() {
                    _hoverCell = null;
                    _hoverValid = false;
                  }),
                  builder: (_, _, _) => AspectRatio(
                    aspectRatio: 1,
                    child: MouseRegion(
                      onHover: (event) {
                        if (provider.selectedPiece == null) return;
                        final cell = _offsetToCell(event.position, provider);
                        if (cell != _hoverCell) {
                          setState(() {
                            _hoverCell = cell;
                            if (cell != null) {
                              _hoverValid = _canPlace(provider, cell ~/ n, cell % n);
                            }
                          });
                        }
                      },
                      onExit: (_) => setState(() => _hoverCell = null),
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
                                  final colorIdx = provider.board[index];
                                  final isHover = hoverCells.contains(index);

                                  Color bg = c.background;
                                  if (isHover) {
                                    final piece = provider.selectedPiece;
                                    final pc = piece != null
                                        ? AppTheme.piecePalette[
                                            piece.colorIndex % AppTheme.piecePalette.length]
                                        : c.playerB;
                                    bg = _hoverValid
                                        ? pc.withValues(alpha: 0.55)
                                        : c.playerB.withValues(alpha: 0.22);
                                  } else if (colorIdx >= 0) {
                                    bg = AppTheme.piecePalette[
                                        colorIdx % AppTheme.piecePalette.length];
                                  }

                                  return Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        if (colorIdx >= 0) {
                                          provider.removePieceAt(row, col);
                                          AudioService.instance.gameMove();
                                        } else if (provider.selectedPiece != null) {
                                          if (provider.placePiece(row, col)) {
                                            AudioService.instance.gameMove();
                                          }
                                        }
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.all(1.5),
                                        decoration: BoxDecoration(
                                          gradient: colorIdx >= 0
                                              ? LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Color.lerp(bg, const Color(0xFFFFFFFF), 0.25)!,
                                                    bg,
                                                  ],
                                                )
                                              : null,
                                          color: colorIdx >= 0 ? null : (isHover ? bg : QuestColors.wellInner),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: colorIdx >= 0
                                                ? QuestColors.woodOutline
                                                : const Color(0x38000000),
                                            width: colorIdx >= 0 ? 1.5 : 1,
                                          ),
                                          boxShadow: colorIdx >= 0
                                              ? [
                                                  BoxShadow(
                                                    color: Color.lerp(bg, const Color(0xFF000000), 0.40)!,
                                                    offset: const Offset(0, 2),
                                                    blurRadius: 0,
                                                  ),
                                                ]
                                              : null,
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
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: c.border, width: 1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tray',
                        style: bodyStyle(
                          context,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: c.mutedText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...provider.availablePieces.map((piece) {
                        final selected = provider.selectedPiece?.id == piece.id;
                        final pc = AppTheme.piecePalette[
                            piece.colorIndex % AppTheme.piecePalette.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Draggable<PatchPiece>(
                            data: piece,
                            feedback: _mini(piece, pc, scale: 1.4),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _mini(piece, pc),
                            ),
                            onDragStarted: () => provider.selectPiece(piece),
                            onDragEnd: (_) => setState(() => _hoverCell = null),
                            child: GestureDetector(
                              onTap: () => provider.selectPiece(piece),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: selected ? c.surfaceRaised : c.background,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusSm),
                                  border: Border.all(
                                    color: selected ? c.bone : c.border,
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: _mini(piece, pc),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mini(PatchPiece piece, Color color, {double scale = 1.0}) {
    const cs = 10.0;
    return SizedBox(
      width: piece.cols * cs * scale,
      height: piece.rows * cs * scale,
      child: CustomPaint(
        painter: _SlabPiecePainter(piece: piece, color: color, cellSize: cs * scale),
      ),
    );
  }
}

class _SlabPiecePainter extends CustomPainter {
  final PatchPiece piece;
  final Color color;
  final double cellSize;

  const _SlabPiecePainter({
    required this.piece,
    required this.color,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final pt in piece.cells) {
      canvas.drawRect(
        Rect.fromLTWH(pt[1] * cellSize, pt[0] * cellSize, cellSize - 1, cellSize - 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SlabPiecePainter old) =>
      old.piece != piece || old.color != color;
}
