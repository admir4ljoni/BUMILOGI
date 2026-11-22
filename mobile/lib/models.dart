// The API's rows as plain Dart classes. Field names follow the API's snake_case JSON.

class Classroom {
  Classroom({required this.id, required this.name, required this.studentCount});

  factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
    id: json['id'] as int,
    name: json['name'] as String,
    // POST/PUT return the bare row, without the count.
    studentCount: json['student_count'] as int? ?? 0,
  );

  final int id;
  final String name;
  final int studentCount;
}

class Student {
  Student({required this.id, required this.name});

  factory Student.fromJson(Map<String, dynamic> json) => Student(id: json['id'] as int, name: json['name'] as String);

  final int id;
  final String name;
}

// A level's board layout. Board coordinates: x = column 0–5 left→right, y = row 0–5 top→bottom.
class Level {
  Level({
    required this.id,
    required this.title,
    required this.hint,
    required this.startX,
    required this.startY,
    required this.targetX,
    required this.targetY,
    required this.obstacles,
    required this.optimalTiles,
    required this.editionName,
    required this.color,
    this.publishedAt,
  });

  // Reads both /levels/published rows (`id`) and assignment rows (`level_id`; their `id` is the assignment's).
  // The published rows' `solution` is never read: the app must not show it.
  factory Level.fromJson(Map<String, dynamic> json) => Level(
    id: (json['level_id'] ?? json['id']) as int,
    title: json['title'] as String,
    hint: json['hint'] as String? ?? '',
    startX: json['start_x'] as int,
    startY: json['start_y'] as int,
    targetX: json['target_x'] as int,
    targetY: json['target_y'] as int,
    obstacles: [for (final cell in json['obstacles'] as List) (x: (cell as List)[0] as int, y: cell[1] as int)],
    optimalTiles: json['optimal_tiles'] as int,
    editionName: json['edition_name'] as String,
    color: json['color'] as String,
    publishedAt: json['published_at'] == null ? null : DateTime.parse(json['published_at'] as String),
  );

  final int id;
  final String title;
  final String hint;
  final int startX;
  final int startY;
  final int targetX;
  final int targetY;
  final List<({int x, int y})> obstacles;
  final int optimalTiles;
  final String editionName;
  final String color; // a palette token name, see editionColor()
  final DateTime? publishedAt; // only on /levels/published rows
}

// A level given to a classroom.
class Assignment {
  Assignment({required this.id, required this.level});

  factory Assignment.fromJson(Map<String, dynamic> json) =>
      Assignment(id: json['id'] as int, level: Level.fromJson(json));

  final int id;
  final Level level;
}
