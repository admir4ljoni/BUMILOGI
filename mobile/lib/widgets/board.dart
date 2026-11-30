// The 6×6 board, drawn like the website's canvas (web/components/coding-board.tsx `draw`), so the
// picture in the app matches the physical toy and the site.
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';

const boardSize = 6;

// Draws the board with the pawn at (x, y), which may be between cells while it slides.
// `angle` is in degrees (0 = facing up), `bump` nudges the pawn by a fraction of a cell (the
// collision wobble) and `confetti` is the success burst, both only during a replay.
void paintBoard(
  Canvas canvas,
  Size size,
  Level level, {
  required double x,
  required double y,
  double angle = 0,
  Offset bump = Offset.zero,
  List<Particle> confetti = const [],
}) {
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

  // Pawn: a token in the edition color, nose pointing where it faces.
  final r = cell * 0.32;
  canvas.save();
  canvas.translate((x + bump.dx + 0.5) * cell, (y + bump.dy + 0.5) * cell);
  canvas.rotate(angle * pi / 180);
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

  for (final c in confetti) {
    canvas.save();
    canvas.translate(c.x * unit, c.y * unit);
    canvas.rotate(c.turn);
    canvas.drawRect(Rect.fromLTWH(-9 * unit, -5 * unit, 18 * unit, 10 * unit), fill..color = c.color);
    canvas.restore();
  }
}

// The level's board with the pawn on its start cell, facing up.
class BoardPainter extends CustomPainter {
  const BoardPainter(this.level);

  final Level level;

  @override
  void paint(Canvas canvas, Size size) =>
      paintBoard(canvas, size, level, x: level.startX.toDouble(), y: level.startY.toDouble());

  // Levels never change after loading, so a list's thumbnails don't repaint when it scrolls or rebuilds.
  @override
  bool shouldRepaint(BoardPainter oldDelegate) => oldDelegate.level != level;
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

String boardDescription(Level level) =>
    'Papan 6×6: pion di kolom ${level.startX + 1} baris ${level.startY + 1}, '
    'bintang di kolom ${level.targetX + 1} baris ${level.targetY + 1}, ${level.obstacles.length} rintangan.';

// The board as a square picture. `framed` gives it the web's white frame (3 px ink edge, 10 px
// hard shadow); thumbnails in lists go without, since the board there is information, not a button.
class BoardView extends StatelessWidget {
  const BoardView(this.level, {super.key, this.framed = true, this.painter});

  final Level level;
  final bool framed;
  final CustomPainter? painter; // a ReplayPainter on Hasil; the still board otherwise

