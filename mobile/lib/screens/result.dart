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
  late final _replay = Replay(widget.level, widget.attempt);
  late final _controller = AnimationController(vsync: this, duration: _replay.duration);
  // The strip's ringed tile; changes a few times per replay, so only the strip rebuilds.
  final _active = ValueNotifier<int?>(null);
  bool _started = false;
  Animation<double>? _route; // the page's slide-in
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: no sliding, wobble or confetti; straight to the final pose and the verdict.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      _active.value = _replay.activeAt(_replay.duration.inMilliseconds.toDouble());
      _done = true;
      return;
    }
    _controller.addListener(() {
      _active.value = _replay.activeAt(_controller.value * _replay.duration.inMilliseconds);
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) setState(() => _done = true);
    });
    // Start once the page has slid in: the replay's clock runs from its first frame, so frames lost
    // to building the page on a slow phone would otherwise make the pawn skip the first cells.
    _route = ModalRoute.of(context)?.animation;
    if (_route == null || _route!.isCompleted) {
      _controller.forward();
    } else {
      _route!.addStatusListener(_startWhenShown);
    }
  }

  void _startWhenShown(AnimationStatus status) {
    if (!status.isCompleted) return;
    _route!.removeStatusListener(_startWhenShown);
    _controller.forward();
  }

  @override
  void dispose() {
    _route?.removeStatusListener(_startWhenShown);
    _controller.dispose();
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
                        child: BoardView(widget.level, painter: ReplayPainter(_replay, _controller)),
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
                  onPressed: () => _controller.value = 1,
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
