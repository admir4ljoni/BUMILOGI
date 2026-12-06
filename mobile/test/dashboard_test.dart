import 'package:flutter_test/flutter_test.dart';
import 'package:guru/models.dart';
import 'package:guru/screens/dashboard.dart';

import 'progress_test.dart' show progressJson;

void main() {
  test('Beranda adds up every class and counts the last 7 days, today last', () {
    final classrooms = [
      Classroom(id: 1, name: 'TK B Melati', studentCount: 3),
      Classroom(id: 2, name: 'TK A Mawar', studentCount: 2), // its progress hasn't loaded
    ];
    final stats = DashboardStats.from(classrooms, {1: Progress.fromJson(progressJson)}, DateTime(2026, 12, 9, 9));

    expect(stats.classrooms, 2);
    expect(stats.students, 5);
    expect(stats.attempts, 3);
    // Rani solved 1 of 2, Budi 0 of 1: 1 of 3 answers, not the class's average of children (0.25).
    expect(stats.solved, 1);
    expect(stats.solvedRate, closeTo(1 / 3, 1e-9));
    // 9 Dec is today; 2 Dec is 7 days ago, just outside the week.
    expect(stats.lastWeek, [0, 0, 0, 0, 0, 0, 2]);
    expect(stats.today, 2);
  });

  test('no classes and no answers: zeros, and no rate rather than 0 %', () {
    final stats = DashboardStats.from([], {}, DateTime(2026, 12, 10));
    expect(stats.attempts, 0);
    expect(stats.solvedRate, isNull);
    expect(stats.lastWeek, List.filled(7, 0));
  });
}
