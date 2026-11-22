import 'package:flutter_test/flutter_test.dart';
import 'package:guru/models.dart';
import 'package:guru/widgets/board.dart';
import 'package:material_ui/material_ui.dart';

Level level({String color = 'green'}) => Level(
  id: 1,
  title: 'Uji',
  hint: '',
  startX: 0,
  startY: 5,
  targetX: 5,
  targetY: 0,
  obstacles: [(x: 2, y: 2)],
  optimalTiles: 10,
  editionName: 'Set Hutan',
  color: color,
);

void main() {
  testWidgets('the board draws at thumbnail and full size and describes itself', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            SizedBox(width: 84, child: BoardView(level(), framed: false)),
            SizedBox(width: 320, child: BoardView(level(color: 'unknown'))),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.bySemanticsLabel('Papan 6×6: pion di kolom 1 baris 6, bintang di kolom 6 baris 1, 1 rintangan.'),
      findsNWidgets(2),
    );
  });

  test('repaints only for another level', () {
    final same = level();
    expect(BoardPainter(same).shouldRepaint(BoardPainter(same)), isFalse);
    expect(BoardPainter(same).shouldRepaint(BoardPainter(level())), isTrue);
  });
}
