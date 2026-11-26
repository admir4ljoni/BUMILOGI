// Riwayat anak: a child's answers, newest first, with a way to delete one entered by mistake.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/dialogs.dart';
import '../widgets/load_states.dart';
import '../widgets/tiles.dart';
import '../widgets/verdict.dart';
import 'level_picker.dart' show monthNames;

// "9 Desember 2026, 10.30"
String attemptDate(DateTime at) =>
    '${at.day} ${monthNames[at.month - 1]} ${at.year}, '
    '${at.hour.toString().padLeft(2, '0')}.${at.minute.toString().padLeft(2, '0')}';

class StudentHistoryScreen extends StatefulWidget {
  const StudentHistoryScreen({super.key, required this.student});

  final Student student;

  @override
  State<StudentHistoryScreen> createState() => _StudentHistoryScreenState();
}

class _StudentHistoryScreenState extends State<StudentHistoryScreen> {
  late final Api _api = context.read<AuthState>().api;
  List<Attempt>? _attempts; // null until the first load succeeds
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
      final rows = await _api.get('/api/v1/students/${widget.student.id}/attempts') as List;
      if (!mounted) return;
      setState(() => _attempts = [for (final row in rows) Attempt.fromJson(row as Map<String, dynamic>)]);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (_attempts == null) {
        setState(() => _error = e.message);
      } else {
        showToast(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(Attempt attempt) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Hapus jawaban ini?',
      message:
          'Jawaban ${widget.student.name} untuk ${attempt.levelTitle} (${attemptDate(attempt.createdAt)}) '
          'akan terhapus. Ini tidak bisa dibatalkan.',
    );
    if (!confirmed || !mounted) return;
    try {
      await _api.delete('/api/v1/attempts/${attempt.id}');
      if (!mounted) return;
      setState(() => _attempts!.remove(attempt));
      showToast(context, 'Jawaban dihapus.');
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final attempts = _attempts;
    return Scaffold(
      appBar: AppBar(
        title: Text('Riwayat ${widget.student.name}'),
        bottom: _loading && attempts != null ? const ThinProgress() : null,
      ),
      body: attempts == null
          ? (_error != null ? ErrorRetry(_error!, onRetry: _load) : const Skeleton(rowHeight: 96))
          : RefreshIndicator(
              onRefresh: _load,
              child: attempts.isEmpty
                  ? EmptyState('${widget.student.name} belum punya jawaban tersimpan.')
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.sm, Space.xl),
                      itemCount: attempts.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) => _row(attempts[i]),
                    ),
            ),
    );
  }

  Widget _row(Attempt attempt) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(attempt.levelTitle, style: AppText.label),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    VerdictBadge(attempt),
                    Text('${attempt.tilesUsed} keping · ${attemptDate(attempt.createdAt)}', style: AppText.muted),
                  ],
                ),
                const SizedBox(height: Space.sm),
                ProgramStrip(attempt.program, slots: false, tileSize: 24),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus jawaban',
            onPressed: () => _delete(attempt),
          ),
        ],
      ),
    );
  }
}
