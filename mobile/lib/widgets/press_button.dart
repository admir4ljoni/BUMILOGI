// Things you can tap look like printed klik-klak pieces: ink edge, hard shadow below, and they
// press down 4 px (the shadow disappears) the moment a finger touches them.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

// The pressable piece itself, any shape: PressButton is a pill, cards are rounded rectangles.
class PressSurface extends StatefulWidget {
  const PressSurface({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = AppColors.white,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.minHeight = 0,
    this.busy = false,
  });

  final Widget child;
  final VoidCallback? onPressed; // null = disabled
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final double minHeight;
  final bool busy; // ignores taps but doesn't look disabled (the button shows a spinner)

  @override
  State<PressSurface> createState() => _PressSurfaceState();
}

class _PressSurfaceState extends State<PressSurface> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.busy;

  void _setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final down = _pressed && _enabled;
    final showShadow = _enabled && !down;

    final face = AnimatedContainer(
      duration: Lift.pressDuration,
      curve: Lift.pressCurve,
      transform: Matrix4.translationValues(0, down ? Lift.shadowOffset : 0, 0),
      constraints: BoxConstraints(minHeight: widget.minHeight),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(widget.radius),
        // Keyboard/switch focus turns the edge into the purple focus ring.
        border: Border.all(
          color: _focused ? AppColors.purpleDeep : AppColors.ink,
          width: _focused ? 3 : Lift.edgeWidth,
        ),
        boxShadow: [BoxShadow(color: AppColors.ink, offset: Offset(0, showShadow ? Lift.shadowOffset : 0))],
      ),
      child: widget.child,
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _enabled,
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (focused) => setState(() => _focused = focused),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call())},
          // Listener, not onTapDown: a tap recognizer inside a scroll view waits ~100 ms before
          // reporting the touch, and the press must show within one frame.
          child: Listener(
            onPointerDown: (_) => _setPressed(true),
            onPointerUp: (_) => _setPressed(false),
            onPointerCancel: (_) => _setPressed(false),
            child: GestureDetector(
              onTap: _enabled ? widget.onPressed : null,
              child: Padding(
                // Room for the shadow, so it never overlaps what comes below.
                padding: const EdgeInsets.only(bottom: Lift.shadowOffset),
                child: _enabled || widget.busy ? face : Opacity(opacity: 0.5, child: face),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PressButton extends StatelessWidget {
  const PressButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.orange,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed; // null = disabled
  final Color color;
  final IconData? icon;
  final bool busy; // shows a spinner and ignores taps, so a double tap can't send twice

  @override
  Widget build(BuildContext context) {
    return PressSurface(
      onPressed: onPressed,
      color: color,
      busy: busy,
      minHeight: 52,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy)
            const Padding(
              padding: EdgeInsets.only(right: Space.sm),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink),
              ),
            )
          else if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: Space.sm),
              child: Icon(icon, size: 20, color: AppColors.ink),
            ),
          Flexible(
            child: Text(label, style: AppText.label, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
