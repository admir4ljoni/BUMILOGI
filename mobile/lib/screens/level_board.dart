// Papan: one of the classroom's levels as a big board, for setting up the physical toy.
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

class LevelBoardScreen extends StatelessWidget {
  const LevelBoardScreen({super.key, required this.assignment});

  final Assignment assignment;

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
        child: ListView(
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
        ),
      ),
    );
  }
}
