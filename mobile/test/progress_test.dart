import 'package:flutter_test/flutter_test.dart';
import 'package:guru/models.dart';
import 'package:guru/screens/progress.dart';

// GET /classrooms/:id/progress as web/lib/research.ts builds it: Rani solved 1 of 2, Budi hit an
// obstacle once (so no efficiency), Sari has no attempts (every rate null).
final progressJson = {
  'students': [
    {
      'id': 5,
      'name': 'Rani',
      'overall': {'attempts': 2, 'solved_rate': 0.5, 'efficiency': 0.75},
      'first': {'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      'latest': {'attempts': 1, 'solved_rate': 1, 'efficiency': 0.75},
      'by_day': [
        {'date': '2026-12-02', 'attempts': 1, 'solved_rate': 0, 'efficiency': null},
        {'date': '2026-12-09', 'attempts': 1, 'solved_rate': 1, 'efficiency': 0.75},
      ],
    },
    {
      'id': 6,
      'name': 'Budi',
      'overall': {'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      'first': {'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      'latest': {'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      'by_day': [
        {'date': '2026-12-09', 'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      ],
    },
    {
      'id': 7,
      'name': 'Sari',
      'overall': {'attempts': 0, 'solved_rate': null, 'efficiency': null},
      'first': {'attempts': 0, 'solved_rate': null, 'efficiency': null},
      'latest': {'attempts': 0, 'solved_rate': null, 'efficiency': null},
      'by_day': <Object>[],
    },
  ],
  'class': {
    'overall': {'attempts': 3, 'solved_rate': 0.25, 'efficiency': 0.75},
    'first': {'attempts': 2, 'solved_rate': 0, 'efficiency': null},
    'latest': {'attempts': 2, 'solved_rate': 0.5, 'efficiency': 0.75},
    'by_day': [
      {'date': '2026-12-02', 'attempts': 1, 'solved_rate': 0, 'efficiency': null},
      {'date': '2026-12-09', 'attempts': 2, 'solved_rate': 0.5, 'efficiency': 0.75},
    ],
  },
};

void main() {
  final progress = Progress.fromJson(progressJson);
  final rani = progress.students[0];
  final budi = progress.students[1];

  test('progress parses, with null rates kept null (not 0)', () {
    expect(progress.classroom.id, 0);
    expect(progress.classroom.overall.attempts, 3);
    expect(progress.classroom.first.efficiency, isNull);
    expect(progress.classroom.latest.solvedRate, 0.5);
    // JSON integers (0, 1) come in as doubles.
    expect(rani.latest.solvedRate, 1.0);
    expect(rani.byDay.map((d) => d.date), [DateTime(2026, 12, 2), DateTime(2026, 12, 9)]);
    expect(rani.byDay.first.summary.efficiency, isNull);
    final sari = progress.students[2];
    expect((sari.name, sari.overall.solvedRate, sari.overall.efficiency), ('Sari', null, null));
    expect(sari.byDay, isEmpty);
  });

  test('"x dari 10" says 0 and 10 only when exact', () {
    expect(outOfTen(0.7), '7 dari 10');
    expect(outOfTen(0.96), '9 dari 10');
    expect(outOfTen(0.02), '1 dari 10');
    expect((outOfTen(0), outOfTen(1)), ('0 dari 10', '10 dari 10'));
  });

  test('one sentence under each chart', () {
    expect(overallReading(progress.classroom), 'Rata-rata kelas: 3 dari 10 percobaan berhasil (3 percobaan).');
    expect(overallReading(rani), 'Rani: 5 dari 10 percobaan berhasil (2 percobaan).');
    expect(
      firstVsLatestReading(progress.classroom),
      'Percobaan terakhir di tiap level: 5 dari 10 berhasil, naik dari 0 dari 10 di percobaan pertama.',
    );
    expect(firstVsLatestReading(budi), 'Percobaan pertama dan terakhir di tiap level sama: 0 dari 10 berhasil.');
    expect(
      byDayReading(rani),
      'Hari terakhir (9 Desember): 10 dari 10 berhasil, dibanding 0 dari 10 di hari pertama (2 Desember).',
    );
    expect(byDayReading(budi), 'Baru ada data dari 1 hari (9 Desember): 0 dari 10 percobaan berhasil.');
  });
}
