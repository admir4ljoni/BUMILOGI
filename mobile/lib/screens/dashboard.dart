// Beranda: a greeting, the numbers across all the teacher's classes, the last 7 days of answers and
// each class's success rate. Everything comes from the home screen's classrooms and progress.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import '../widgets/tiles.dart';
import 'classrooms.dart';
import 'home.dart';
import 'level_picker.dart' show dayNames, monthNames;
import 'progress.dart' show outOfTen;

// The numbers added up over all classes. `solved` and the rates are exact counts: each child's
// solved rate times their attempts.
class DashboardStats {
  DashboardStats({
    required this.classrooms,
    required this.students,
    required this.attempts,
    required this.solved,
    required this.lastWeek,
  });

  factory DashboardStats.from(List<Classroom> classrooms, Map<int, Progress> progress, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final lastWeek = List.filled(7, 0); // 6 days ago … today
    var attempts = 0;
    var solved = 0;
    for (final classroom in classrooms) {
      final p = progress[classroom.id];
      if (p == null) continue;
      for (final student in p.students) {
        attempts += student.overall.attempts;
        solved += ((student.overall.solvedRate ?? 0) * student.overall.attempts).round();
      }
      for (final day in p.classroom.byDay) {
        final daysAgo = today.difference(DateTime(day.date.year, day.date.month, day.date.day)).inDays;
        if (daysAgo >= 0 && daysAgo < 7) lastWeek[6 - daysAgo] += day.summary.attempts;
      }
    }
    return DashboardStats(
      classrooms: classrooms.length,
      students: classrooms.fold(0, (sum, c) => sum + c.studentCount),
      attempts: attempts,
      solved: solved,
      lastWeek: lastWeek,
    );
  }

  final int classrooms;
  final int students;
  final int attempts;
  final int solved;
  final List<int> lastWeek;

  int get today => lastWeek.last;
  double? get solvedRate => attempts == 0 ? null : solved / attempts;
}

class DashboardTab extends StatelessWidget {
  const DashboardTab(this.data, {super.key, required this.showClassrooms});

  final HomeData data;
  final VoidCallback showClassrooms;

  @override
  Widget build(BuildContext context) {
    final classrooms = data.classrooms;
    final progress = data.progress;
    final stats = classrooms == null || progress == null
        ? null
        : DashboardStats.from(classrooms, progress, DateTime.now());

    final Widget body;
    if (classrooms == null && data.error != null) {
      body = ErrorRetry(data.error!, onRetry: data.reload);
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.xl),
        children: [
          _Greeting(stats),
          const SizedBox(height: Space.lg),
          if (classrooms != null && classrooms.isEmpty)
            _FirstClassroom(onCreate: data.create)
          else ...[
            _StatGrid(classrooms, stats),
            const SizedBox(height: Space.lg),
            _WeekPanel(stats),
            const SizedBox(height: Space.lg),
            Row(
              children: [
                const Expanded(child: Text('Kemajuan kelas', style: AppText.cardTitle)),
                TextButton(onPressed: showClassrooms, child: const Text('Lihat semua')),
              ],
            ),
            const SizedBox(height: Space.sm),
            if (classrooms == null)
              for (var i = 0; i < 2; i++) const _SandBlock(height: 96)
            else
              for (final classroom in classrooms)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: ClassroomCard(
                    classroom,
                    onTap: () => data.open(classroom),
                    subtitle: _ClassroomRate(classroom, progress?[classroom.id]),
                  ),
                ),
            const SizedBox(height: Space.sm),
            const _CsvReminder(),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda'), bottom: data.refreshBar),
      body: RefreshIndicator(onRefresh: data.reload, child: body),
    );
  }
}

// "Halo, Sari!" on yellow, today's date and how many answers were recorded today, with a few
// arrow pieces lying on the right.
class _Greeting extends StatelessWidget {
  const _Greeting(this.stats);

  final DashboardStats? stats;

