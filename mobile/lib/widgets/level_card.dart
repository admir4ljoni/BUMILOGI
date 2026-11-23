// A level as a tappable card (board thumbnail, title, edition, shortest tile count), in the Sesi tab
// and in Pilih level.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import 'board.dart';
import 'press_button.dart';

class LevelCard extends StatelessWidget {
  const LevelCard(this.level, {super.key, required this.onTap, this.assigned = false, this.busy = false});

  final Level level;
  final VoidCallback? onTap;
  final bool assigned; // shows "Sudah diberikan" in Pilih level
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      onPressed: onTap,
      busy: busy,
      radius: Radii.card,
      padding: const EdgeInsets.all(Space.md),
      child: Row(
        children: [
          SizedBox(width: 76, child: BoardView(level, framed: false)),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(level.title, style: AppText.cardTitle.copyWith(fontSize: 16)),
                const SizedBox(height: Space.xs),
                Text('Paling sedikit ${level.optimalTiles} keping', style: AppText.muted),
                const SizedBox(height: Space.sm),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  children: [
                    EditionChip(level),
                    if (assigned) const _Badge(icon: Icons.check, text: 'Sudah diberikan'),
                  ],
                ),
              ],
            ),
          ),
          // No chevron: the card's edge and shadow already say it can be tapped, and the text needs the room.
          if (busy) const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
        ],
      ),
    );
  }
}

// The edition's name on its color (ink text on brand colors, always).
class EditionChip extends StatelessWidget {
  const EditionChip(this.level, {super.key});

  final Level level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: editionColor(level.color), borderRadius: BorderRadius.circular(999)),
      child: Text(level.editionName, style: AppText.label.copyWith(fontSize: 13)),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.ink),
          const SizedBox(width: Space.xs),
          Text(text, style: AppText.label.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}
