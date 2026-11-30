import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guru/api.dart';
import 'package:guru/auth.dart';
import 'package:guru/models.dart';
import 'package:guru/screens/enter_answer.dart';
import 'package:guru/screens/result.dart';
import 'package:guru/widgets/board.dart';
import 'package:guru/widgets/verdict.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// Start (0, 5), star (2, 5), a rock at (1, 4).
final level = Level(
  id: 7,
  title: 'Ke bintang',
  hint: '',
  startX: 0,
  startY: 5,
  targetX: 2,
  targetY: 5,
  obstacles: [(x: 1, y: 4)],
  optimalTiles: 2,
  editionName: 'Set Hutan',
  color: 'green',
);

// A POST /attempts answer, as the server sends it.
Map<String, dynamic> attemptJson({
  String outcome = 'success',
  bool isOptimal = true,
  List<String> program = const ['kanan', 'kanan'],
  List<List<int>> cells = const [
    [1, 5],
    [2, 5],
  ],
  int? collisionAt,
}) => {
  'id': 40,
  'student_id': 5,
  'level_id': 7,
  'program': program,
  'tiles_used': program.length,
  'optimal_tiles': 2,
  'outcome': outcome,
  'is_optimal': isOptimal,
  'created_at': '2026-12-09T03:30:00.000Z',
  'steps': [
    for (final (i, cell) in cells.indexed)
      {
        'pose': {'x': cell[0], 'y': cell[1], 'dir': 1},
        'at': i,
      },
  ],
  'collision_at': collisionAt,
};

Attempt attempt({
  String outcome = 'success',
  bool isOptimal = true,
  List<String> program = const ['kanan', 'kanan'],
  List<List<int>> cells = const [
    [1, 5],
    [2, 5],
  ],
  int? collisionAt,
}) => Attempt.fromJson(
  attemptJson(outcome: outcome, isOptimal: isOptimal, program: program, cells: cells, collisionAt: collisionAt),
);

// The smallest phone the app is designed for.
void useSmallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpEnterAnswer(WidgetTester tester, MockClient client) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: AuthState(Api('http://test', client: client)),
      child: MaterialApp(
        home: EnterAnswerScreen(
          level: level,
          students: [
            Student(id: 5, name: 'Rani'),
            Student(id: 6, name: 'Budi'),
          ],
        ),
      ),
    ),
  );
}

Future<void> tapArrow(WidgetTester tester, String label, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pump();
  }
}

