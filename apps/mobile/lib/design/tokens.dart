import 'package:flutter/widgets.dart';

/// 4-pt spacing scale.
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class Radii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double sheet = 28;
  static const double capsule = 999;
}

/// Motion tokens. Every duration goes through [Motion.of] so the system
/// "reduce motion" setting turns animations into instant state changes.
abstract final class Motion {
  static const quick = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 280);
  static const emphasized = Duration(milliseconds: 460);

  /// Fast start, long gentle settle; no overshoot.
  static const Curve curve = Cubic(0.32, 0.72, 0, 1);

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Type scale modelled on the iOS text styles. The font family is left to the
/// platform: San Francisco on iOS, Roboto on Android.
abstract final class RPText {
  static const largeTitle = TextStyle(
    fontSize: 34,
    height: 41 / 34,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );
  static const title1 = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );
  static const title2 = TextStyle(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );
  static const title3 = TextStyle(fontSize: 20, height: 25 / 20, fontWeight: FontWeight.w600);
  static const headline = TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );
  static const body = TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
  );
  static const callout = TextStyle(
    fontSize: 16,
    height: 21 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.15,
  );
  static const subhead = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
  );
  static const footnote = TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static const caption = TextStyle(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500);
  static const tabLabel = TextStyle(fontSize: 11, height: 13 / 11, fontWeight: FontWeight.w600);

  static const tabular = [FontFeature.tabularFigures()];
}

/// Space the floating tab bar takes at the bottom of every screen
/// (bar height + its margin), excluding the device safe area.
const double kTabBarClearance = 64 + Space.sm;
