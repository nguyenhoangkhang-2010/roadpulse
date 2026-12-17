import 'dart:ui';

import 'package:flutter/material.dart';

import 'colors.dart';
import 'tokens.dart';

enum GlassTone {
  /// Follows the app's light/dark theme.
  adaptive,

  /// Always dark: for controls floating over the camera feed.
  dark,
}

/// Liquid-glass material for floating controls: tab bar, toolbars, overlays.
///
/// Not for content. Lists and detail views sit on solid surfaces so text stays
/// readable. With "increase contrast" on, it falls back to a solid surface.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = Radii.capsule,
    this.padding = EdgeInsets.zero,
    this.tone = GlassTone.adaptive,
    this.blur = 24,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final GlassTone tone;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final c = tone == GlassTone.dark ? RPColors.dark : context.rp;
    final solid = MediaQuery.highContrastOf(context);
    final shape = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            // Tint layer
            decoration: BoxDecoration(color: solid ? c.surfaceRaised : c.glassTint),
            child: DecoratedBox(
              // Light catching the top edge, plus a hairline rim.
              decoration: BoxDecoration(
                borderRadius: shape,
                border: Border.all(color: c.glassStroke, width: 0.7),
                gradient: solid
                    ? null
                    : LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [c.glassHighlight, c.glassHighlight.withValues(alpha: 0)],
                      ),
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
