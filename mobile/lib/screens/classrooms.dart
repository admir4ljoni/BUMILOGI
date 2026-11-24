// Kelas saya, the home screen: the teacher's classrooms.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import 'account.dart';
import 'classroom.dart';

class ClassroomsScreen extends StatefulWidget {
  const ClassroomsScreen({super.key});

  @override
  State<ClassroomsScreen> createState() => _ClassroomsScreenState();
}

class _ClassroomsScreenState extends State<ClassroomsScreen> {
  late final Api _api = context.read<AuthState>().api;
  List<Classroom>? _classrooms; // null until the first load succeeds
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _api.get('/api/v1/classrooms') as List;
      if (!mounted) return;
      setState(() => _classrooms = [for (final row in rows) Classroom.fromJson(row as Map<String, dynamic>)]);
    } on ApiException catch (e) {
      if (!mounted) return;
      // With the list already on screen, keep it and only mention the failure.
      if (_classrooms == null) {
        setState(() => _error = e.message);
      } else {
        showToast(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _create() {
    showNameSheet(
      context,
      title: 'Kelas baru',
      label: 'Nama kelas',
      helper: 'Contoh: TK B Melati',
      maxLength: 80,
      onSave: (name) async {
        await _api.post('/api/v1/classrooms', {'name': name});
        _load();
      },
    );
  }

  Future<void> _open(Classroom classroom) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ClassroomScreen(classroom: classroom)));
    _load(); // its name or number of children may have changed, or it was deleted
  }

  @override
  Widget build(BuildContext context) {
    final classrooms = _classrooms;
    final Widget body;
    if (classrooms == null) {
      body = _error != null ? ErrorRetry(_error!, onRetry: _load) : const Skeleton(rowHeight: 88);
    } else if (classrooms.isEmpty) {
      body = EmptyState(
        'Belum ada kelas. Buat kelas pertama Anda, lalu tambahkan anak-anaknya.',
        action: PressButton(label: 'Buat kelas', icon: Icons.add, onPressed: _create),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, 96), // clear of the button
        itemCount: classrooms.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: _ClassroomCard(classrooms[i], onTap: () => _open(classrooms[i])),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelas saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Akun',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen())),
          ),
        ],
        bottom: _loading && classrooms != null ? const ThinProgress() : null,
      ),
      body: RefreshIndicator(onRefresh: _load, child: body),
      floatingActionButton: classrooms != null && classrooms.isNotEmpty
          ? PressButton(label: 'Buat kelas', icon: Icons.add, onPressed: _create)
          : null,
    );
  }
}

class _ClassroomCard extends StatelessWidget {
  const _ClassroomCard(this.classroom, {required this.onTap});

  final Classroom classroom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      onPressed: onTap,
      radius: Radii.card,
      padding: const EdgeInsets.all(Space.screen),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classroom.name, style: AppText.cardTitle),
                const SizedBox(height: Space.xs),
                Text(
                  classroom.studentCount == 0 ? 'Belum ada anak' : '${classroom.studentCount} anak',
                  style: AppText.muted,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.ink),
        ],
      ),
    );
  }
}
