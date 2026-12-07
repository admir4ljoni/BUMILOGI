// Pilih level: the published levels, newest first, grouped by publishing date. Tapping one gives it
// to the classroom and goes back.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/level_card.dart';
import '../widgets/load_states.dart';

const dayNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const monthNames = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

// "Minggu ini" for levels published since Monday, otherwise the date, e.g. "Senin, 30 November 2026".
String levelGroupLabel(DateTime publishedAt, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  if (!publishedAt.isBefore(monday)) return 'Minggu ini';
  return '${dayNames[publishedAt.weekday - 1]}, ${publishedAt.day} ${monthNames[publishedAt.month - 1]} ${publishedAt.year}';
}

class LevelPickerScreen extends StatefulWidget {
  const LevelPickerScreen({super.key, required this.classroomId, required this.assignedLevelIds});

  final int classroomId;
  final Set<int> assignedLevelIds;

  @override
  State<LevelPickerScreen> createState() => _LevelPickerScreenState();
}

class _LevelPickerScreenState extends State<LevelPickerScreen> {
  late final Api _api = context.read<AuthState>().api;
  // Group headers (String) and levels in display order, so one ListView.builder shows both.
  List<Object>? _rows;
  String? _error;
  int? _assigning; // the level being sent, so a second tap can't assign twice

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await _api.get('/api/v1/levels/published') as List;
      final now = DateTime.now();
      final rows = <Object>[];
      String? group;
      for (final row in data) {
        final level = Level.fromJson(row as Map<String, dynamic>);
        final label = levelGroupLabel(level.publishedAt!, now);
        if (label != group) rows.add(group = label);
        rows.add(level);
      }
      if (mounted) setState(() => _rows = rows);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _assign(Level level) async {
    if (_assigning != null) return;
    setState(() => _assigning = level.id);
    try {
      await _api.post('/api/v1/classrooms/${widget.classroomId}/assignments', {'level_id': level.id});
      if (!mounted) return;
      showToast(context, '${level.title} ditambahkan ke kelas.');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.message);
      setState(() => _assigning = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final Widget body;
    if (rows == null) {
      body = _error != null ? ErrorRetry(_error!, onRetry: _load) : const Skeleton(rowHeight: 116);
    } else if (rows.isEmpty) {
      body = const EmptyState('Belum ada level yang terbit. Coba lagi nanti.');
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
        itemCount: rows.length,
        itemBuilder: (_, i) {
          final row = rows[i];
          if (row is String) {
            return Padding(
              padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm),
              child: Text(row, style: AppText.label.copyWith(color: AppColors.inkMuted)),
            );
          }
          final level = row as Level;
          final assigned = widget.assignedLevelIds.contains(level.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: LevelCard(
              level,
              assigned: assigned,
              busy: _assigning == level.id,
              onTap: assigned ? null : () => _assign(level),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih level')),
      body: body,
    );
  }
}
