// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Controlled weight hierarchy from desain.md & openGym typography rules.
abstract final class AppTypography {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle largeTitle(Color color) => TextStyle(
    fontSize: 34,
    height: 1.08,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle pageTitle(Color color) => TextStyle(
    fontSize: 26,
    height: 32 / 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle sectionTitle(Color color) => TextStyle(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.35,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle summaryNumber(Color color) => TextStyle(
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.75,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle headline(Color color) => TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle body(Color color) => TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.15,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle label(Color color) => TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.08,
    color: color,
    fontFeatures: tabular,
  );

  static TextStyle caption(Color color) => TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: color,
    fontFeatures: tabular,
  );

  static TextTheme buildTextTheme(Color primary, Color secondary) => TextTheme(
    displaySmall: largeTitle(primary),
    headlineMedium: pageTitle(primary),
    headlineSmall: sectionTitle(primary),
    titleLarge: sectionTitle(primary),
    titleMedium: headline(primary),
    titleSmall: label(primary),
    bodyLarge: body(primary),
    bodyMedium: body(primary),
    bodySmall: caption(secondary),
    labelLarge: label(primary),
    labelMedium: label(secondary),
    labelSmall: caption(secondary),
  );
}
