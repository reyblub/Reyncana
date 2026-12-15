// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/constants/muscle_ids.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/muscle_map_theme.dart';
import '../../core/utils/svg_path_parser.dart';
import '../widgets/segmented_pill.dart';

enum BodyMapMode { picker, detail, progress }

/// Interactive anatomical front/back muscle map powered by MIT MuscleMap SVG geometry.
class BodyMap extends StatefulWidget {
  const BodyMap({
    super.key,
    required this.mode,
    this.gender = 'male',
    this.setCounts = const {},
    this.primaryMuscle,
    this.secondaryMuscles = const {},
    this.selectedMuscle,
    this.onMuscleTap,
    this.maxFigureHeight = 200,
  });

  final BodyMapMode mode;
  final String gender;
  final Map<MuscleId, int> setCounts;
  final MuscleId? primaryMuscle;
  final Set<MuscleId> secondaryMuscles;
  final MuscleId? selectedMuscle;
  final ValueChanged<MuscleId>? onMuscleTap;
  final double maxFigureHeight;

  @override
  State<BodyMap> createState() => _BodyMapState();
}

class _BodyMapState extends State<BodyMap> {
  bool _showFront = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final frontView = BodyGeometryCache.resolve(widget.gender, front: true);
    final backView = BodyGeometryCache.resolve(widget.gender, front: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 300;
        if (narrow) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedPill<bool>(
                compact: true,
                value: _showFront,
                onChanged: (front) => setState(() => _showFront = front),
                options: const [
                  SegmentedOption(value: true, label: 'Front'),
                  SegmentedOption(value: false, label: 'Back'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _BodyFigureSide(
                label: _showFront ? 'Front' : 'Back',
                view: _showFront ? frontView : backView,
                height: widget.maxFigureHeight,
                colorForMuscle: (id) => _colorForMuscle(context, id),
                selectedMuscle: widget.selectedMuscle,
                onMuscleTap: widget.onMuscleTap,
                labelColor: colors.textMuted,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BodyFigureSide(
                label: 'Front',
                view: frontView,
                height: widget.maxFigureHeight,
                colorForMuscle: (id) => _colorForMuscle(context, id),
                selectedMuscle: widget.selectedMuscle,
                onMuscleTap: widget.onMuscleTap,
                labelColor: colors.textMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _BodyFigureSide(
                label: 'Back',
                view: backView,
                height: widget.maxFigureHeight,
                colorForMuscle: (id) => _colorForMuscle(context, id),
                selectedMuscle: widget.selectedMuscle,
                onMuscleTap: widget.onMuscleTap,
                labelColor: colors.textMuted,
              ),
            ),
          ],
        );
      },
    );
  }

  Color _colorForMuscle(BuildContext context, MuscleId id) {
    final mapTheme = context.muscleTheme;
    return switch (widget.mode) {
      BodyMapMode.picker =>
        widget.selectedMuscle == id
            ? mapTheme.musclePrimary
            : mapTheme.muscleIdle,
      BodyMapMode.detail =>
        widget.primaryMuscle == id
            ? mapTheme.musclePrimary
            : widget.secondaryMuscles.contains(id)
            ? mapTheme.muscleSecondary
            : mapTheme.muscleIdle,
      BodyMapMode.progress => mapTheme.setBucketColor(
        widget.setCounts[id] ?? 0,
      ),
    };
  }
}

class _BodyFigureSide extends StatelessWidget {
  const _BodyFigureSide({
    required this.label,
    required this.view,
    required this.height,
    required this.colorForMuscle,
    required this.selectedMuscle,
    required this.onMuscleTap,
    required this.labelColor,
  });

  final String label;
  final ParsedBodyView view;
  final double height;
  final Color Function(MuscleId) colorForMuscle;
  final MuscleId? selectedMuscle;
  final ValueChanged<MuscleId>? onMuscleTap;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final mapTheme = context.muscleTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: AspectRatio(
            aspectRatio: view.viewBox.width / view.viewBox.height,
            child: LayoutBuilder(
              builder: (context, box) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: onMuscleTap == null
                      ? null
                      : (details) {
                          final hit = _hitTest(
                            details.localPosition,
                            Size(box.maxWidth, box.maxHeight),
                          );
                          if (hit != null) onMuscleTap!(hit);
                        },
                  child: CustomPaint(
                    size: Size(box.maxWidth, box.maxHeight),
                    painter: _BodyViewPainter(
                      view: view,
                      mapTheme: mapTheme,
                      colorForMuscle: colorForMuscle,
                      selectedMuscle: selectedMuscle,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: TextStyle(fontSize: 12, color: labelColor)),
      ],
    );
  }

