import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Geometric matte miniature board previews for all 13 games.
/// Crafted in anodized slate surfaces, hairline rules, and crisp vector glyphs.
/// Zero emojis, zero neon glows.
class GameVisual extends StatelessWidget {
  final String gameId;
  final Color color;
  final double size;

  const GameVisual({
    super.key,
    required this.gameId,
    this.color = AppTheme.accent,
    this.size = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    switch (gameId) {
      case 'tic_tac_toe':
        return _buildTicTacToe();
      case 'sudoku':
        return _buildSudoku();
      case '2048':
        return _build2048();
      case 'memory_match':
        return _buildMemoryMatch();
      case 'connect_four':
        return _buildConnectFour();
      case 'minesweeper':
        return _buildMinesweeper();
      case 'word_search':
        return _buildWordSearch();
      case 'sliding_puzzle':
        return _buildSlidingPuzzle();
      case 'checkers':
        return _buildCheckers();
      case 'mini_sudoku':
        return _buildMiniSudoku();
      case 'zip':
        return _buildZip();
      case 'tango':
        return _buildTango();
      case 'patchable':
        return _buildPatchable();
      default:
        return Icon(Icons.grid_view_rounded, color: AppTheme.textSecondary, size: size * 0.55);
    }
  }

  Widget _frame({required Widget child, double padding = 5}) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppTheme.elevatedSlate,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderStrong, width: 1),
      ),
      child: child,
    );
  }

  Widget _buildTicTacToe() {
    return _frame(
      padding: 6,
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(height: 1.2, color: AppTheme.borderStrong),
              Container(height: 1.2, color: AppTheme.borderStrong),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(width: 1.2, color: AppTheme.borderStrong),
              Container(width: 1.2, color: AppTheme.borderStrong),
            ],
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Icon(Icons.close_rounded, color: AppTheme.playerA, size: size * 0.28),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: size * 0.2,
              height: size * 0.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.playerB, width: 2),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(Icons.close_rounded, color: AppTheme.playerA, size: size * 0.28),
          ),
        ],
      ),
    );
  }

  Widget _buildSudoku() {
    return _frame(
      padding: 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [_numCell('5', true), _numCell('3', false)],
          ),
          Container(height: 1, color: AppTheme.borderStrong),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [_numCell('9', false), _numCell('7', true)],
          ),
        ],
      ),
    );
  }

  Widget _numCell(String val, bool accent) {
    return Text(
      val,
      style: AppTheme.mono(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: accent ? AppTheme.accent : AppTheme.textPrimary,
      ),
    );
  }

  Widget _build2048() {
    return _frame(
      padding: 5,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _tile2048('2', AppTheme.anodizedCard, AppTheme.textSecondary),
          _tile2048('4', AppTheme.anodizedCard, AppTheme.textPrimary),
          _tile2048('8', AppTheme.accent.withValues(alpha: 0.22), AppTheme.accent),
          _tile2048('16', AppTheme.accent, AppTheme.obsidianCanvas),
        ],
      ),
    );
  }

  Widget _tile2048(String label, Color bg, Color fg) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTheme.mono(fontSize: 9, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _buildMemoryMatch() {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 5,
            top: 4,
            child: Transform.rotate(
              angle: -0.1,
              child: Container(
                width: size * 0.52,
                height: size * 0.72,
                decoration: BoxDecoration(
                  color: AppTheme.anodizedCard,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.borderStrong, width: 1),
                ),
              ),
            ),
          ),
          Positioned(
            right: 5,
            bottom: 4,
            child: Transform.rotate(
              angle: 0.08,
              child: Container(
                width: size * 0.52,
                height: size * 0.72,
                decoration: BoxDecoration(
                  color: AppTheme.elevatedSlate,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.accent.withValues(alpha: 0.65), width: 1.2),
                ),
                child: Icon(
                  Icons.diamond_outlined,
                  color: AppTheme.accent,
                  size: size * 0.28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectFour() {
    return _frame(
      padding: 6,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (col) {
              final isA = (row == 2 && col == 0) || (row == 1 && col == 1) || (row == 0 && col == 2);
              final isB = (row == 2 && col == 1) || (row == 2 && col == 2);
              return Container(
                width: size * 0.2,
                height: size * 0.2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isA
                      ? AppTheme.playerA
                      : isB
                          ? AppTheme.playerB
                          : AppTheme.obsidianCanvas,
                  border: Border.all(
                    color: (isA || isB) ? Colors.transparent : AppTheme.borderHairline,
                    width: 0.8,
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _buildMinesweeper() {
    return _frame(
      padding: 5,
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _msCell('1', AppTheme.textSecondary),
          _msCell('', AppTheme.textMuted, covered: true),
          _msCell('2', AppTheme.accent),
          _msCell('', AppTheme.textMuted, covered: false),
          _msCell('', AppTheme.danger, flag: true),
          _msCell('1', AppTheme.textSecondary),
          _msCell('', AppTheme.textMuted, covered: true),
          _msCell('1', AppTheme.textSecondary),
          _msCell('', AppTheme.textMuted, covered: true),
        ],
      ),
    );
  }

  Widget _msCell(String label, Color fg, {bool covered = false, bool flag = false}) {
    return Container(
      decoration: BoxDecoration(
        color: covered ? AppTheme.borderHairline : AppTheme.obsidianCanvas,
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: flag
          ? const Icon(Icons.flag_rounded, size: 9, color: AppTheme.danger)
          : Text(
              label,
              style: AppTheme.mono(fontSize: 8, fontWeight: FontWeight.w700, color: fg),
            ),
    );
  }

  Widget _buildWordSearch() {
    return _frame(
      padding: 4,
      child: Stack(
        children: [
          Positioned(
            left: 1,
            top: 2,
            right: 1,
            height: size * 0.28,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.accentSoft,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.5), width: 0.8),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['W', 'O', 'R', 'D']
                    .map((c) => _letter(c, AppTheme.accent))
                    .toList(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['A', 'M', 'P', 'K']
                    .map((c) => _letter(c, AppTheme.textMuted))
                    .toList(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['L', 'I', 'N', 'E']
                    .map((c) => _letter(c, AppTheme.textSecondary))
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _letter(String char, Color color) {
    return Text(
      char,
      style: AppTheme.mono(fontSize: 8.5, fontWeight: FontWeight.w600, color: color),
    );
  }

  Widget _buildSlidingPuzzle() {
    return _frame(
      padding: 5,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _spTile('1', true),
          _spTile('2', true),
          _spTile('3', false),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.obsidianCanvas,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderHairline, width: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _spTile(String num, bool correct) {
    return Container(
      decoration: BoxDecoration(
        color: correct ? AppTheme.successSoft : AppTheme.anodizedCard,
        border: Border.all(
          color: correct ? AppTheme.success.withValues(alpha: 0.55) : AppTheme.borderStrong,
          width: 0.9,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        num,
        style: AppTheme.mono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: correct ? AppTheme.success : AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildCheckers() {
    return _frame(
      padding: 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Column(
          children: List.generate(3, (row) {
            return Expanded(
              child: Row(
                children: List.generate(3, (col) {
                  final idx = row * 3 + col;
                  final isDark = idx % 2 == 0;
                  final isP1 = idx == 1;
                  final isP2 = idx == 6;
                  return Expanded(
                    child: Container(
                      color: isDark ? AppTheme.obsidianCanvas : AppTheme.elevatedSlate,
                      padding: const EdgeInsets.all(2.5),
                      child: (isP1 || isP2)
                          ? Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isP1 ? AppTheme.playerA : AppTheme.playerB,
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
    );
  }

  Widget _buildMiniSudoku() {
    const sample = [1, 0, 3, 0, 0, 2, 0, 4, 3, 0, 1, 0, 0, 4, 0, 2];
    return _frame(
      padding: 4,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
        ),
        itemCount: 16,
        itemBuilder: (_, i) {
          final val = sample[i];
          return Container(
            decoration: BoxDecoration(
              border: Border(
                right: i % 4 == 1
                    ? const BorderSide(color: AppTheme.borderStrong, width: 1)
                    : BorderSide.none,
                bottom: i ~/ 4 == 1
                    ? const BorderSide(color: AppTheme.borderStrong, width: 1)
                    : BorderSide.none,
              ),
            ),
            child: val != 0
                ? Center(
                    child: Text(
                      '$val',
                      style: AppTheme.mono(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w600,
                        color: i == 0 || i == 5 ? AppTheme.accent : AppTheme.textPrimary,
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildZip() {
    return _frame(
      padding: 4,
      child: const CustomPaint(painter: _ZipVisualPainter()),
    );
  }

  /// Tango: crisp vector Sun and Moon glyphs — zero emojis.
  Widget _buildTango() {
    const layout = [
      true, false, false, true,
      false, true, true, false,
      true, false, false, true,
      false, true, true, false,
    ];
    return _frame(
      padding: 4,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 1.5,
          crossAxisSpacing: 1.5,
        ),
        itemCount: 16,
        itemBuilder: (_, i) {
          final isSun = layout[i];
          return Container(
            decoration: BoxDecoration(
              color: AppTheme.obsidianCanvas,
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.center,
            child: Icon(
              isSun ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
              size: 8.5,
              color: isSun ? AppTheme.accent : AppTheme.textPrimary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPatchable() {
    return _frame(
      padding: 5,
      child: const CustomPaint(painter: _PatchableVisualPainter()),
    );
  }
}

class _ZipVisualPainter extends CustomPainter {
  const _ZipVisualPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final cellW = s.width / 3;
    final cellH = s.height / 3;
    final points = [
      Offset(cellW * 0.5, cellH * 0.5),
      Offset(cellW * 1.5, cellH * 0.5),
      Offset(cellW * 1.5, cellH * 1.5),
      Offset(cellW * 2.5, cellH * 1.5),
      Offset(cellW * 2.5, cellH * 2.5),
    ];

    final pathPaint = Paint()
      ..color = AppTheme.accent
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], pathPaint);
    }

    final dotPaint = Paint()..color = AppTheme.textPrimary;
    for (final p in [points[0], points[2], points[4]]) {
      canvas.drawCircle(p, 5.2, dotPaint);
    }
    canvas.drawCircle(points[0], 5.2, Paint()..color = AppTheme.accent);
  }

  @override
  bool shouldRepaint(_ZipVisualPainter old) => false;
}

class _PatchableVisualPainter extends CustomPainter {
  const _PatchableVisualPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final cell = s.width / 4;
    final pieces = <(Color, List<List<int>>)>[
      (AppTheme.piecePalette[0], [[0, 0], [1, 0], [2, 0], [2, 1]]),
      (AppTheme.piecePalette[1], [[0, 1], [0, 2], [0, 3], [1, 2]]),
      (AppTheme.piecePalette[2], [[1, 3], [2, 2], [2, 3], [3, 3]]),
      (AppTheme.piecePalette[4], [[3, 0], [3, 1], [3, 2]]),
    ];

    for (final (c, coords) in pieces) {
      final paint = Paint()..color = c.withValues(alpha: 0.85);
      for (final coord in coords) {
        final r = coord[0];
        final cc = coord[1];
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cc * cell + 1, r * cell + 1, cell - 2, cell - 2),
            const Radius.circular(2.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatchableVisualPainter old) => false;
}
