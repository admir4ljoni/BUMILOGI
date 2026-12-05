// The opening animation: the logo from the system splash slides up and the four arrow tiles
// drop in under it, then everything fades into the first screen. That screen is built
// underneath from the start, so its data loads while this plays.
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/tiles.dart';

const _logo = AssetImage('assets/logo.png');

// Android 12+ shows the launcher icon at 240 dp; the logo fills about 111 dp of it.
// Starting at that size makes the hand-over from the system splash seamless.
const _logoHeight = 111.0;
const _tileSize = 48.0;

class Splash extends StatefulWidget {
  const Splash({super.key, required this.child});

  final Widget child;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  var _done = false;
  var _started = false;

  @override
  void initState() {
    super.initState();
    // Keep the system splash up until the logo is decoded, so the first frame never shows a blank screen.
    WidgetsBinding.instance.deferFirstFrame();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _done = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    precacheImage(_logo, context).whenComplete(() {
      WidgetsBinding.instance.allowFirstFrame();
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _part(double begin, double end, Curve curve) =>
      CurvedAnimation(parent: _controller, curve: Interval(begin, end, curve: curve));

  @override
  Widget build(BuildContext context) {
    final skip = _done || MediaQuery.disableAnimationsOf(context);
    // The child stays first in the Stack either way, so removing the splash never rebuilds it.
    return Stack(
      children: [
        widget.child,
        if (!skip)
          FadeTransition(
            opacity: ReverseAnimation(_part(0.8, 1, Curves.easeOut)),
            child: ColoredBox(
              color: AppColors.white, // also blocks taps on the screen underneath
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SlideTransition(
                      // Starts centered like the system splash, ends above the tiles.
                      position: Tween(begin: const Offset(0, 0.32), end: Offset.zero)
                          .animate(_part(0, 0.35, Curves.easeOutCubic)),
                      child: const Image(image: _logo, height: _logoHeight, semanticLabel: 'BUMILOGI'),
                    ),
                    const SizedBox(height: Space.lg),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < commands.length; i++)
                          Padding(
                            padding: EdgeInsets.only(right: i == commands.length - 1 ? 0 : Space.sm),
                            child: ScaleTransition(
                              scale: _part(0.2 + 0.1 * i, 0.45 + 0.1 * i, Curves.easeOutBack),
                              child: _Tile(commands[i]),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// A small arrow tile like the toy's pieces: ink edge and hard shadow, no label.
class _Tile extends StatelessWidget {
  const _Tile(this.command);

  final String command;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _tileSize,
      height: _tileSize,
      decoration: BoxDecoration(
        color: tileColors[command],
        borderRadius: BorderRadius.circular(Radii.tile * _tileSize / 64),
        border: Border.all(color: AppColors.ink, width: Lift.edgeWidth),
        boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, Lift.shadowOffset))],
      ),
      child: Center(child: ArrowGlyph(command, size: 26)),
    );
  }
}
