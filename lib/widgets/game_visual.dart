import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Tactile miniature board previews for all 13 games (Tabletop Arcade Edition).
class GameVisual extends StatelessWidget {
  final String gameId;
  final Color color;
  final double size;
  final bool onPoster;

  const GameVisual({
    super.key,
    required this.gameId,
    this.color = AppTheme.accent,
    this.size = 64.0,
    this.onPoster = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = galleryColors(context);
    final effective = onPoster ? GalleryColors.obsidian : c;
    switch (gameId) {
      case 'tic_tac_toe':
        return _buildTicTacToe(effective);
      case 'sudoku':
        return _buildSudoku(effective);
      case '2048':
        return _build2048(effective);
      case 'memory_match':
        return _buildMemoryMatch(effective);
      case 'connect_four':
        return _buildConnectFour(effective);
      case 'minesweeper':
        return _buildMinesweeper(effective);
      case 'word_search':
        return _buildWordSearch(effective);
      case 'sliding_puzzle':
        return _buildSlidingPuzzle(effective);
      case 'checkers':
        return _buildCheckers(effective);
      case 'mini_sudoku':
        return _buildMiniSudoku(effective);
      case 'zip':
        return _buildZip(effective);
      case 'tango':
        return _buildTango(effective);
      case 'patchable':
        return _buildPatchable(effective);
      default:
        return Icon(Icons.grid_view_rounded, color: effective.bone, size: size * 0.5);
    }
  }

  Widget _plate(GalleryColors c, {required Widget child, double padding = 6}) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: onPoster
            ? const Color(0x38000000)
            : c.background,
        borderRadius: BorderRadius.circular(size * 0.19),
        border: Border.all(
          color: onPoster ? const Color(0x3DFFFFFF) : c.borderStrong,
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildTicTacToe(GalleryColors c) {
    return _plate(
      c,
      padding: 6,
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(height: 1, color: c.borderStrong),
              Container(height: 1, color: c.borderStrong),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(width: 1, color: c.borderStrong),
              Container(width: 1, color: c.borderStrong),
            ],
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Icon(Icons.close_rounded, color: c.playerA, size: size * 0.25),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: size * 0.19,
              height: size * 0.19,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.accent, width: 2),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(Icons.close_rounded, color: c.playerA, size: size * 0.25),
          ),
        ],
      ),
    );
  }

  Widget _buildSudoku(GalleryColors c) {
    final fs = (size * 0.21).clamp(7.0, 14.0);
    return _plate(
      c,
      padding: size < 44 ? 4 : 5,
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('5', style: TextStyle(fontFamily: 'MartianMono', fontSize: fs, height: 1.0, fontWeight: FontWeight.w500, color: c.accent)),
                Text('3', style: TextStyle(fontFamily: 'MartianMono', fontSize: fs, height: 1.0, color: c.bone)),
              ],
            ),
          ),
          Container(height: 1, color: c.border),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('9', style: TextStyle(fontFamily: 'MartianMono', fontSize: fs, height: 1.0, color: c.mutedText)),
                Text('7', style: TextStyle(fontFamily: 'MartianMono', fontSize: fs, height: 1.0, fontWeight: FontWeight.w500, color: c.bone)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build2048(GalleryColors c) {
    return _plate(
      c,
      padding: size < 44 ? 4 : 5,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 2.5,
        crossAxisSpacing: 2.5,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _tile(c, '2', c.surface, c.mutedText),
          _tile(c, '4', c.surfaceRaised, c.bone),
          _tile(c, '8', c.bone, c.boneInk),
          _tile(c, '16', c.accent, const Color(0xFF0E1612)),
        ],
      ),
    );
  }

  Widget _tile(GalleryColors c, String label, Color bg, Color fg) {
    final fs = (size * 0.16).clamp(6.0, 11.0);
    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3.5)),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(fontFamily: 'MartianMono', fontSize: fs, height: 1.0, fontWeight: FontWeight.w500, color: fg),
      ),
    );
  }

  Widget _buildMemoryMatch(GalleryColors c) {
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
              angle: -0.09,
              child: Container(
                width: size * 0.54,
                height: size * 0.72,
                decoration: BoxDecoration(
                  color: c.surfaceRaised,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: c.borderStrong, width: 1),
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
                width: size * 0.54,
                height: size * 0.72,
                decoration: BoxDecoration(
                  color: c.bone,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.diamond_outlined, color: c.accent, size: size * 0.27),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectFour(GalleryColors c) {
    return _plate(
      c,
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
                  color: isA ? c.playerA : (isB ? c.playerB : Colors.transparent),
                  border: Border.all(
                    color: (isA || isB) ? Colors.transparent : c.borderStrong,
                    width: 1,
                  ),
                ),
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _buildMinesweeper(GalleryColors c) {
    return _plate(
      c,
      padding: 5,
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _ms(c, '1', c.mutedText, false, false),
          _ms(c, '', c.bone, true, false),
          _ms(c, '2', c.bone, false, false),
          _ms(c, '', c.bone, false, false),
          _ms(c, '', c.playerB, false, true),
          _ms(c, '1', c.mutedText, false, false),
          _ms(c, '', c.bone, true, false),
          _ms(c, '1', c.mutedText, false, false),
          _ms(c, '', c.bone, true, false),
        ],
      ),
    );
  }

  Widget _ms(GalleryColors c, String t, Color fg, bool covered, bool flag) {
    return Container(
      decoration: BoxDecoration(
        color: flag ? c.playerB : (covered ? c.surfaceRaised : c.background),
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: flag
          ? const Icon(Icons.flag_rounded, size: 9, color: Color(0xFFFFFFFF))
          : Text(t, style: TextStyle(fontFamily: 'MartianMono', fontSize: 8.5, color: fg)),
    );
  }

  Widget _buildWordSearch(GalleryColors c) {
    return _plate(
      c,
      padding: 5,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 2,
            right: 0,
            height: size * 0.27,
            child: Container(
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['W', 'O', 'R', 'D']
                    .map((l) => Text(l, style: TextStyle(fontFamily: 'MartianMono', fontSize: (size * 0.14).clamp(5.5, 9.0), color: const Color(0xFF0E1612))))
                    .toList(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['A', 'M', 'P', 'K']
                    .map((l) => Text(l, style: TextStyle(fontFamily: 'MartianMono', fontSize: 8.5, color: c.mutedText)))
                    .toList(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['L', 'I', 'N', 'E']
                    .map((l) => Text(l, style: TextStyle(fontFamily: 'MartianMono', fontSize: 8.5, color: c.bone)))
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlidingPuzzle(GalleryColors c) {
    return _plate(
      c,
      padding: 5,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _sp(c, '1', true),
          _sp(c, '2', true),
          _sp(c, '3', false),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: c.border, width: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sp(GalleryColors c, String n, bool ok) {
    return Container(
      decoration: BoxDecoration(
        color: ok ? c.bone : c.surfaceRaised,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        n,
        style: TextStyle(fontFamily: 'MartianMono', fontSize: 10, fontWeight: FontWeight.w500, color: ok ? c.boneInk : c.bone),
      ),
    );
  }

  Widget _buildCheckers(GalleryColors c) {
    return _plate(
      c,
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
                      color: isDark ? c.surfaceRaised : c.background,
                      padding: const EdgeInsets.all(2.5),
                      child: (isP1 || isP2)
                          ? Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isP1 ? c.playerB : c.playerA,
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

  Widget _buildMiniSudoku(GalleryColors c) {
    const sample = [1, 0, 3, 0, 0, 2, 0, 4, 3, 0, 1, 0, 0, 4, 0, 2];
    return _plate(
      c,
      padding: 4,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
        itemCount: 16,
        itemBuilder: (_, i) {
          final val = sample[i];
          return Container(
            decoration: BoxDecoration(
              border: Border(
                right: i % 4 == 1 ? BorderSide(color: c.borderStrong, width: 1) : BorderSide.none,
                bottom: i ~/ 4 == 1 ? BorderSide(color: c.borderStrong, width: 1) : BorderSide.none,
              ),
            ),
            child: val != 0
                ? Center(
                    child: Text(
                      '$val',
                      style: TextStyle(fontFamily: 'MartianMono', fontSize: 7.5, color: i == 0 || i == 5 ? c.accent : c.bone),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildZip(GalleryColors c) {
    return _plate(c, padding: 4, child: CustomPaint(painter: _ZipVisualPainter(c)));
  }

  Widget _buildTango(GalleryColors c) {
    const layout = [
      true, false, false, true,
      false, true, true, false,
      true, false, false, true,
      false, true, true, false,
    ];
    return _plate(
      c,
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
              color: c.surface,
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.center,
            child: Icon(
              isSun ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
              size: (size * 0.145).clamp(5.5, 11.0),
              color: isSun ? c.warning : c.bone,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPatchable(GalleryColors c) {
    return _plate(c, padding: 5, child: CustomPaint(painter: _PatchableVisualPainter(c)));
  }
}

class _ZipVisualPainter extends CustomPainter {
  final GalleryColors c;
  const _ZipVisualPainter(this.c);

  @override
  void paint(Canvas canvas, Size s) {
    final cw = s.width / 3;
    final ch = s.height / 3;
    final pts = [
      Offset(cw * 0.5, ch * 0.5),
      Offset(cw * 1.5, ch * 0.5),
      Offset(cw * 1.5, ch * 1.5),
      Offset(cw * 2.5, ch * 1.5),
      Offset(cw * 2.5, ch * 2.5),
    ];
    final p = Paint()
      ..color = c.accent
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < pts.length - 1; i++) {
      canvas.drawLine(pts[i], pts[i + 1], p);
    }
    for (final pt in [pts[0], pts[2], pts[4]]) {
      canvas.drawCircle(pt, 4.5, Paint()..color = pt == pts[0] ? c.accent : c.bone);
    }
  }

  @override
  bool shouldRepaint(_ZipVisualPainter old) => old.c != c;
}

class _PatchableVisualPainter extends CustomPainter {
  final GalleryColors c;
  const _PatchableVisualPainter(this.c);

  @override
  void paint(Canvas canvas, Size s) {
    final cell = s.width / 4;
    final pieces = <(Color, List<List<int>>)>[
      (c.accent, [[0, 0], [1, 0], [2, 0], [2, 1]]),
      (c.bone, [[0, 1], [0, 2], [0, 3], [1, 2]]),
      (c.success, [[1, 3], [2, 2], [2, 3], [3, 3]]),
      (c.mutedText, [[3, 0], [3, 1], [3, 2]]),
    ];
    for (final (col, coords) in pieces) {
      final paint = Paint()..color = col;
      for (final coord in coords) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(coord[1] * cell + 0.8, coord[0] * cell + 0.8, cell - 1.6, cell - 1.6),
            const Radius.circular(2.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatchableVisualPainter old) => old.c != c;
}
