// A button that looks like a printed klik-klak piece: ink edge, hard shadow below, and it presses
// down 4 px (the shadow disappears) the moment a finger touches it.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class PressButton extends StatefulWidget {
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
  State<PressButton> createState() => _PressButtonState();
}

class _PressButtonState extends State<PressButton> {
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
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(999),
        // Keyboard/switch focus turns the edge into the purple focus ring.
        border: Border.all(
          color: _focused ? AppColors.purpleDeep : AppColors.ink,
          width: _focused ? 3 : Lift.edgeWidth,
        ),
        boxShadow: [
          BoxShadow(color: AppColors.ink, offset: Offset(0, showShadow ? Lift.shadowOffset : 0)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.busy)
            const Padding(
              padding: EdgeInsets.only(right: Space.sm),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink),
              ),
            )
          else if (widget.icon != null)
            Padding(
              padding: const EdgeInsets.only(right: Space.sm),
              child: Icon(widget.icon, size: 20, color: AppColors.ink),
            ),
          Flexible(child: Text(widget.label, style: AppText.label, textAlign: TextAlign.center)),
        ],
      ),
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _enabled,
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (focused) => setState(() => _focused = focused),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call()),
          },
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
