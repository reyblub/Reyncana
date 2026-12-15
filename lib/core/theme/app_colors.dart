// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Eight accent color choices adapted from openGym's Apple-system accent ramp.
enum AccentKey {
  lime('lime', 'Lime'),
  sky('sky', 'System Blue'),
  orange('orange', 'Orange'),
  violet('violet', 'Violet'),
  pink('pink', 'Pink'),
  red('red', 'Red'),
  teal('teal', 'Teal'),
  gold('gold', 'Gold');

  const AccentKey(this.id, this.label);
  final String id;
  final String label;

  static AccentKey fromId(String? value) {
    for (final item in values) {
      if (item.id == value) return item;
    }
    return AccentKey.sky;
  }
}

/// Concrete dark/light foreground & pressed shades for a single [AccentKey].
class AccentPalette {
  const AccentPalette({
    required this.key,
    required this.darkAction,
    required this.darkPressed,
    required this.darkOnAction,
    required this.lightAction,
    required this.lightPressed,
    required this.lightOnAction,
  });

  final AccentKey key;
  final Color darkAction;
  final Color darkPressed;
  final Color darkOnAction;
  final Color lightAction;
  final Color lightPressed;
  final Color lightOnAction;

  Color actionFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkAction : lightAction;

  Color pressedFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkPressed : lightPressed;

  Color onActionFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkOnAction : lightOnAction;
}

/// Exact openGym accent palettes with WCAG AA-verified `onAction` foregrounds.
const Map<AccentKey, AccentPalette> accentPalettes = {
  AccentKey.lime: AccentPalette(
    key: AccentKey.lime,
    darkAction: Color(0xFFB9EF78),
    darkPressed: Color(0xFF248A3D),
    darkOnAction: Color(0xFF000000),
    lightAction: Color(0xFFA8E777),
    lightPressed: Color(0xFF248A3D),
    lightOnAction: Color(0xFF000000),
  ),
  AccentKey.sky: AccentPalette(
    key: AccentKey.sky,
    darkAction: Color(0xFF0A84FF),
    darkPressed: Color(0xFF0060DF),
    darkOnAction: Color(0xFFFFFFFF),
    lightAction: Color(0xFF007AFF),
    lightPressed: Color(0xFF0060DF),
    lightOnAction: Color(0xFFFFFFFF),
  ),
  AccentKey.orange: AccentPalette(
    key: AccentKey.orange,
    darkAction: Color(0xFFFF9F0A),
    darkPressed: Color(0xFFC76B00),
    darkOnAction: Color(0xFF000000),
    lightAction: Color(0xFFFF9500),
    lightPressed: Color(0xFFC76B00),
    lightOnAction: Color(0xFF000000),
  ),
  AccentKey.violet: AccentPalette(
    key: AccentKey.violet,
    darkAction: Color(0xFFBF5AF2),
    darkPressed: Color(0xFF8944AB),
    darkOnAction: Color(0xFFFFFFFF),
    lightAction: Color(0xFFAF52DE),
    lightPressed: Color(0xFF8944AB),
    lightOnAction: Color(0xFFFFFFFF),
  ),
  AccentKey.pink: AccentPalette(
    key: AccentKey.pink,
    darkAction: Color(0xFFFF375F),
    darkPressed: Color(0xFFD70036),
    darkOnAction: Color(0xFFFFFFFF),
    lightAction: Color(0xFFFF2D55),
    lightPressed: Color(0xFFD70036),
    lightOnAction: Color(0xFFFFFFFF),
  ),
  AccentKey.red: AccentPalette(
    key: AccentKey.red,
    darkAction: Color(0xFFFF453A),
    darkPressed: Color(0xFFD70015),
    darkOnAction: Color(0xFFFFFFFF),
    lightAction: Color(0xFFFF3B30),
    lightPressed: Color(0xFFD70015),
    lightOnAction: Color(0xFFFFFFFF),
  ),
  AccentKey.teal: AccentPalette(
    key: AccentKey.teal,
    darkAction: Color(0xFF40C8E0),
    darkPressed: Color(0xFF0071A4),
    darkOnAction: Color(0xFF000000),
    lightAction: Color(0xFF30B0C7),
    lightPressed: Color(0xFF0071A4),
    lightOnAction: Color(0xFF000000),
  ),
  AccentKey.gold: AccentPalette(
    key: AccentKey.gold,
    darkAction: Color(0xFFFFD60A),
    darkPressed: Color(0xFFB25000),
    darkOnAction: Color(0xFF000000),
    lightAction: Color(0xFFFFCC00),
    lightPressed: Color(0xFFB25000),
    lightOnAction: Color(0xFF000000),
  ),
};

