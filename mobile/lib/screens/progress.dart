// Kemajuan: how the class (or one child) is doing, from the server's research numbers, and the CSV
// share that is the research backup. The numbers come from GET /classrooms/:id/progress
// (web/lib/research.ts); the app only draws them and says in one sentence what each chart means.
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';
import 'level_picker.dart' show monthNames;

// The chart colors: first tries in purple, latest in orange (with words in the legend, never color alone).
const _firstColor = AppColors.purple;
const _latestColor = AppColors.orange;

// "7 dari 10": easier for a teacher to picture than 70 %. Only an exact 0 or 1 says 0 or 10 out of 10,
// so a class where one try failed never reads "10 dari 10".
String outOfTen(double rate) {
  final tenths = (rate * 10).round().clamp(rate > 0 ? 1 : 0, rate < 1 ? 9 : 10);
  return '$tenths dari 10';
}

String _dayLabel(DateTime date) => '${date.day} ${monthNames[date.month - 1]}';

// The line above the charts. Only called with attempts, so solvedRate isn't null.
String overallReading(ProgressSummary p) {
  final who = p.id == 0 ? 'Rata-rata kelas' : p.name;
  return '$who: ${outOfTen(p.overall.solvedRate!)} percobaan berhasil (${p.overall.attempts} percobaan).';
}

// Under the first-vs-latest chart.
String firstVsLatestReading(ProgressSummary p) {
  final first = p.first.solvedRate!;
  final latest = p.latest.solvedRate!;
  if (outOfTen(first) == outOfTen(latest)) {
    return 'Percobaan pertama dan terakhir di tiap level sama: ${outOfTen(latest)} berhasil.';
  }
  final direction = latest > first ? 'naik' : 'turun';
  return 'Percobaan terakhir di tiap level: ${outOfTen(latest)} berhasil, $direction dari ${outOfTen(first)} '
      'di percobaan pertama.';
}

// Under the by-day chart. Every day in by_day has attempts, so its solvedRate isn't null.
String byDayReading(ProgressSummary p) {
  final firstDay = p.byDay.first;
  final lastDay = p.byDay.last;
  if (p.byDay.length == 1) {
    return 'Baru ada data dari 1 hari (${_dayLabel(lastDay.date)}): '
        '${outOfTen(lastDay.summary.solvedRate!)} percobaan berhasil.';
  }
  return 'Hari terakhir (${_dayLabel(lastDay.date)}): ${outOfTen(lastDay.summary.solvedRate!)} berhasil, '
      'dibanding ${outOfTen(firstDay.summary.solvedRate!)} di hari pertama (${_dayLabel(firstDay.date)}).';
}

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key, required this.classroomId, required this.progress});

  final int classroomId;
  final Progress progress;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  int? _studentId; // null = the whole class
  bool _sharing = false;

  Future<void> _shareCsv() async {
    final api = context.read<AuthState>().api;
    setState(() => _sharing = true);
    try {
      final id = widget.classroomId;
      final file = await api.download('/api/v1/classrooms/$id/export.csv', fallbackName: 'bumilogi-kelas-$id.csv');
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(file.bytes, mimeType: 'text/csv')],
          // XFile.fromData's own name is ignored on Android; this one names the shared file.
          fileNameOverrides: [file.filename],
        ),
      );
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    if (progress.classroom.overall.attempts == 0) {
      return const EmptyState(
        'Belum ada jawaban tersimpan di kelas ini. Grafik muncul setelah Anda mencatat jawaban anak-anak.',
      );
    }
    // The chosen child may have been deleted since.
    final student = progress.students.where((s) => s.id == _studentId).firstOrNull;
    final shown = student ?? progress.classroom;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.xl),
      children: [
        _csvPanel(),
        const SizedBox(height: Space.lg),
        _whoChips(progress.students, student?.id),
        const SizedBox(height: Space.md),
        if (shown.overall.attempts == 0)
          Text('${shown.name} belum punya jawaban tersimpan.', style: AppText.muted)
        else ...[
          Text(overallReading(shown), style: AppText.body),
          const SizedBox(height: Space.lg),
          Text('Percobaan pertama dan terakhir', style: AppText.cardTitle),
          const SizedBox(height: Space.xs),
          const Text(
            'Efisiensi 100% berarti anak memakai keping paling sedikit (hanya jawaban yang berhasil).',
            style: AppText.muted,
          ),
          const SizedBox(height: Space.md),
          const _Legend([('Pertama', _firstColor), ('Terakhir', _latestColor)]),
          const SizedBox(height: Space.sm),
          SizedBox(height: 200, child: RepaintBoundary(child: _FirstVsLatestChart(shown))),
          const SizedBox(height: Space.sm),
          Text(firstVsLatestReading(shown), style: AppText.body),
          const SizedBox(height: Space.lg),
          Text('Per hari', style: AppText.cardTitle),
          const SizedBox(height: Space.md),
          const _Legend([('Berhasil', _latestColor), ('Efisiensi', AppColors.purpleDeep)]),
          const SizedBox(height: Space.sm),
          // Room on the right for the last date's label.
          Padding(
            padding: const EdgeInsets.only(right: Space.md),
            child: SizedBox(height: 200, child: RepaintBoundary(child: _ByDayChart(shown))),
          ),
          const SizedBox(height: Space.sm),
          Text(byDayReading(shown), style: AppText.body),
        ],
      ],
    );
  }

  // The research backup: shared from the phone to WhatsApp, Drive or email.
  Widget _csvPanel() {
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(Radii.input)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bagikan CSV setelah setiap sesi, misalnya ke WhatsApp atau Drive. Itu cadangan data penelitian.',
            style: AppText.body,
          ),
          const SizedBox(height: Space.md),
          PressButton(label: 'Bagikan CSV', icon: Icons.share, busy: _sharing, onPressed: _shareCsv),
        ],
      ),
    );
  }

  // "Kelas" and every child: tap one to see their numbers.
  Widget _whoChips(List<ProgressSummary> students, int? selectedId) {
    Widget chip(String label, int? id) {
      final selected = id == selectedId;
      return Padding(
        padding: const EdgeInsets.only(right: Space.sm),
        child: Semantics(
          selected: selected,
          child: PressSurface(
            onPressed: () => setState(() => _studentId = id),
            color: selected ? AppColors.yellow : AppColors.white,
            minHeight: 44,
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  const Icon(Icons.check, size: 18, color: AppColors.ink),
                  const SizedBox(width: Space.xs),
                ],
                Text(label, style: AppText.label),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Room for the chips' hard shadow.
      padding: const EdgeInsets.only(bottom: Lift.shadowOffset),
      child: Row(children: [chip('Kelas', null), for (final s in students) chip(s.name, s.id)]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.entries);

  final List<(String, Color)> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Space.md,
      children: [
        for (final (label, color) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: Space.xs),
              Text(label, style: AppText.muted),
            ],
          ),
      ],
    );
  }
}

