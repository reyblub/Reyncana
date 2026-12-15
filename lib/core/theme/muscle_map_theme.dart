// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ThemeExtension for muscle map shading, heatmap intensity, and trend charts.
@immutable
class MuscleMapTheme extends ThemeExtension<MuscleMapTheme> {
  const MuscleMapTheme({
    required this.muscleBase,
    required this.muscleSilhouette,
    required this.musclePrimary,
    required this.muscleSecondary,
    required this.muscleIdle,
    required this.muscleBorder,
    required this.muscleSelectedStroke,
    required this.setNone,
    required this.setLow,
    required this.setHigh,
    required this.heatL1,
    required this.heatL2,
    required this.heatL3,
    required this.heatL4,
    required this.chartMark,
    required this.chartGuide,
    required this.chartSelection,
  });

  final Color muscleBase;
  final Color muscleSilhouette;
  final Color musclePrimary;
  final Color muscleSecondary;
  final Color muscleIdle;
  final Color muscleBorder;
  final Color muscleSelectedStroke;
  final Color setNone;
  final Color setLow;
  final Color setHigh;
  final Color heatL1;
  final Color heatL2;
  final Color heatL3;
  final Color heatL4;
  final Color chartMark;
  final Color chartGuide;
  final Color chartSelection;

  factory MuscleMapTheme.fromColors(AppColors colors) {
    final muscleBase = Color.alphaBlend(
      colors.textPrimary.withValues(alpha: 0.11),
      colors.surface,
    );
    final muscleSilhouette = Color.alphaBlend(
      colors.textPrimary.withValues(alpha: 0.18),
      colors.surface,
    );
    final heatL1 = Color.lerp(colors.surfaceRaised, colors.action, 0.30)!;
    final heatL2 = Color.lerp(colors.surfaceRaised, colors.action, 0.55)!;
    final heatL3 = Color.lerp(colors.surfaceRaised, colors.action, 0.78)!;
    final heatL4 = colors.action;

    final mapL2 = Color.lerp(muscleBase, colors.action, 0.56)!;

    return MuscleMapTheme(
      muscleBase: muscleBase,
      muscleSilhouette: muscleSilhouette,
      musclePrimary: colors.action,
      muscleSecondary: Color.lerp(muscleBase, colors.action, 0.45)!,
      muscleIdle: muscleBase,
      muscleBorder: colors.surface,
      muscleSelectedStroke: colors.textPrimary,
      setNone: muscleBase,
      setLow: mapL2,
      setHigh: colors.action,
      heatL1: heatL1,
      heatL2: heatL2,
      heatL3: heatL3,
      heatL4: heatL4,
      chartMark: colors.chartBlue,
      chartGuide: colors.dividerSubtle,
      chartSelection: colors.textPrimary,
    );
  }

  /// Resolves the 5-step intensity ramp (0..4) shared by BodyMap & Heatmap.
  Color heatColor(int level) => switch (level) {
    <= 0 => setNone,
    1 => heatL1,
    2 => heatL2,
    3 => heatL3,
    _ => heatL4,
  };

  /// Resolves the 3-bucket Progress set-count color ("0 sets", "1-2 set", "3+ sets").
  Color setBucketColor(int completedSets) {
    if (completedSets <= 0) return setNone;
    if (completedSets <= 2) return setLow;
    return setHigh;
  }

  @override
  MuscleMapTheme copyWith({
    Color? muscleBase,
    Color? muscleSilhouette,
    Color? musclePrimary,
    Color? muscleSecondary,
    Color? muscleIdle,
    Color? muscleBorder,
    Color? muscleSelectedStroke,
    Color? setNone,
    Color? setLow,
    Color? setHigh,
    Color? heatL1,
    Color? heatL2,
    Color? heatL3,
    Color? heatL4,
    Color? chartMark,
    Color? chartGuide,
    Color? chartSelection,
  }) {
    return MuscleMapTheme(
      muscleBase: muscleBase ?? this.muscleBase,
      muscleSilhouette: muscleSilhouette ?? this.muscleSilhouette,
      musclePrimary: musclePrimary ?? this.musclePrimary,
      muscleSecondary: muscleSecondary ?? this.muscleSecondary,
      muscleIdle: muscleIdle ?? this.muscleIdle,
      muscleBorder: muscleBorder ?? this.muscleBorder,
      muscleSelectedStroke: muscleSelectedStroke ?? this.muscleSelectedStroke,
      setNone: setNone ?? this.setNone,
      setLow: setLow ?? this.setLow,
      setHigh: setHigh ?? this.setHigh,
      heatL1: heatL1 ?? this.heatL1,
      heatL2: heatL2 ?? this.heatL2,
      heatL3: heatL3 ?? this.heatL3,
      heatL4: heatL4 ?? this.heatL4,
      chartMark: chartMark ?? this.chartMark,
      chartGuide: chartGuide ?? this.chartGuide,
      chartSelection: chartSelection ?? this.chartSelection,
    );
  }

  @override
  MuscleMapTheme lerp(ThemeExtension<MuscleMapTheme>? other, double t) {
    if (other is! MuscleMapTheme) return this;
    return MuscleMapTheme(
      muscleBase: Color.lerp(muscleBase, other.muscleBase, t)!,
      muscleSilhouette: Color.lerp(
        muscleSilhouette,
        other.muscleSilhouette,
        t,
      )!,
      musclePrimary: Color.lerp(musclePrimary, other.musclePrimary, t)!,
      muscleSecondary: Color.lerp(muscleSecondary, other.muscleSecondary, t)!,
      muscleIdle: Color.lerp(muscleIdle, other.muscleIdle, t)!,
      muscleBorder: Color.lerp(muscleBorder, other.muscleBorder, t)!,
      muscleSelectedStroke: Color.lerp(
        muscleSelectedStroke,
        other.muscleSelectedStroke,
        t,
      )!,
      setNone: Color.lerp(setNone, other.setNone, t)!,
      setLow: Color.lerp(setLow, other.setLow, t)!,
      setHigh: Color.lerp(setHigh, other.setHigh, t)!,
      heatL1: Color.lerp(heatL1, other.heatL1, t)!,
      heatL2: Color.lerp(heatL2, other.heatL2, t)!,
      heatL3: Color.lerp(heatL3, other.heatL3, t)!,
      heatL4: Color.lerp(heatL4, other.heatL4, t)!,
      chartMark: Color.lerp(chartMark, other.chartMark, t)!,
      chartGuide: Color.lerp(chartGuide, other.chartGuide, t)!,
      chartSelection: Color.lerp(chartSelection, other.chartSelection, t)!,
    );
  }
}

extension MuscleMapThemeContext on BuildContext {
  MuscleMapTheme get muscleTheme => Theme.of(this).extension<MuscleMapTheme>()!;
}
