import 'package:flutter/material.dart';
import 'package:lazy_games/providers/patchable_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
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
    final s = box.size;
    final cellW = s.width / provider.gridSize;
    final cellH = s.height / provider.gridSize;
    final col = (local.dx / cellW).floor();
    final row = (local.dy / cellH).floor();
    if (col < 0 || col >= provider.gridSize) return null;
    if (row < 0 || row >= provider.gridSize) return null;
    return row * provider.gridSize + col;
  }

  bool _canPlace(PatchableProvider provider, int row, int col) {
    final piece = provider.selectedPiece;
    if (piece == null) return false;
    for (final c in piece.cells) {
      final r2 = row + c[0];
      final c2 = col + c[1];
      if (r2 < 0 || r2 >= provider.gridSize) return false;
      if (c2 < 0 || c2 >= provider.gridSize) return false;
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
      if (r2 >= 0 &&
          r2 < provider.gridSize &&
          c2 >= 0 &&
          c2 < provider.gridSize) {
        cells.add(r2 * provider.gridSize + c2);
      }
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PatchableProvider>(context);
    final totalCells = provider.gridSize * provider.gridSize;
    final filledCells = provider.board.where((v) => v != -1).length;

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
                ? 'Board filled'
                : '${provider.availablePieces.length} pieces remaining',
            style: AppTheme.mono(
              fontSize: 12,
              color: provider.isWinner ? AppTheme.success : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );

    final hoverCells = (_hoverCell != null && provider.selectedPiece != null)
        ? _getHoverCells(provider, _hoverCell!)
        : <int>{};

    return GameShell(
      title: 'Patchable',
      rules:
          'Drag or tap pieces from the tray and place them onto the grid to fill every cell. Tap any placed piece to return it to the tray.',
      statusWidget: statusWidget,
      progressValue: totalCells == 0 ? 0 : filledCells / totalCells,
      progressLabel: 'Board coverage',
      progressTrailing: '$filledCells / $totalCells',
      isWinner: provider.isWinner,
      winSubtitle: 'All polyomino pieces fitted',
      isInProgress: provider.placed.isNotEmpty,
      onReset: () => provider.newGame(difficulty: provider.difficulty),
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
                  onTap: () => provider.newGame(difficulty: diff),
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
                  onAcceptWithDetails: (details) {
                    if (_hoverCell != null) {
                      final row = _hoverCell! ~/ provider.gridSize;
                      final col = _hoverCell! % provider.gridSize;
                      final placed = provider.placePiece(row, col);
                      if (placed) AudioService.instance.gameMove();
                    }
                    setState(() => _hoverCell = null);
                  },
                  onLeave: (_) => setState(() {
                    _hoverCell = null;
                    _hoverValid = false;
                  }),
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: AppTheme.panelDecoration(
                        color: AppTheme.graphitePanel,
                        borderRadius: AppTheme.radiusCard,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: MouseRegion(
                          onHover: (event) {
                            if (provider.selectedPiece == null) return;
                            final cell = _offsetToCell(
                              event.position,
                              provider,
                            );
                            if (cell != _hoverCell) {
                              setState(() {
                                _hoverCell = cell;
                                if (cell != null) {
                                  final row = cell ~/ provider.gridSize;
                                  final col = cell % provider.gridSize;
                                  _hoverValid = _canPlace(provider, row, col);
                                }
                              });
                            }
                          },
                          onExit: (_) => setState(() => _hoverCell = null),
                          child: Listener(
                            onPointerMove: (event) {
                              if (provider.selectedPiece == null) return;
                              final cell = _offsetToCell(
                                event.position,
                                provider,
                              );
                              if (cell != _hoverCell) {
                                setState(() {
                                  _hoverCell = cell;
                                  if (cell != null) {
                                    final row = cell ~/ provider.gridSize;
                                    final col = cell % provider.gridSize;
                                    _hoverValid = _canPlace(provider, row, col);
                                  }
                                });
                              }
                            },
                            child: GridView.builder(
                              key: _gridKey,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: provider.gridSize,
                                mainAxisSpacing: 3,
                                crossAxisSpacing: 3,
                              ),
                              itemCount: totalCells,
                              itemBuilder: (context, index) {
                                final colorIdx = provider.board[index];
                                final isHover = hoverCells.contains(index);
                                final row = index ~/ provider.gridSize;
                                final col = index % provider.gridSize;

                                Color cellColor;
                                Color borderColor;
                                if (isHover) {
                                  final piece = provider.selectedPiece;
                                  final pColor = piece != null
                                      ? AppTheme.piecePalette[
                                          piece.colorIndex %
                                              AppTheme.piecePalette.length]
                                      : AppTheme.accent;
                                  cellColor = _hoverValid
                                      ? pColor.withValues(alpha: 0.45)
                                      : AppTheme.dangerSoft;
                                  borderColor =
                                      _hoverValid ? pColor : AppTheme.danger;
                                } else if (colorIdx >= 0) {
                                  final c = AppTheme.piecePalette[
                                      colorIdx % AppTheme.piecePalette.length];
                                  cellColor = c.withValues(alpha: 0.72);
                                  borderColor = c;
                                } else {
                                  cellColor = AppTheme.obsidianCanvas;
                                  borderColor = AppTheme.borderHairline;
                                }

                                return GestureDetector(
                                  onTap: () {
                                    if (colorIdx >= 0) {
                                      provider.removePieceAt(row, col);
                                      AudioService.instance.gameMove();
                                    } else if (provider.selectedPiece != null) {
                                      final placed = provider.placePiece(
                                        row,
                                        col,
                                      );
                                      if (placed) {
                                        AudioService.instance.gameMove();
                                      }
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: AppTheme.motionFast,
                                    decoration: BoxDecoration(
                                      color: cellColor,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: borderColor,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Piece tray
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: AppTheme.panelDecoration(
                    color: AppTheme.graphitePanel,
                    borderRadius: AppTheme.radiusControl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Tray',
                        style: AppTheme.mono(
                          fontSize: 10.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...provider.availablePieces.map((piece) {
                        final isSelected =
                            provider.selectedPiece?.id == piece.id;
                        final pieceColor = AppTheme.piecePalette[
                            piece.colorIndex % AppTheme.piecePalette.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Draggable<PatchPiece>(
                            data: piece,
                            feedback: _buildPieceMini(
                              piece,
                              pieceColor,
                              scale: 1.4,
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _buildPieceMini(piece, pieceColor),
                            ),
                            onDragStarted: () => provider.selectPiece(piece),
                            onDragEnd: (_) => setState(() => _hoverCell = null),
                            child: GestureDetector(
                              onTap: () => provider.selectPiece(piece),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.elevatedSlate
                                      : AppTheme.anodizedCard,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.accent
                                        : AppTheme.borderHairline,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                padding: const EdgeInsets.all(5),
                                child: _buildPieceMini(piece, pieceColor),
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
          const SizedBox(height: 10),
          Text(
            'Select or drag a piece · Tap placed piece to remove',
            style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPieceMini(PatchPiece piece, Color color, {double scale = 1.0}) {
    const cellSize = 10.0;
    final w = piece.cols * cellSize * scale;
    final h = piece.rows * cellSize * scale;
    return SizedBox(
      width: w,
      height: h,
      child: CustomPaint(
        painter: _PiecePainter(
          piece: piece,
          color: color,
          cellSize: cellSize * scale,
        ),
      ),
    );
  }
}

class _PiecePainter extends CustomPainter {
  final PatchPiece piece;
  final Color color;
  final double cellSize;

  const _PiecePainter({
    required this.piece,
    required this.color,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.85);
    for (final c in piece.cells) {
      final rect = Rect.fromLTWH(
        c[1] * cellSize,
        c[0] * cellSize,
        cellSize - 1,
        cellSize - 1,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.piece != piece || old.color != color;
}
