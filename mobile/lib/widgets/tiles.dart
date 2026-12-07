// The arrow tiles, in the physical pieces' colors (web/components/glyph.tsx), and the program strip
// they make: 18 slots in rows of 6, like the toy's instruction row.
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';

// Each direction has its own color, so children who can't read yet can still tell them apart.
const tileColors = {
  'atas': AppColors.purple,
  'bawah': AppColors.pink,
  'kiri': AppColors.blue,
  'kanan': AppColors.orange,
};
const tileLabels = {'atas': 'Atas', 'bawah': 'Bawah', 'kiri': 'Kiri', 'kanan': 'Kanan'};
const _angles = {'kanan': 0.0, 'bawah': pi / 2, 'kiri': pi, 'atas': -pi / 2};

// The ink arrow pointing the way the tile moves, drawn like the web's 38-unit SVG.
class ArrowGlyph extends StatelessWidget {
  const ArrowGlyph(this.command, {super.key, required this.size});

  final String command;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ArrowPainter(_angles[command]!));
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.angle);

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 38;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle);
    canvas.scale(unit);
    final arrow = Path()
      ..moveTo(-13, 0)
      ..lineTo(11, 0)
      ..moveTo(1, -10)
      ..lineTo(11, 0)
      ..lineTo(1, 10);
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.ink,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.angle != angle;
}

// The program as tiles, filled left to right. `slots` shows all 18 places (empty ones as outlines),
// `active` rings the tile the replay is running. Information, not buttons: flat, no shadow.
class ProgramStrip extends StatelessWidget {
  const ProgramStrip(this.program, {super.key, this.tileSize = 36, this.slots = true, this.active});

  final List<String> program;
  final double tileSize;
  final bool slots;
  final int? active;

  static const gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final count = slots ? maxTiles : program.length;
    final columns = count.clamp(1, 6);
    return Semantics(
      label: program.isEmpty
          ? 'Program kosong'
          : 'Program ${program.length} keping: ${program.map((c) => tileLabels[c]).join(', ')}',
      excludeSemantics: true,
      child: SizedBox(
        // Wraps after 6, like the toy's rows; a shorter program is only as wide as its tiles, so it centers.
        width: tileSize * columns + gap * (columns - 1),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                width: tileSize,
                height: tileSize,
                alignment: Alignment.center,
                decoration: i < program.length
                    ? BoxDecoration(
                        color: tileColors[program[i]],
                        borderRadius: BorderRadius.circular(tileSize / 4),
                        border: Border.all(
                          color: i == active ? AppColors.purpleDeep : AppColors.ink,
                          width: i == active ? 4 : 2,
                        ),
                      )
                    : BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(tileSize / 4),
                        border: Border.all(color: AppColors.line, width: 2),
                      ),
                child: i < program.length ? ArrowGlyph(program[i], size: tileSize * 0.62) : null,
              ),
          ],
        ),
      ),
    );
  }
}

// A loose arrow piece like the toy's (ink edge, hard shadow, no label). Decoration only: the splash,
// the Beranda header and empty screens.
class ToyTile extends StatelessWidget {
  const ToyTile(this.command, {super.key, this.size = 48});

  final String command;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tileColors[command],
        borderRadius: BorderRadius.circular(Radii.tile * size / 64),
        border: Border.all(color: AppColors.ink, width: Lift.edgeWidth),
        boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, Lift.shadowOffset))],
      ),
      child: Center(child: ArrowGlyph(command, size: size * 0.54)),
    );
  }
}
