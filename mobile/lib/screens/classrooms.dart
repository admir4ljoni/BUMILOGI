// Kelas saya: the teacher's classrooms, as a tab of the home screen (which loads them).
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import 'home.dart';

class ClassroomsTab extends StatelessWidget {
  const ClassroomsTab(this.data, {super.key});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final classrooms = data.classrooms;
    final Widget body;
    if (classrooms == null) {
      body = data.error != null ? ErrorRetry(data.error!, onRetry: data.reload) : const Skeleton(rowHeight: 88);
    } else if (classrooms.isEmpty) {
      body = EmptyState(
        'Belum ada kelas. Buat kelas pertama Anda, lalu tambahkan anak-anaknya.',
        action: PressButton(label: 'Buat kelas', icon: Icons.add, onPressed: data.create),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, 96), // clear of the button
        itemCount: classrooms.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: ClassroomCard(classrooms[i], onTap: () => data.open(classrooms[i])),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelas saya'), bottom: data.refreshBar),
      body: RefreshIndicator(onRefresh: data.reload, child: body),
      floatingActionButton: classrooms != null && classrooms.isNotEmpty
          ? PressButton(label: 'Buat kelas', icon: Icons.add, onPressed: data.create)
          : null,
    );
  }
}

class ClassroomCard extends StatelessWidget {
  const ClassroomCard(this.classroom, {super.key, required this.onTap, this.subtitle});

  final Classroom classroom;
  final VoidCallback onTap;
  final Widget? subtitle; // replaces the number of children

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      onPressed: onTap,
      radius: Radii.card,
      padding: const EdgeInsets.all(Space.md),
      child: Row(
        children: [
          ClassroomBadge(classroom),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classroom.name, style: AppText.cardTitle.copyWith(fontSize: 16)),
                const SizedBox(height: Space.xs),
                subtitle ??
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

// The classroom's initials on its own color, e.g. "TB" for "TK B Melati".
class ClassroomBadge extends StatelessWidget {
  const ClassroomBadge(this.classroom, {super.key});

  final Classroom classroom;

  @override
  Widget build(BuildContext context) {
    final words = classroom.name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.take(2).map((w) => w.characters.first.toUpperCase()).join();
    return ExcludeSemantics(
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: classroomColor(classroom.id),
          borderRadius: BorderRadius.circular(Radii.tile),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: Text(initials, style: AppText.cardTitle.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
