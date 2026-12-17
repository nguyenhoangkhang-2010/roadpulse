import 'package:flutter/material.dart';

import 'tokens.dart';

/// Tap target that shrinks slightly while pressed, the app's single press
/// feedback (no ink ripples). Releasing mid-animation reverses it smoothly.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.pressedScale = 0.96,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final double pressedScale;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _down ? widget.pressedScale : 1,
            duration: Motion.of(context, Motion.quick),
            curve: Motion.curve,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.45,
              duration: Motion.of(context, Motion.quick),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