void main() {
  test('the program: at most 18 tiles, undo removes the last, clear empties it', () {
    final program = ProgramState();
    for (var i = 0; i < 20; i++) {
      program.add(i.isEven ? 'atas' : 'kanan');
    }
    expect(program.value.length, maxTiles);
    expect(program.full, isTrue);
    program.undo();
    expect(program.value.length, 17);
    expect(program.value.last, 'atas'); // the 18th (kanan) went
    program.clear();
    expect(program.value, isEmpty);
    program.undo(); // nothing to undo: no error
    expect(program.value, isEmpty);
  });

  test('POST /attempts: steps and the collision tile', () {
    final hit = attempt(
      outcome: 'collision',
      isOptimal: false,
      program: ['kanan', 'atas'],
      cells: [
        [1, 5],
      ],
      collisionAt: 1,
    );
    expect(hit.steps, [(x: 1, y: 5, dir: 1, at: 0)]);
    expect(hit.collisionAt, 1);
    expect(hit.program, ['kanan', 'atas']);
    expect(hit.createdAt, DateTime.utc(2026, 12, 9, 3, 30).toLocal());
  });

  test('a history row: no steps, with the level title', () {
    final row = Attempt.fromJson(
      {...attemptJson(), 'level_title': 'Ke bintang'}..removeWhere((key, _) => key == 'steps' || key == 'collision_at'),
    );
    expect(row.levelTitle, 'Ke bintang');
    expect(row.steps, isEmpty);
    expect(row.collisionAt, isNull);
  });

  test('the verdict text for each outcome', () {
    expect(verdictText(attempt(), level), 'Hore! Berhasil dengan keping paling sedikit (2 keping).');
    expect(
      verdictText(
        attempt(
          isOptimal: false,
          program: ['atas', 'kanan', 'kanan', 'bawah'],
          cells: [
            [0, 4],
            [1, 4],
            [2, 4],
            [2, 5],
          ],
        ),
        level,
      ),
      'Berhasil! 4 keping (paling sedikit: 2).',
    );
    expect(
      verdictText(
        attempt(
          outcome: 'collision',
          isOptimal: false,
          program: ['atas', 'kanan'],
          cells: [
            [0, 4],
          ],
          collisionAt: 1,
        ),
        level,
      ),
      'Ups, ada rintangan di keping ke-2.',
    );
    expect(
      verdictText(
        attempt(
          outcome: 'incomplete',
          isOptimal: false,
          program: ['kanan'],
          cells: [
            [1, 5],
          ],
        ),
        level,
      ),
      'Belum sampai bintang.',
    );
    // Stood on the star and walked on.
    expect(
      verdictText(
        attempt(
          outcome: 'incomplete',
          isOptimal: false,
          program: ['kanan', 'kanan', 'kanan'],
          cells: [
            [1, 5],
            [2, 5],
            [3, 5],
          ],
        ),
        level,
      ),
      'Kelewatan! Satwa harus berhenti tepat di bintang.',
    );
  });

  test('the replay rings each moving tile, then the one that hit something', () {
    final replay = Replay(
      level,
      attempt(
        outcome: 'collision',
        isOptimal: false,
        program: ['kanan', 'atas'],
        cells: [
          [1, 5],
        ],
        collisionAt: 1,
      ),
    );
    expect(replay.duration, const Duration(milliseconds: Replay.stepMs + Replay.wobbleMs));
    expect(replay.activeAt(0), 0);
    expect(replay.activeAt(Replay.stepMs + 1), 1);
  });

  testWidgets('the answer screen fits 360×640 and the pad stops at 18', (tester) async {
    useSmallPhone(tester);
    await pumpEnterAnswer(tester, MockClient((_) async => http.Response('{}', 500)));
    expect(tester.takeException(), isNull); // no overflow

    await tapArrow(tester, 'Tambah keping Atas', 19);
    expect(find.text('18/18'), findsOneWidget);
    expect(find.text('Penuh'), findsOneWidget);

    await tester.tap(find.text('Hapus satu'));
    await tester.pump();
    expect(find.text('17/18'), findsOneWidget);
  });

  testWidgets('a failed save keeps the program on screen and offers a retry', (tester) async {
    useSmallPhone(tester);
    final sent = <Map<String, dynamic>>[];
    await pumpEnterAnswer(
      tester,
      MockClient((request) async {
        sent.add(jsonDecode(request.body) as Map<String, dynamic>);
        throw http.ClientException('offline');
      }),
    );

    await tapArrow(tester, 'Tambah keping Kanan', 2);
    await tester.tap(find.text('Simpan jawaban'));
    await tester.pump();
    await tester.pump();

    expect(sent.single, {
      'student_id': 5,
      'level_id': 7,
      'program': ['kanan', 'kanan'],
    });
    expect(find.text('Belum tersimpan. $noConnectionMessage'), findsOneWidget);
    expect(find.text('2/18'), findsOneWidget);
    expect(find.text('Coba simpan lagi'), findsOneWidget);
  });

  testWidgets('Hasil: Lewati jumps to the verdict, then on to the next child', (tester) async {
    useSmallPhone(tester);
    AfterResult? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => chosen = await Navigator.of(context).push<AfterResult>(
              MaterialPageRoute(
                builder: (_) =>
                    ResultScreen(level: level, attempt: attempt(), studentName: 'Rani', nextStudentName: 'Budi'),
              ),
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // the route is in, the replay still running
    expect(tester.takeException(), isNull);
    expect(find.text('Program berjalan…'), findsOneWidget);
    // A 5 s stall (one long frame) pauses the replay instead of jumping it to the end.
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Program berjalan…'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pump();
    expect(find.text('Hore! Berhasil dengan keping paling sedikit (2 keping).'), findsOneWidget);

    await tester.tap(find.text('Anak berikutnya: Budi'));
    await tester.pumpAndSettle();
    expect(chosen, AfterResult.next);
  });
}
