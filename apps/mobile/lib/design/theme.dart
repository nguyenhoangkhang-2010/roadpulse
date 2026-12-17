import 'package:flutter/material.dart';

import 'colors.dart';
import 'tokens.dart';

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? RPColors.light : RPColors.dark;
  final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness).copyWith(
    primary: c.accent,
    onPrimary: c.onAccent,
    surface: c.surface,
    onSurface: c.label,
    onSurfaceVariant: c.labelSecondary,
    outlineVariant: c.separator,
    error: c.danger,
  );

  final text = TextTheme(
    displaySmall: RPText.largeTitle,
    headlineMedium: RPText.title1,
    headlineSmall: RPText.title2,
    titleLarge: RPText.title3,
    titleMedium: RPText.headline,
    bodyLarge: RPText.body,
    bodyMedium: RPText.subhead,
    bodySmall: RPText.footnote,
    labelLarge: RPText.headline,
    labelMedium: RPText.caption,
    labelSmall: RPText.tabLabel,
  ).apply(bodyColor: c.label, displayColor: c.label);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    textTheme: text,
    extensions: [c],
    // Feedback comes from press-scaling and haptics, not ink ripples.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      modalBarrierColor: Color(0x52000000),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
