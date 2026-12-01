// Kelas: one classroom, with tabs Sesi (its levels), Anak (its children) and Kemajuan.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/level_card.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import 'level_board.dart';
import 'level_picker.dart';
import 'progress.dart';
import 'student_history.dart';

class ClassroomScreen extends StatefulWidget {
  const ClassroomScreen({super.key, required this.classroom});

  final Classroom classroom;

  @override
  State<ClassroomScreen> createState() => _ClassroomScreenState();
}

class _ClassroomScreenState extends State<ClassroomScreen> with SingleTickerProviderStateMixin {
  late final Api _api = context.read<AuthState>().api;
  late final _tabs = TabController(length: 3, vsync: this);
  late String _name = widget.classroom.name;
  // All null until the first load succeeds.
  List<Assignment>? _assignments;
  List<Student>? _students;
  Progress? _progress;
  String? _error;
  bool _loading = false;

  int get _id => widget.classroom.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.get('/api/v1/classrooms/$_id/assignments'),
        _api.get('/api/v1/classrooms/$_id/students'),
        _api.get('/api/v1/classrooms/$_id/progress'),
      ]);
      if (!mounted) return;
      setState(() {
        _assignments = [for (final row in results[0] as List) Assignment.fromJson(row as Map<String, dynamic>)];
        _students = [for (final row in results[1] as List) Student.fromJson(row as Map<String, dynamic>)];
        _progress = Progress.fromJson(results[2] as Map<String, dynamic>);
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (_students == null) {
        setState(() => _error = e.message);
      } else {
        showToast(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ----- the classroom -----

  void _rename() {
    showNameSheet(
      context,
      title: 'Ganti nama kelas',
      label: 'Nama kelas',
      initial: _name,
      maxLength: 80,
      onSave: (name) async {
        await _api.put('/api/v1/classrooms/$_id', {'name': name});
        if (mounted) setState(() => _name = name);
      },
    );
  }

  Future<void> _delete() async {
    try {
      // Say exactly what's lost: the children and every answer recorded for them.
      final progress = await _api.get('/api/v1/classrooms/$_id/progress') as Map<String, dynamic>;
      final attempts = ((progress['class'] as Map)['overall'] as Map)['attempts'] as int;
      final children = (progress['students'] as List).length;
      if (!mounted) return;
      final confirmed = await confirmDelete(
        context,
        title: 'Hapus kelas $_name?',
        message: '$children anak dan $attempts jawaban akan terhapus. Ini tidak bisa dibatalkan.',
      );
      if (!confirmed) return;
      await _api.delete('/api/v1/classrooms/$_id');
      if (!mounted) return;
      showToast(context, 'Kelas $_name dihapus.');
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    }
  }

  // ----- levels -----

  Future<void> _addLevel() async {
    final assigned = {for (final a in _assignments ?? <Assignment>[]) a.level.id};
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LevelPickerScreen(classroomId: _id, assignedLevelIds: assigned),
      ),
    );
    if (added == true) _load();
  }

  // Answers may have been entered there (or the level removed): refresh, Kemajuan included.
  Future<void> _openLevel(Assignment assignment) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LevelBoardScreen(assignment: assignment, students: _students!),
      ),
    );
    _load();
  }

  // ----- children -----

  void _addStudent() {
    showNameSheet(
      context,
      title: 'Tambah anak',
      label: 'Nama anak',
      helper: 'Nama panggilan saja, tanpa nama lengkap.',
      maxLength: 40,
      addAnother: true,
      onSave: (name) async {
        await _api.post('/api/v1/classrooms/$_id/students', {'name': name});
        _load();
      },
    );
  }

  void _renameStudent(Student student) {
    showNameSheet(
      context,
      title: 'Ganti nama anak',
      label: 'Nama anak',
      helper: 'Nama panggilan saja, tanpa nama lengkap.',
      initial: student.name,
      maxLength: 40,
      onSave: (name) async {
        await _api.put('/api/v1/students/${student.id}', {'name': name});
        _load();
      },
    );
  }

  Future<void> _deleteStudent(Student student) async {
    try {
      final attempts = (await _api.get('/api/v1/students/${student.id}/attempts') as List).length;
      if (!mounted) return;
      final confirmed = await confirmDelete(
        context,
        title: 'Hapus ${student.name}?',
        message: attempts == 0
            ? '${student.name} belum punya jawaban tersimpan.'
            : '$attempts jawaban ${student.name} juga akan terhapus. Ini tidak bisa dibatalkan.',
      );
      if (!confirmed) return;
      await _api.delete('/api/v1/students/${student.id}');
      if (!mounted) return;
      showToast(context, '${student.name} dihapus.');
      _load();
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignments = _assignments;
    final students = _students;

    return Scaffold(
      appBar: AppBar(
        title: Text(_name),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Menu kelas',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(value: _addLevel, child: const Text('Tambah level')),
              PopupMenuItem(value: _rename, child: const Text('Ganti nama kelas')),
              PopupMenuItem(value: _delete, child: const Text('Hapus kelas')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight + 3),
          child: Column(
            children: [
              TabBar(
                controller: _tabs,
                tabs: const [
                  Tab(text: 'Sesi'),
                  Tab(text: 'Anak'),
                  Tab(text: 'Kemajuan'),
                ],
              ),
              // Keeps its height so the tabs don't jump when a refresh starts.
              SizedBox(height: 3, child: _loading && students != null ? const ThinProgress() : null),
            ],
          ),
        ),
      ),
      body: assignments == null || students == null || _progress == null
          ? (_error != null ? ErrorRetry(_error!, onRetry: _load) : const Skeleton(rowHeight: 116))
          : TabBarView(
              controller: _tabs,
              children: [
                RefreshIndicator(onRefresh: _load, child: _levelsTab(assignments)),
                RefreshIndicator(onRefresh: _load, child: _studentsTab(students)),
                RefreshIndicator(
                  onRefresh: _load,
                  child: ProgressTab(classroomId: _id, progress: _progress!),
                ),
              ],
            ),
      // The tab's main action, in thumb reach.
      floatingActionButton: students == null
          ? null
          : ListenableBuilder(
              listenable: _tabs,
              builder: (_, _) => switch (_tabs.index) {
                0 when assignments!.isNotEmpty => PressButton(
                  label: 'Tambah level',
                  icon: Icons.add,
                  onPressed: _addLevel,
                ),
                1 when students.isNotEmpty => PressButton(
                  label: 'Tambah anak',
                  icon: Icons.add,
                  onPressed: _addStudent,
                ),
                _ => const SizedBox.shrink(),
              },
            ),
    );
  }

  Widget _levelsTab(List<Assignment> assignments) {
    if (assignments.isEmpty) {
      return EmptyState(
        'Belum ada level untuk kelas ini. Pilih level yang akan dimainkan anak-anak.',
        action: PressButton(label: 'Tambah level', icon: Icons.add, onPressed: _addLevel),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, 96), // clear of the button
      itemCount: assignments.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: Space.md),
        child: LevelCard(assignments[i].level, onTap: () => _openLevel(assignments[i])),
      ),
    );
  }

  Widget _studentsTab(List<Student> students) {
    if (students.isEmpty) {
      return EmptyState(
        'Belum ada anak di kelas ini. Tambahkan nama panggilan mereka.',
        action: PressButton(label: 'Tambah anak', icon: Icons.add, onPressed: _addStudent),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.sm, 96),
      itemCount: students.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final student = students[i];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 56,
          title: Text(student.name, style: AppText.body),
          // An answer may have been deleted there: refresh Kemajuan.
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => StudentHistoryScreen(student: student)))
              .then((_) => _load()),
          trailing: PopupMenuButton<VoidCallback>(
            tooltip: 'Menu ${student.name}',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(value: () => _renameStudent(student), child: const Text('Ganti nama')),
              PopupMenuItem(value: () => _deleteStudent(student), child: const Text('Hapus')),
            ],
          ),
        );
      },
    );
  }
}