/// Theme extension carrying openGym neutral surface ramp and status tokens.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surfaceElevated,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceControl,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.divider,
    required this.dividerSubtle,
    required this.action,
    required this.actionPressed,
    required this.onAction,
    required this.actionSoft,
    required this.actionLine,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
    required this.gold,
    required this.chartBlue,
    required this.indigo,
    required this.teal,
    required this.purple,
    required this.pink,
    required this.grey,
  });

  final Color canvas;
  final Color surfaceElevated;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceControl;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;
  final Color divider;
  final Color dividerSubtle;
  final Color action;
  final Color actionPressed;
  final Color onAction;
  final Color actionSoft;
  final Color actionLine;
  final Color error;
  final Color onError;
  final Color success;
  final Color warning;
  final Color gold;
  final Color chartBlue;
  final Color indigo;
  final Color teal;
  final Color purple;
  final Color pink;
  final Color grey;

  factory AppColors.from(Brightness brightness, AccentKey accentKey) {
    final palette =
        accentPalettes[accentKey] ?? accentPalettes[AccentKey.sky]!;
    final action = palette.actionFor(brightness);
    final pressed = palette.pressedFor(brightness);
    final onAction = palette.onActionFor(brightness);
    final isDark = brightness == Brightness.dark;

    if (isDark) {
      return AppColors(
        canvas: const Color(0xFF000000),
        surfaceElevated: const Color(0xFF171719),
        surface: const Color(0xFF1C1C1E),
        surfaceRaised: const Color(0xFF2C2C2E),
        surfaceControl: const Color(0xFF3A3A3C),
        textPrimary: const Color(0xFFFFFFFF),
        textSecondary: const Color(0x99EBEBF5),
        textMuted: const Color(0xFFAEAEB2),
        textFaint: const Color(0x2EEBEBF5),
        divider: const Color(0xFF38383A),
        dividerSubtle: const Color(0xFF323234),
        action: action,
        actionPressed: pressed,
        onAction: onAction,
        actionSoft: action.withValues(alpha: 0.16),
        actionLine: action.withValues(alpha: 0.38),
        error: const Color(0xFFFF453A),
        onError: const Color(0xFFFFFFFF),
        success: const Color(0xFF30D158),
        warning: const Color(0xFFFF9F0A),
        gold: const Color(0xFFFFD60A),
        chartBlue: const Color(0xFF0A84FF),
        indigo: const Color(0xFF5E5CE6),
        teal: const Color(0xFF40C8E0),
        purple: const Color(0xFFBF5AF2),
        pink: const Color(0xFFFF375F),
        grey: const Color(0xFF8E8E93),
      );
    }

    return AppColors(
      canvas: const Color(0xFFF2F2F7),
      surfaceElevated: const Color(0xFFF7F7FA),
      surface: const Color(0xFFFFFFFF),
      surfaceRaised: const Color(0xFFECECEF),
      surfaceControl: const Color(0xFFE3E3E8),
      textPrimary: const Color(0xFF000000),
      textSecondary: const Color(0xFF54545B),
      textMuted: const Color(0xFF667168),
      textFaint: const Color(0x293C3C43),
      divider: const Color(0x4A3C3C43),
      dividerSubtle: const Color(0x333C3C43),
      action: action,
      actionPressed: pressed,
      onAction: onAction,
      actionSoft: action.withValues(alpha: 0.16),
      actionLine: action.withValues(alpha: 0.38),
      error: const Color(0xFFFF3B30),
      onError: const Color(0xFFFFFFFF),
      success: const Color(0xFF34C759),
      warning: const Color(0xFFFF9500),
      gold: const Color(0xFFFFCC00),
      chartBlue: const Color(0xFF007AFF),
      indigo: const Color(0xFF5856D6),
      teal: const Color(0xFF30B0C7),
      purple: const Color(0xFFAF52DE),
      pink: const Color(0xFFFF2D55),
      grey: const Color(0xFF8E8E93),
    );
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surfaceElevated,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceControl,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? divider,
    Color? dividerSubtle,
    Color? action,
    Color? actionPressed,
    Color? onAction,
    Color? actionSoft,
    Color? actionLine,
    Color? error,
    Color? onError,
    Color? success,
    Color? warning,
    Color? gold,
    Color? chartBlue,
    Color? indigo,
    Color? teal,
    Color? purple,
    Color? pink,
    Color? grey,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceControl: surfaceControl ?? this.surfaceControl,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      divider: divider ?? this.divider,
      dividerSubtle: dividerSubtle ?? this.dividerSubtle,
      action: action ?? this.action,
      actionPressed: actionPressed ?? this.actionPressed,
      onAction: onAction ?? this.onAction,
      actionSoft: actionSoft ?? this.actionSoft,
      actionLine: actionLine ?? this.actionLine,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      gold: gold ?? this.gold,
      chartBlue: chartBlue ?? this.chartBlue,
      indigo: indigo ?? this.indigo,
      teal: teal ?? this.teal,
      purple: purple ?? this.purple,
      pink: pink ?? this.pink,
      grey: grey ?? this.grey,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceControl: Color.lerp(surfaceControl, other.surfaceControl, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      dividerSubtle: Color.lerp(dividerSubtle, other.dividerSubtle, t)!,
      action: Color.lerp(action, other.action, t)!,
      actionPressed: Color.lerp(actionPressed, other.actionPressed, t)!,
      onAction: Color.lerp(onAction, other.onAction, t)!,
      actionSoft: Color.lerp(actionSoft, other.actionSoft, t)!,
      actionLine: Color.lerp(actionLine, other.actionLine, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      chartBlue: Color.lerp(chartBlue, other.chartBlue, t)!,
      indigo: Color.lerp(indigo, other.indigo, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      pink: Color.lerp(pink, other.pink, t)!,
      grey: Color.lerp(grey, other.grey, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
