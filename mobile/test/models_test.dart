import 'package:flutter_test/flutter_test.dart';
import 'package:guru/models.dart';
import 'package:guru/screens/level_picker.dart';

// Rows as the API sends them (docs/MOBILE_PLAN.md "Teacher API").
final publishedRow = {
  'id': 7,
  'title': 'Jalan ke kolam',
  'hint': 'Belok di batu kedua.',
  'start_x': 1,
  'start_y': 5,
  'target_x': 4,
  'target_y': 0,
  'obstacles': [
    [2, 3],
    [4, 4],
  ],
  'optimal_tiles': 6,
  'solution': ['atas', 'atas', 'kanan'],
  'published_at': '2026-12-07',
  'edition_name': 'Set Samudra',
  'color': 'blue',
};

void main() {
  test('a published level, with its obstacles as (x, y) cells', () {
    final level = Level.fromJson(publishedRow);
    expect(level.id, 7);
    expect((level.startX, level.startY, level.targetX, level.targetY), (1, 5, 4, 0));
    expect(level.obstacles, [(x: 2, y: 3), (x: 4, y: 4)]);
    expect(level.optimalTiles, 6);
    expect(level.color, 'blue');
    expect(level.publishedAt, DateTime(2026, 12, 7));
  });

  test('an assignment row: its id is the assignment, level_id the level', () {
    final assignment = Assignment.fromJson({
      ...publishedRow,
      'published_at': null, // assignment rows have no publishing date
      'id': 31,
      'level_id': 7,
      'hint': null,
      'obstacles': <Object>[],
      'created_at': '2026-12-08T03:00:00.000Z',
    });
    expect(assignment.id, 31);
    expect(assignment.level.id, 7);
    expect(assignment.level.hint, '');
    expect(assignment.level.obstacles, isEmpty);
    expect(assignment.level.publishedAt, isNull);
  });

  test('classrooms and students', () {
    final listed = Classroom.fromJson({'id': 1, 'name': 'TK B', 'created_at': '2026-12-01', 'student_count': 12});
    expect((listed.name, listed.studentCount), ('TK B', 12));
    // POST/PUT return the plain row without a count.
    expect(Classroom.fromJson({'id': 2, 'name': 'TK A', 'teacher_id': 'u1'}).studentCount, 0);
    final student = Student.fromJson({'id': 5, 'classroom_id': 1, 'name': 'Rani', 'created_at': '2026-12-01'});
    expect((student.id, student.name), (5, 'Rani'));
  });

  test('levels published since Monday are "Minggu ini", older ones show their date', () {
    final wednesday = DateTime(2026, 12, 9, 14, 30);
    expect(levelGroupLabel(DateTime(2026, 12, 9), wednesday), 'Minggu ini');
    expect(levelGroupLabel(DateTime(2026, 12, 7), wednesday), 'Minggu ini'); // Monday
    expect(levelGroupLabel(DateTime(2026, 12, 6), wednesday), 'Minggu, 6 Desember 2026');
    expect(levelGroupLabel(DateTime(2026, 11, 30), wednesday), 'Senin, 30 November 2026');
  });
}
