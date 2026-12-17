import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colors.dart';
import 'glass.dart';
import 'pressable.dart';
import 'tokens.dart';

enum RPButtonStyle { filled, tinted }

/// Capsule button. `filled` for the one primary action on a screen,
/// `tinted` for secondary actions such as "Thử lại".
class RPButton extends StatelessWidget {
  const RPButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = RPButtonStyle.filled,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final RPButtonStyle style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final filled = style == RPButtonStyle.filled;
    final fg = filled ? c.onAccent : c.accent;
    return Pressable(
      onPressed: onPressed,
      child: Container(
        height: compact ? 40 : 54,
        padding: EdgeInsets.symmetric(horizontal: compact ? Space.md : Space.xl),
        decoration: BoxDecoration(
          color: filled ? c.accent : c.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Radii.capsule),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 18 : 20, color: fg),
              const SizedBox(width: Space.xs),
            ],
            Text(
              label,
              style: (compact ? RPText.subhead : RPText.headline).copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round glass button for map and overlay toolbars.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.tone = GlassTone.adaptive,
    this.busy = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final GlassTone tone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = tone == GlassTone.dark ? RPColors.dark : context.rp;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: tooltip,
        pressedScale: 0.9,
        child: Glass(
          tone: tone,
          child: SizedBox.square(
            dimension: 46,
            child: Center(
              child: busy
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: c.label),
                    )
                  : Icon(icon, size: 21, color: c.label),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered message for empty and error states, with an optional action.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
            child: Icon(icon, size: 26, color: iconColor ?? c.labelSecondary),
          ),
          const SizedBox(height: Space.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: RPText.headline.copyWith(color: c.label),
          ),
          const SizedBox(height: Space.xxs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: RPText.subhead.copyWith(color: c.labelSecondary),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: Space.md),
            RPButton(
              label: actionLabel!,
              onPressed: onAction,
              style: RPButtonStyle.tinted,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// Placeholder block that breathes while content loads.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, required this.height, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_controller),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: c.fill,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Transient glass banner that drops in from the top, then leaves on its own.
/// Announced to screen readers as a live region.
void showToast(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_rounded,
  Color? iconColor,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      message: message,
      icon: icon,
      iconColor: iconColor,
      onDismissed: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.message,
    required this.icon,
    required this.onDismissed,
    this.iconColor,
  });

  final String message;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onDismissed;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _controller.duration = Motion.of(context, Motion.standard);
    _run();
  }

  Future<void> _run() async {
    await _controller.forward();
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final curved = CurvedAnimation(parent: _controller, curve: Motion.curve);
    return Positioned(
      top: MediaQuery.paddingOf(context).top + Space.xs,
      left: Space.md,
      right: Space.md,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -1.4), end: Offset.zero).animate(curved),
        child: FadeTransition(
          opacity: curved,
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Material(
                type: MaterialType.transparency,
                child: Glass(
                  padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.lg, Space.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 22, color: widget.iconColor ?? c.success),
                      const SizedBox(width: Space.xs),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: RPText.subhead.copyWith(
                            color: c.label,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small helper so every selection change feels the same.
void selectionHaptic() => HapticFeedback.selectionClick();
