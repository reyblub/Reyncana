// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Design spacing, radius, hairline, and motion constants from desain.md & openGym.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double wideBreakpoint = 600;
  static const double maxContentWidth = 560;
  static const double minTouchTarget = 48;
  static const double centerAddButton = 54;
  static const double hairline = 0.5;
  static const double listIconInset = 55;

  /// Horizontal page margin: 16 dp on phone, 24 dp on width >= 600 dp.
  static double pageMargin(double width) => width >= wideBreakpoint ? lg : base;
}

abstract final class AppRadius {
  static const double iconBadge = 7;
  static const double sm = 8;
  static const double control = 12;
  static const double card = 14;
  static const double panel = 16;
  static const double sheet = 22;
  static const double pill = 99;
}

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration medium = Duration(milliseconds: 220);
  static const Curve easeOut = Cubic(0.32, 0.72, 0, 1);
  static const double pressScale = 0.975;

  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
