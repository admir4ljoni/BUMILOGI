// After signing in: Beranda (the dashboard), Kelas (the classrooms) and Akun, switched with the
// bottom bar. The classrooms and their progress load here once, so Beranda and Kelas always agree.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/load_states.dart';
import 'account.dart';
import 'classroom.dart';
import 'classrooms.dart';
import 'dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Api _api = context.read<AuthState>().api;
  int _tab = 0;
  List<Classroom>? _classrooms; // null until the first load succeeds
  Map<int, Progress>? _progress; // by classroom id; null until loaded
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // The list first, so it shows quickly; then each classroom's numbers for Beranda.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _api.get('/api/v1/classrooms') as List;
      final classrooms = [for (final row in rows) Classroom.fromJson(row as Map<String, dynamic>)];
      if (!mounted) return;
      setState(() => _classrooms = classrooms);
      // ponytail: one request per classroom; add a summary endpoint if teachers end up with many classes.
      final answers = await Future.wait([
        for (final classroom in classrooms) _api.get('/api/v1/classrooms/${classroom.id}/progress'),
      ]);
      if (!mounted) return;
      setState(() {
        _progress = {
          for (var i = 0; i < classrooms.length; i++)
            classrooms[i].id: Progress.fromJson(answers[i] as Map<String, dynamic>),
        };
      });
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
    _load(); // answers, children or the name may have changed, or it was deleted
  }

  @override
  Widget build(BuildContext context) {
    final data = HomeData(
      classrooms: _classrooms,
      progress: _progress,
      error: _error,
      loading: _loading,
      reload: _load,
      create: _create,
      open: _open,
    );

    // Back on another tab goes to Beranda first, then leaves the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            DashboardTab(data, showClassrooms: () => setState(() => _tab = 1)),
            ClassroomsTab(data),
            const AccountTab(),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line, width: 2)),
          ),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
              NavigationDestination(
                icon: Icon(Icons.school_outlined),
                selectedIcon: Icon(Icons.school),
                label: 'Kelas',
              ),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Akun'),
            ],
          ),
        ),
      ),
    );
  }
}

// What Beranda and Kelas both show, and what they can ask the home screen to do.
class HomeData {
  const HomeData({
    required this.classrooms,
    required this.progress,
    required this.error,
    required this.loading,
    required this.reload,
    required this.create,
    required this.open,
  });

  final List<Classroom>? classrooms;
  final Map<int, Progress>? progress;
  final String? error;
  final bool loading;
  final Future<void> Function() reload;
  final VoidCallback create;
  final void Function(Classroom classroom) open;

  // The thin bar under the app bar while data already on screen refreshes.
  PreferredSizeWidget? get refreshBar => loading && classrooms != null ? const ThinProgress() : null;
}
