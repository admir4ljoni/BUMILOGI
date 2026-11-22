// The 6×6 board, drawn like the website's canvas (web/components/coding-board.tsx `draw`), so the
// picture in the app matches the physical toy and the site.
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';

const boardSize = 6;

class BoardPainter extends CustomPainter {
  const BoardPainter(this.level);

  final Level level;

  @override
  void paint(Canvas canvas, Size size) {
    // The web draws on a 960 px canvas; scale its numbers so thumbnails look the same, only smaller.
    final unit = size.width / 960;
    final cell = size.width / boardSize;
    final inset = 6 * unit;

    RRect cellRect(int x, int y, [double dy = 0]) => RRect.fromRectAndRadius(
      Rect.fromLTWH(x * cell + inset, y * cell + inset + dy * unit, cell - inset * 2, cell - inset * 2),
      Radius.circular(22 * unit),
    );

    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    for (var y = 0; y < boardSize; y++) {
      for (var x = 0; x < boardSize; x++) {
        canvas.drawRRect(cellRect(x, y), fill..color = AppColors.cream);
        canvas.drawRRect(
          cellRect(x, y),
          stroke
            ..color = AppColors.line
            ..strokeWidth = 2 * unit,
        );
      }
    }

    // Target: a yellow cell with an ink-outlined star.
    canvas.drawRRect(cellRect(level.targetX, level.targetY), fill..color = AppColors.yellow);
    canvas.drawPath(
      _star(Offset((level.targetX + 0.5) * cell, (level.targetY + 0.5) * cell), cell * 0.28),
      stroke
        ..color = AppColors.ink
        ..strokeWidth = 6 * unit,
    );

    // Obstacles: a sand block with a darker side below it, for a 3D-ish look.
    for (final o in level.obstacles) {
      canvas.drawRRect(cellRect(o.x, o.y, 10), fill..color = AppColors.ink.withValues(alpha: 0.28));
      canvas.drawRRect(cellRect(o.x, o.y, -4), fill..color = AppColors.sand);
      canvas.drawRRect(
        cellRect(o.x, o.y, -4),
        stroke
          ..color = AppColors.ink.withValues(alpha: 0.35)
          ..strokeWidth = 3 * unit,
      );
    }

    // Pawn: a token in the edition color, facing up at the start, nose pointing where it faces.
    final r = cell * 0.32;
    canvas.save();
    canvas.translate((level.startX + 0.5) * cell, (level.startY + 0.5) * cell);
    final nose = Path()
      ..moveTo(-r * 0.45, -r * 0.8)
      ..lineTo(0, -r * 1.35)
      ..lineTo(r * 0.45, -r * 0.8)
      ..close();
    canvas.drawPath(nose, fill..color = AppColors.ink);
    canvas.drawCircle(Offset.zero, r, fill..color = editionColor(level.color));
    canvas.drawCircle(
      Offset.zero,
      r,
      stroke
        ..color = AppColors.ink
        ..strokeWidth = 6 * unit,
    );
    canvas.drawCircle(Offset(-r * 0.36, -r * 0.3), r * 0.13, fill..color = AppColors.ink);
    canvas.drawCircle(Offset(r * 0.36, -r * 0.3), r * 0.13, fill);
    canvas.restore();
  }

  Path _star(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isOdd ? radius * 0.45 : radius;
      final angle = pi / 5 * i - pi / 2;
      final point = center + Offset(r * cos(angle), r * sin(angle));
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  // Levels never change after loading, so a list's thumbnails don't repaint when it scrolls or rebuilds.
  @override
  bool shouldRepaint(BoardPainter oldDelegate) => oldDelegate.level != level;
}

String boardDescription(Level level) =>
    'Papan 6×6: pion di kolom ${level.startX + 1} baris ${level.startY + 1}, '
    'bintang di kolom ${level.targetX + 1} baris ${level.targetY + 1}, ${level.obstacles.length} rintangan.';

// The board as a square picture. `framed` gives it the web's white frame (3 px ink edge, 10 px
// hard shadow); thumbnails in lists go without, since the board there is information, not a button.
class BoardView extends StatelessWidget {
  const BoardView(this.level, {super.key, this.framed = true});

  final Level level;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final board = Semantics(
      label: boardDescription(level),
      image: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(child: CustomPaint(painter: BoardPainter(level))),
      ),
    );
    if (!framed) return board;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10), // room for the shadow
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: AppColors.ink, width: 3),
          boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 10))],
        ),
        child: board,
      ),
    );
  }
}