  @override
  Widget build(BuildContext context) {
    final board = Semantics(
      label: boardDescription(level),
      image: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(child: CustomPaint(painter: painter ?? BoardPainter(level))),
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

// ----- the replay on Hasil -----

class Particle {
  const Particle(this.x, this.y, this.turn, this.color);

  final double x; // in the web's 960 px board units
  final double y;
  final double turn; // radians
  final Color color;
}

// The replay's timeline: the pawn slides through the server's `steps`, then wobbles on a collision
// or bursts confetti on a success. Every moment is a function of the time since the start, so a
// painter can draw any frame and "Lewati" just jumps to the end.
class Replay {
  Replay(this.level, this.attempt) {
    var angle = 0.0; // the pawn starts facing up
    for (final step in attempt.steps) {
      // Turn the short way round: from left (270°) to up is +90°, not -270°.
      angle += (step.dir * 90 - angle + 180) % 360 - 180;
      _angles.add(angle);
    }
    if (attempt.outcome == 'success') {
      // Fixed seed: the same answer always gets the same burst.
      final random = Random(attempt.id);
      final cx = (level.targetX + 0.5) * 160;
      final cy = (level.targetY + 0.5) * 160;
      for (var i = 0; i < 90; i++) {
        final t = random.nextDouble() * pi * 2;
        final v = 8 + random.nextDouble() * 14;
        _confetti.add((
          x: cx,
          y: cy,
          vx: cos(t) * v,
          vy: sin(t) * v - 10,
          turn: random.nextDouble() * 6,
          color: _confettiColors[i % 5],
        ));
      }
    }
  }

  static const stepMs = 450; // the web board's normal speed, slow enough for a child to follow
  static const wobbleMs = 600;
  static const confettiMs = 1400;
  static const _confettiColors = [
    AppColors.orange,
    AppColors.purple,
    AppColors.green,
    AppColors.yellow,
    AppColors.pink,
  ];

  final Level level;
  final Attempt attempt;
  final _angles = <double>[];
  final _confetti = <({double x, double y, double vx, double vy, double turn, Color color})>[];

  int get _endMs => switch (attempt.outcome) {
    'collision' => wobbleMs,
    'success' => confettiMs,
    _ => 0,
  };

  Duration get duration => Duration(milliseconds: attempt.steps.length * stepMs + _endMs);

  // The tile to highlight in the strip at `ms`: the one moving the pawn, then the one that hit
  // something (kept, to show where it went wrong).
  int? activeAt(double ms) {
    final i = ms ~/ stepMs;
    if (i < attempt.steps.length) return attempt.steps[i].at;
    return attempt.collisionAt;
  }

  void paint(Canvas canvas, Size size, double ms) {
    final steps = attempt.steps;
    final i = ms ~/ stepMs;
    if (i < steps.length) {
      // Slide from the previous cell with an ease-out, like the web board.
      final k = 1 - pow(1 - (ms - i * stepMs) / stepMs, 3).toDouble();
      final fromX = i == 0 ? level.startX : steps[i - 1].x;
      final fromY = i == 0 ? level.startY : steps[i - 1].y;
      final fromAngle = i == 0 ? 0.0 : _angles[i - 1];
      paintBoard(
        canvas,
        size,
        level,
        x: fromX + (steps[i].x - fromX) * k,
        y: fromY + (steps[i].y - fromY) * k,
        angle: fromAngle + (_angles[i] - fromAngle) * k,
      );
      return;
    }

    final x = (steps.isEmpty ? level.startX : steps.last.x).toDouble();
    final y = (steps.isEmpty ? level.startY : steps.last.y).toDouble();
    final angle = steps.isEmpty ? 0.0 : _angles.last;
    final k = _endMs == 0 ? 1.0 : ((ms - steps.length * stepMs) / _endMs).clamp(0.0, 1.0);
    var bump = Offset.zero;
    var confetti = const <Particle>[];
    if (attempt.collisionAt != null) {
      // Bounce toward the blocked cell three times, smaller each time.
      final toward = _delta[attempt.program[attempt.collisionAt!]]!;
      bump = toward * (0.18 * (sin(k * pi * 3)).abs() * (1 - k));
    } else if (k < 1 && _confetti.isNotEmpty) {
      final t = k * 60; // frames at 60 fps, the web's numbers
      confetti = [
        for (final p in _confetti) Particle(p.x + p.vx * t, p.y + p.vy * t + 0.35 * t * t, p.turn + t * 0.2, p.color),
      ];
    }
    paintBoard(canvas, size, level, x: x, y: y, angle: angle, bump: bump, confetti: confetti);
  }

  static const _delta = {'atas': Offset(0, -1), 'bawah': Offset(0, 1), 'kiri': Offset(-1, 0), 'kanan': Offset(1, 0)};
}

// Repaints from the replay's elapsed time through `repaint:`, so animation frames repaint only the
// board and never rebuild the screen.
class ReplayPainter extends CustomPainter {
  ReplayPainter(this.replay, this.elapsedMs) : super(repaint: elapsedMs);

  final Replay replay;
  final ValueListenable<double> elapsedMs; // below 0 = still on the start cell

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size); // confetti flies off the board; keep it inside the frame
    replay.paint(canvas, size, max(elapsedMs.value, 0));
  }

  @override
  bool shouldRepaint(ReplayPainter oldDelegate) => oldDelegate.replay != replay;
}