  @override
  Widget build(BuildContext context) {
    final name = context.select<AuthState, String>((auth) => auth.user?['name'] as String? ?? '');
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final now = DateTime.now();
    final date = '${dayNames[now.weekday - 1]}, ${now.day} ${monthNames[now.month - 1]} ${now.year}';
    final today = stats?.today;

    return Container(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.screen, Space.sm, Space.screen),
      decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(Radii.card)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: AppText.muted.copyWith(color: AppColors.ink)),
                const SizedBox(height: Space.xs),
                Text(firstName.isEmpty ? 'Halo!' : 'Halo, $firstName!', style: AppText.title),
                const SizedBox(height: Space.sm),
                Text(switch (today) {
                  null => ' ',
                  0 => 'Belum ada jawaban yang dicatat hari ini.',
                  _ => 'Hari ini $today jawaban sudah dicatat.',
                }, style: AppText.body.copyWith(fontSize: 15)),
              ],
            ),
          ),
          const ExcludeSemantics(
            child: SizedBox(
              width: 92,
              height: 104,
              child: Stack(
                children: [
                  Positioned(right: 8, top: 0, child: _Tilted('kanan', angle: 0.2)),
                  Positioned(left: 0, top: 30, child: _Tilted('atas', angle: -0.25)),
                  Positioned(right: 14, bottom: 0, child: _Tilted('bawah', angle: 0.1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tilted extends StatelessWidget {
  const _Tilted(this.command, {required this.angle});

  final String command;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(angle: angle, child: ToyTile(command, size: 40));
}

// Four soft panels: Kelas, Anak, Jawaban and Berhasil. Information, so flat (no edge, no shadow).
class _StatGrid extends StatelessWidget {
  const _StatGrid(this.classrooms, this.stats);

  final List<Classroom>? classrooms;
  final DashboardStats? stats;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    final rate = stats?.solvedRate;
    return Column(
      children: [
        Row(
          children: [
            _StatTile(icon: Icons.school_outlined, color: AppColors.blue, label: 'Kelas', value: classrooms?.length),
            const SizedBox(width: Space.md),
            _StatTile(
              icon: Icons.face_outlined,
              color: AppColors.pink,
              label: 'Anak',
              value: classrooms?.fold<int>(0, (sum, c) => sum + c.studentCount),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        Row(
          children: [
            _StatTile(icon: Icons.edit_note, color: AppColors.purple, label: 'Jawaban', value: stats?.attempts),
            const SizedBox(width: Space.md),
            _StatTile(
              icon: Icons.star_outline,
              color: AppColors.green,
              label: 'Berhasil',
              value: rate == null ? null : (rate * 100).round(),
              suffix: '%',
              // With no answers yet there's no rate, so say why the tile is empty.
              empty: stats != null && rate == null ? 'Belum ada' : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.suffix = '',
    this.empty,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int? value; // null while loading
  final String suffix;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final numberStyle = AppText.title.copyWith(fontSize: 28);
    return Expanded(
      child: Semantics(
        label: '$label: ${value == null ? (empty ?? 'memuat') : '$value$suffix'}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(color: tint(color), borderRadius: BorderRadius.circular(Radii.card)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: Icon(icon, size: 20, color: AppColors.ink),
              ),
              const SizedBox(height: Space.md),
              if (value == null)
                Text(empty ?? '–', style: empty == null ? numberStyle : AppText.label.copyWith(height: 2.1))
              else
                _CountUp(value, suffix: suffix, style: numberStyle),
              Text(label, style: AppText.label.copyWith(fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

// The number counts up from 0 when it first shows, and from the old value after a refresh.
class _CountUp extends StatelessWidget {
  const _CountUp(this.value, {required this.suffix, required this.style});

  final int value;
  final String suffix;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, shown, _) => Text('${shown.round()}$suffix', style: style, maxLines: 1),
    );
  }
}

// Answers per day for the last 7 days, today on the right, as plain bars with the count on top.
class _WeekPanel extends StatelessWidget {
  const _WeekPanel(this.stats);

  final DashboardStats? stats;

  static const _barArea = 88.0;
  static const _shortDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final counts = stats?.lastWeek ?? List.filled(7, 0);
    final most = counts.fold(1, (a, b) => a > b ? a : b);
    final now = DateTime.now();
    final total = counts.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(Space.screen),
      decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jawaban 7 hari terakhir', style: AppText.cardTitle),
          const SizedBox(height: Space.md),
          Semantics(
            label: stats == null ? 'Memuat' : '$total jawaban dalam 7 hari terakhir',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _DayBar(
                      count: counts[i],
                      height: counts[i] == 0 ? 6 : 12 + (_barArea - 12) * counts[i] / most,
                      day: _shortDays[now.subtract(Duration(days: 6 - i)).weekday - 1],
                      isToday: i == 6,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.count, required this.height, required this.day, required this.isToday});

  final int count;
  final double height;
  final String day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count == 0 ? '' : '$count', style: AppText.label.copyWith(fontSize: 13)),
        const SizedBox(height: Space.xs),
        TweenAnimationBuilder<double>(
          tween: Tween(end: height),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, shown, _) => Container(
            width: 22,
            height: shown,
            decoration: BoxDecoration(
              color: count == 0 ? AppColors.sand : (isToday ? AppColors.orange : tint(AppColors.orange)),
              borderRadius: BorderRadius.circular(6),
              border: count == 0 ? null : Border.all(color: AppColors.ink, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: Space.xs),
        Text(
          isToday ? 'Hari ini' : day,
          style: AppText.muted.copyWith(
            fontSize: 12,
            color: isToday ? AppColors.ink : AppColors.inkMuted,
            fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
          ),
          maxLines: 1,
          overflow: TextOverflow.visible,
          softWrap: false,
        ),
      ],
    );
  }
}

// Under a classroom's name on Beranda: a bar of its success rate and the same in words.
class _ClassroomRate extends StatelessWidget {
  const _ClassroomRate(this.classroom, this.progress);

  final Classroom classroom;
  final Progress? progress;

  @override
  Widget build(BuildContext context) {
    final children = classroom.studentCount == 0 ? 'Belum ada anak' : '${classroom.studentCount} anak';
    final overall = progress?.classroom.overall;
    final rate = overall?.solvedRate;
    if (overall == null || rate == null) {
      final noAnswers = overall != null && classroom.studentCount > 0;
      return Text(noAnswers ? '$children · belum ada jawaban' : children, style: AppText.muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$children · ${overall.attempts} jawaban', style: AppText.muted),
        const SizedBox(height: Space.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: rate,
            minHeight: 8,
            color: AppColors.green,
            backgroundColor: AppColors.cream,
          ),
        ),
        const SizedBox(height: Space.xs),
        Text('Berhasil ${outOfTen(rate)}', style: AppText.muted.copyWith(fontSize: 13, color: AppColors.greenDeep)),
      ],
    );
  }
}

// Before the first classroom there's nothing to count: one clear next step instead of zeros.
class _FirstClassroom extends StatelessWidget {
  const _FirstClassroom({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.screen),
      decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(Radii.card)),
      child: Column(
        children: [
          const SizedBox(height: Space.sm),
          const LooseTiles(),
          const SizedBox(height: Space.lg),
          const Text('Mulai dengan kelas pertama Anda', style: AppText.cardTitle, textAlign: TextAlign.center),
          const SizedBox(height: Space.sm),
          const Text(
            'Buat kelas, tambahkan anak-anaknya, lalu pilih level untuk dimainkan.',
            style: AppText.muted,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.md),
          PressButton(label: 'Buat kelas', icon: Icons.add, onPressed: onCreate),
        ],
      ),
    );
  }
}

// The research backup, said once where the teacher looks every day.
class _CsvReminder extends StatelessWidget {
  const _CsvReminder();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: tint(AppColors.blue), borderRadius: BorderRadius.circular(Radii.input)),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppColors.blueDeep),
          SizedBox(width: Space.sm),
          Expanded(
            child: Text('Setelah sesi selesai, bagikan file CSV dari tab Kemajuan di kelas.', style: AppText.body),
          ),
        ],
      ),
    );
  }
}

class _SandBlock extends StatelessWidget {
  const _SandBlock({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: const EdgeInsets.only(bottom: Space.md),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(Radii.card)),
    );
  }
}