  MuscleId? _hitTest(Offset localPosition, Size canvasSize) {
    final scaleX = view.viewBox.width / canvasSize.width;
    final scaleY = view.viewBox.height / canvasSize.height;
    final svgPoint = Offset(
      view.viewBox.left + localPosition.dx * scaleX,
      view.viewBox.top + localPosition.dy * scaleY,
    );
    for (final region in view.regions.reversed) {
      final muscleId = region.muscleId;
      if (muscleId == null) continue;
      for (final path in region.paths) {
        if (path.contains(svgPoint)) return muscleId;
      }
    }
    return null;
  }
}

class _BodyViewPainter extends CustomPainter {
  const _BodyViewPainter({
    required this.view,
    required this.mapTheme,
    required this.colorForMuscle,
    required this.selectedMuscle,
  });

  final ParsedBodyView view;
  final MuscleMapTheme mapTheme;
  final Color Function(MuscleId) colorForMuscle;
  final MuscleId? selectedMuscle;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / view.viewBox.width;
    final scaleY = size.height / view.viewBox.height;

    canvas.save();
    canvas.scale(scaleX, scaleY);
    canvas.translate(-view.viewBox.left, -view.viewBox.top);

    final borderPaint = Paint()
      ..color = mapTheme.muscleBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round;

    final selectedPaint = Paint()
      ..color = mapTheme.muscleSelectedStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (final region in view.regions) {
      final muscleId = region.muscleId;
      fillPaint.color = muscleId == null
          ? mapTheme.muscleSilhouette
          : colorForMuscle(muscleId);

      for (final path in region.paths) {
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, borderPaint);
      }
    }

    if (selectedMuscle != null) {
      for (final region in view.regions) {
        if (region.muscleId != selectedMuscle) continue;
        for (final path in region.paths) {
          canvas.drawPath(path, selectedPaint);
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyViewPainter oldDelegate) =>
      oldDelegate.view != view ||
      oldDelegate.mapTheme != mapTheme ||
      oldDelegate.selectedMuscle != selectedMuscle;
}

/// Legend matching desain.md §L07 ("0 sets", "1-2 set", "3+ sets").
class BodyMapSetLegend extends StatelessWidget {
  const BodyMapSetLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final mapTheme = context.muscleTheme;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        _LegendItem(
          color: mapTheme.setNone,
          label: '0 sets',
          textColor: colors.textSecondary,
        ),
        _LegendItem(
          color: mapTheme.setLow,
          label: '1–2 sets',
          textColor: colors.textSecondary,
        ),
        _LegendItem(
          color: mapTheme.setHigh,
          label: '3+ sets',
          textColor: colors.textSecondary,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.textColor,
  });

  final Color color;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: textColor)),
      ],
    );
  }
}

/// Small offline target-muscle illustration, drawn from the same anatomical artwork.
class BodyThumbnail extends StatelessWidget {
  const BodyThumbnail({required this.muscle, required this.gender, super.key});
  final MuscleId? muscle;
  final String gender;
  @override
  Widget build(BuildContext context) {
    final front = !{MuscleId.back, MuscleId.glutes, MuscleId.hamstrings,
      MuscleId.triceps, MuscleId.calves}.contains(muscle);
    final view = BodyGeometryCache.resolve(gender, front: front);
    final palette = context.muscleTheme;
    return Center(child: AspectRatio(aspectRatio: view.viewBox.width / view.viewBox.height,
      child: CustomPaint(painter: _BodyViewPainter(view: view, mapTheme: palette,
        colorForMuscle: (id) => id == muscle ? palette.musclePrimary : palette.muscleIdle,
        selectedMuscle: null))));
  }
}
