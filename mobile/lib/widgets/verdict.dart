// The server's verdict in words, with the same text as the web board so teachers and the site match.
// Every verdict has a word and an icon, never color alone.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';

typedef VerdictLook = ({String badge, IconData icon, Color color});

VerdictLook verdictLook(Attempt attempt) => switch (attempt.outcome) {
  'success' when attempt.isOptimal => (badge: 'Paling sedikit', icon: Icons.star, color: AppColors.green),
  'success' => (badge: 'Berhasil', icon: Icons.check, color: AppColors.green),
  'collision' => (badge: 'Kena rintangan', icon: Icons.warning_amber, color: AppColors.pink),
  _ => (badge: 'Belum sampai', icon: Icons.flag_outlined, color: AppColors.sand),
};

// The sentence on Hasil. `level` gives the star's cell, to tell "went past it" from "not there yet".
String verdictText(Attempt attempt, Level level) {
  switch (attempt.outcome) {
    case 'success' when attempt.isOptimal:
      return 'Hore! Berhasil dengan keping paling sedikit (${attempt.tilesUsed} keping).';
    case 'success':
      return 'Berhasil! ${attempt.tilesUsed} keping (paling sedikit: ${attempt.optimalTiles}).';
    case 'collision':
      return 'Ups, ada rintangan di keping ke-${(attempt.collisionAt ?? 0) + 1}.';
  }
  final passedStar = attempt.steps.any((s) => s.x == level.targetX && s.y == level.targetY);
  return passedStar ? 'Kelewatan! Satwa harus berhenti tepat di bintang.' : 'Belum sampai bintang.';
}

// A flat pill for lists (Riwayat anak).
class VerdictBadge extends StatelessWidget {
  const VerdictBadge(this.attempt, {super.key});

  final Attempt attempt;

  @override
  Widget build(BuildContext context) {
    final look = verdictLook(attempt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: look.color, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(look.icon, size: 16, color: AppColors.ink),
          const SizedBox(width: Space.xs),
          Text(look.badge, style: AppText.label.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}
