// Papan: one of the classroom's levels as a big board, for setting up the physical toy, and the way
// into Catat jawaban.
// Pops with true when the level was taken off the classroom.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/board.dart';
import '../widgets/dialogs.dart';
import '../widgets/level_card.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import 'enter_answer.dart';

class LevelBoardScreen extends StatelessWidget {
  const LevelBoardScreen({super.key, required this.assignment, required this.students});

  final Assignment assignment;
  final List<Student> students; // the classroom's children, for Catat jawaban

  void _enterAnswers(BuildContext context) {
    if (students.isEmpty) return showToast(context, 'Tambahkan anak dulu di tab Anak.');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EnterAnswerScreen(level: assignment.level, students: students),
      ),
    );
  }

  Future<void> _unassign(BuildContext context) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Hapus level dari kelas?',
      message: '${assignment.level.title} tidak lagi muncul di Sesi. Jawaban yang sudah dicatat tetap tersimpan.',
    );
    if (!confirmed || !context.mounted) return;
    try {
      await context.read<AuthState>().api.delete('/api/v1/assignments/${assignment.id}');
      if (context.mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (context.mounted) showToast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = assignment.level;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Papan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus level dari kelas',
            onPressed: () => _unassign(context),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _details(level)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.sm),
              child: PressButton(
                label: 'Catat jawaban',
                icon: Icons.edit_note,
                onPressed: () => _enterAnswers(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(Level level) {
    return ListView(
      padding: const EdgeInsets.all(Space.screen),
      children: [
        Text(level.title, style: AppText.title),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EditionChip(level),
            Text('Paling sedikit ${level.optimalTiles} keping', style: AppText.muted),
          ],
        ),
        const SizedBox(height: Space.lg),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480), // a tablet shouldn't get a giant board
            child: BoardView(level),
          ),
        ),
        const SizedBox(height: Space.lg),
        const Text('Susun papan BUMILOGI seperti gambar ini. Pion mulai menghadap ke atas.', style: AppText.body),
        if (level.hint.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          Container(
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(Radii.input)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: AppColors.yellowDeep),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(level.hint, style: AppText.body)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