const _axisStyle = TextStyle(fontFamily: 'Lexend', fontSize: 12, color: AppColors.inkMuted);

// 0 %, 50 %, 100 % on the left; light lines across.
FlTitlesData _titles({required Widget Function(double value, TitleMeta meta) bottom, double bottomInterval = 1}) {
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: 0.5,
        getTitlesWidget: (value, meta) => Text('${(value * 100).round()}%', style: _axisStyle),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: bottomInterval, getTitlesWidget: bottom),
    ),
  );
}

final _grid = FlGridData(
  drawVerticalLine: false,
  horizontalInterval: 0.5,
  getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.line, strokeWidth: 1),
);

// Solved rate and efficiency: each level's first try next to its latest try.
class _FirstVsLatestChart extends StatelessWidget {
  const _FirstVsLatestChart(this.p);

  final ProgressSummary p;

  BarChartGroupData _group(int x, double? first, double? latest) {
    // A null rate (e.g. no solved attempt yet, so no efficiency) draws no bar.
    BarChartRodData rod(double? value, Color color) => BarChartRodData(
      toY: value ?? 0,
      color: color,
      width: 28,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
    );
    return BarChartGroupData(x: x, barsSpace: 8, barRods: [rod(first, _firstColor), rod(latest, _latestColor)]);
  }

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 1,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: _grid,
        titlesData: _titles(
          bottom: (value, meta) => SideTitleWidget(
            meta: meta,
            child: Text(value == 0 ? 'Berhasil' : 'Efisiensi', style: _axisStyle),
          ),
        ),
        barGroups: [
          _group(0, p.first.solvedRate, p.latest.solvedRate),
          _group(1, p.first.efficiency, p.latest.efficiency),
        ],
      ),
    );
  }
}

// Solved rate and efficiency per day, oldest day on the left.
class _ByDayChart extends StatelessWidget {
  const _ByDayChart(this.p);

  final ProgressSummary p;

  LineChartBarData _line(double? Function(Summary s) rate, Color color) => LineChartBarData(
    spots: [
      for (var i = 0; i < p.byDay.length; i++)
        if (rate(p.byDay[i].summary) case final value?) FlSpot(i.toDouble(), value) else FlSpot.nullSpot,
    ],
    color: color,
    barWidth: 3,
    isCurved: false,
    dotData: FlDotData(
      getDotPainter: (_, _, _, _) =>
          FlDotCirclePainter(radius: 4, color: color, strokeWidth: 1.5, strokeColor: AppColors.ink),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final days = p.byDay;
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 1,
        // A single day still gets some room on both sides.
        minX: days.length == 1 ? -1 : 0,
        maxX: days.length == 1 ? 1 : days.length - 1.0,
        lineTouchData: const LineTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: _grid,
        titlesData: _titles(
          // About five dates at most, so the labels don't overlap.
          bottomInterval: (days.length / 5).ceilToDouble().clamp(1, double.infinity),
          bottom: (value, meta) {
            final i = value.toInt();
            if (value != i || i < 0 || i >= days.length) return const SizedBox.shrink();
            return SideTitleWidget(
              meta: meta,
              child: Text('${days[i].date.day}/${days[i].date.month}', style: _axisStyle),
            );
          },
        ),
        lineBarsData: [_line((s) => s.solvedRate, _latestColor), _line((s) => s.efficiency, AppColors.purpleDeep)],
      ),
    );
  }
}
