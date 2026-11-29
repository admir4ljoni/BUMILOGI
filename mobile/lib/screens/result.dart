// Hasil: the server's verdict on a child's answer, after a replay of the pawn walking the program.
// Never shows the solution (the child may be looking); the shortest count is fine.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/board.dart';
import '../widgets/press_button.dart';
import '../widgets/tiles.dart';
import '../widgets/verdict.dart';

// What the teacher chose on Hasil; the system back button means `again`.
enum AfterResult { next, again, done }

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.level,
    required this.attempt,
    required this.studentName,
    this.nextStudentName,
  });

  final Level level;
  final Attempt attempt;
  final String studentName;
  final String? nextStudentName; // null for the last child in the class

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  // A still moment on the start cell before the pawn moves, so the teacher and child see where it
  // starts; the phone also finishes the page's slide-in during it.
  static const _holdMs = 700.0;
  // The longest one frame may advance the replay. A stall (a slow phone building the page, garbage
  // collection) then pauses the pawn instead of making it skip cells to catch up with the clock.
  static const _maxFrameMs = 34.0;

  late final _replay = Replay(widget.level, widget.attempt);
  late final _totalMs = _replay.duration.inMilliseconds.toDouble();
  late final _ticker = createTicker(_tick);
  // Replay time in ms (negative while holding); repaints the board through the painter's `repaint:`.
  final _elapsed = ValueNotifier<double>(-_holdMs);
  // The strip's ringed tile; changes a few times per replay, so only the strip rebuilds.
  final _active = ValueNotifier<int?>(null);
  Duration _lastFrame = Duration.zero;
  bool _started = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: no sliding, wobble or confetti; straight to the final pose and the verdict.
    if (MediaQuery.disableAnimationsOf(context)) {
      _finish();
    } else {
      _ticker.start();
    }
  }

  void _tick(Duration sinceStart) {
    final frameMs = (sinceStart - _lastFrame).inMicroseconds / 1000;
    _lastFrame = sinceStart;
    final ms = _elapsed.value + frameMs.clamp(0, _maxFrameMs);
    if (ms >= _totalMs) return setState(_finish);
    _elapsed.value = ms;
    if (ms >= 0) _active.value = _replay.activeAt(ms);
  }

  // Jumps to the end: the final pose, the failing tile ringed, the verdict shown. Also "Lewati".
  void _finish() {
    _ticker.stop();
    _elapsed.value = _totalMs;
    _active.value = _replay.activeAt(_totalMs);
    _done = true;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _elapsed.dispose();
    _active.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = verdictLook(widget.attempt);
    final next = widget.nextStudentName;
    return Scaffold(
      appBar: AppBar(title: Text('Hasil ${widget.studentName}')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    // The framed board is as tall as it is wide, plus its 10 px shadow.
                    final side = (constraints.maxHeight - 10).clamp(0.0, constraints.maxWidth).clamp(0.0, 480.0);
                    return Center(
                      child: SizedBox(
                        width: side,
                        child: BoardView(widget.level, painter: ReplayPainter(_replay, _elapsed)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: Space.md),
              Center(
                child: ValueListenableBuilder(
                  valueListenable: _active,
                  builder: (_, active, _) =>
                      ProgramStrip(widget.attempt.program, slots: false, tileSize: 30, active: active),
                ),
              ),
              const SizedBox(height: Space.md),
              Semantics(
                liveRegion: true,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                  decoration: BoxDecoration(
                    color: _done ? look.color : AppColors.cream,
                    borderRadius: BorderRadius.circular(Radii.input),
                  ),
                  child: Row(
                    children: [
                      Icon(_done ? look.icon : Icons.play_arrow, color: AppColors.ink),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Text(
                          _done ? verdictText(widget.attempt, widget.level) : 'Program berjalan…',
                          style: AppText.body.copyWith(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Space.md),
              if (!_done)
                PressButton(
                  label: 'Lewati',
                  icon: Icons.skip_next,
                  color: AppColors.white,
                  onPressed: () => setState(_finish),
                )
              else
                PressButton(
                  label: next == null ? 'Selesai' : 'Anak berikutnya: $next',
                  icon: next == null ? Icons.check : Icons.arrow_forward,
                  onPressed: () => Navigator.of(context).pop(next == null ? AfterResult.done : AfterResult.next),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(AfterResult.again),
                child: const Text('Ulangi anak ini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
