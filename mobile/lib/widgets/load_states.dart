// What a list shows before and instead of its rows: a skeleton on first load, an error with a
// retry, an empty state. Plus the toast for short confirmations.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import 'error_text.dart';
import 'press_button.dart';
import 'tiles.dart';

// Sand blocks shaped like the rows that are coming, so the layout doesn't jump when they arrive.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, required this.rowHeight, this.rows = 4});

  final double rowHeight;
  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(Space.screen),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows,
      itemBuilder: (_, _) => Container(
        height: rowHeight,
        margin: const EdgeInsets.only(bottom: Space.md),
        decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(Radii.card)),
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry(this.message, {super.key, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ErrorText(message),
            const SizedBox(height: Space.md),
            PressButton(label: 'Coba lagi', icon: Icons.refresh, color: AppColors.white, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

// Scrollable, so pull to refresh still works on an empty list.
class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Space.screen),
      children: [
        const SizedBox(height: Space.xl),
        const LooseTiles(),
        const SizedBox(height: Space.lg),
        Text(message, style: AppText.muted, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: Space.md), Center(child: action)],
      ],
    );
  }
}

// The four arrow pieces lying a little crooked, as if just tipped out of the box.
class LooseTiles extends StatelessWidget {
  const LooseTiles({super.key, this.size = 40});

  final double size;

  static const _angles = [-0.18, 0.12, -0.09, 0.22]; // radians

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < commands.length; i++)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size / 8),
              child: Transform.rotate(
                angle: _angles[i],
                child: ToyTile(commands[i], size: size),
              ),
            ),
        ],
      ),
    );
  }
}

// A thin bar under the app bar while data that's already on screen refreshes (no full-screen spinner).
class ThinProgress extends StatelessWidget implements PreferredSizeWidget {
  const ThinProgress({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(3);

  @override
  Widget build(BuildContext context) => const LinearProgressIndicator(minHeight: 3);
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
