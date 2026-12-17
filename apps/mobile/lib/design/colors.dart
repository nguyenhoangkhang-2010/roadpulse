import 'package:flutter/material.dart';

/// RoadPulse color tokens.
///
/// Light mode is warm paper with a signal-orange accent; dark mode is a cool
/// graphite with a softer, brighter accent. They are tuned separately rather
/// than inverted from one another.
@immutable
class RPColors extends ThemeExtension<RPColors> {
  const RPColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.fill,
    required this.label,
    required this.labelSecondary,
    required this.labelTertiary,
    required this.separator,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.glassTint,
    required this.glassHighlight,
    required this.glassStroke,
    required this.shadow,
    required this.pothole,
    required this.crack,
    required this.flood,
    required this.other,
  });

  // Neutrals
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color fill;
  final Color label;
  final Color labelSecondary;
  final Color labelTertiary;
  final Color separator;

  // Accent and semantics
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  // Liquid glass material
  final Color glassTint;
  final Color glassHighlight;
  final Color glassStroke;
  final Color shadow;

  // Report categories (map data)
  final Color pothole;
  final Color crack;
  final Color flood;
  final Color other;

  static const light = RPColors(
    background: Color(0xFFF4F3F0),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    fill: Color(0xFFEFEEEA),
    label: Color(0xFF111214),
    labelSecondary: Color(0xFF63636A),
    labelTertiary: Color(0xFF9B9BA2),
    separator: Color(0xFFE4E3DF),
    accent: Color(0xFFD4520B),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF1E9E57),
    warning: Color(0xFFB87300),
    danger: Color(0xFFD63939),
    info: Color(0xFF1F6FE0),
    glassTint: Color(0xA8FFFFFF),
    glassHighlight: Color(0x66FFFFFF),
    glassStroke: Color(0xB3FFFFFF),
    // Strong enough to lift glass off a white sheet without looking heavy.
    shadow: Color(0x29000000),
    pothole: Color(0xFFD63939),
    crack: Color(0xFFB87300),
    flood: Color(0xFF1F6FE0),
    other: Color(0xFF6B6F78),
  );

  static const dark = RPColors(
    background: Color(0xFF0A0B0D),
    surface: Color(0xFF151619),
    surfaceRaised: Color(0xFF1E1F23),
    fill: Color(0xFF25262B),
    label: Color(0xFFF4F4F6),
    labelSecondary: Color(0xFFA3A3AB),
    labelTertiary: Color(0xFF6E6E76),
    separator: Color(0xFF2A2B30),
    accent: Color(0xFFFF8A47),
    onAccent: Color(0xFF1C0D04),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFFB340),
    danger: Color(0xFFFF6961),
    info: Color(0xFF5AA9FF),
    glassTint: Color(0x8C1B1C20),
    glassHighlight: Color(0x14FFFFFF),
    glassStroke: Color(0x26FFFFFF),
    shadow: Color(0x59000000),
    pothole: Color(0xFFFF6961),
    crack: Color(0xFFFFB340),
    flood: Color(0xFF5AA9FF),
    other: Color(0xFFA1A5AE),
  );

  @override
  RPColors copyWith() => this;

  @override
  RPColors lerp(covariant RPColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return RPColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      fill: l(fill, other.fill),
      label: l(label, other.label),
      labelSecondary: l(labelSecondary, other.labelSecondary),
      labelTertiary: l(labelTertiary, other.labelTertiary),
      separator: l(separator, other.separator),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      danger: l(danger, other.danger),
      info: l(info, other.info),
      glassTint: l(glassTint, other.glassTint),
      glassHighlight: l(glassHighlight, other.glassHighlight),
      glassStroke: l(glassStroke, other.glassStroke),
      shadow: l(shadow, other.shadow),
      pothole: l(pothole, other.pothole),
      crack: l(crack, other.crack),
      flood: l(flood, other.flood),
      other: l(this.other, other.other),
    );
  }
}

extension RPColorsContext on BuildContext {
  RPColors get rp => Theme.of(this).extension<RPColors>()!;
}
