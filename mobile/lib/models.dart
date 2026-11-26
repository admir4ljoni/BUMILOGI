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

// The four arrow tiles, in the API's words.
const commands = ['atas', 'bawah', 'kiri', 'kanan'];
const maxTiles = 18; // the physical board's instruction row has 18 slots

// Where the pawn stood after a tile moved it. `dir`: 0 up, 1 right, 2 down, 3 left (the way it last
// moved); `at` is the index of the tile that moved it.
typedef Step = ({int x, int y, int dir, int at});

// A child's answer and the server's verdict. POST /attempts also sends `steps` and `collision_at`
// (for the replay); the history rows send `level_title` instead.
class Attempt {
  Attempt({
    required this.id,
    required this.levelId,
    required this.program,
    required this.tilesUsed,
    required this.optimalTiles,
    required this.outcome,
    required this.isOptimal,
    required this.createdAt,
    this.levelTitle = '',
    this.steps = const [],
    this.collisionAt,
  });

  factory Attempt.fromJson(Map<String, dynamic> json) => Attempt(
    id: json['id'] as int,
    levelId: json['level_id'] as int,
    program: [for (final command in json['program'] as List) command as String],
    tilesUsed: json['tiles_used'] as int,
    optimalTiles: json['optimal_tiles'] as int,
    outcome: json['outcome'] as String,
    isOptimal: json['is_optimal'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    levelTitle: json['level_title'] as String? ?? '',
    steps: [
      for (final step in json['steps'] as List? ?? const [])
        (
          x: step['pose']['x'] as int,
          y: step['pose']['y'] as int,
          dir: step['pose']['dir'] as int,
          at: step['at'] as int,
        ),
    ],
    collisionAt: json['collision_at'] as int?,
  );

  final int id;
  final int levelId;
  final List<String> program;
  final int tilesUsed;
  final int optimalTiles;
  final String outcome; // 'success', 'collision' or 'incomplete'
  final bool isOptimal;
  final DateTime createdAt;
  final String levelTitle; // history rows only
  final List<Step> steps; // POST /attempts only
  final int? collisionAt; // the tile that hit an obstacle or the edge (POST /attempts only)
}
