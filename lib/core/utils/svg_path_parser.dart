import 'dart:ui';

import 'package:path_drawing/path_drawing.dart';

import '../../data/static/body_paths.dart';
import '../constants/muscle_ids.dart';

/// Parsed and cached anatomical path entry ready for rendering & hit-testing.
class ParsedBodyRegion {
  const ParsedBodyRegion({
    required this.slug,
    required this.muscleId,
    required this.paths,
  });

  final String slug;
  final MuscleId? muscleId;
  final List<Path> paths;
}

class ParsedBodyView {
  const ParsedBodyView({required this.viewBox, required this.regions});
  final Rect viewBox;
  final List<ParsedBodyRegion> regions;
}

/// Parses and memoizes SVG path geometry from [bodyDiagrams].
abstract final class BodyGeometryCache {
  static final Map<String, ParsedBodyView> _cache = {};

  static ParsedBodyView resolve(String gender, {required bool front}) {
    final safeGender = gender == 'female' ? 'female' : 'male';
    final sideKey = front ? 'front' : 'back';
    final cacheKey = '${safeGender}_$sideKey';
    return _cache.putIfAbsent(cacheKey, () {
      final diagram = bodyDiagrams[safeGender]!;
      final rawView = front ? diagram.front : diagram.back;
      final vb = _parseViewBox(rawView.viewBox);
      final regions = <ParsedBodyRegion>[
        for (final entry in rawView.regions.entries)
          ParsedBodyRegion(
            slug: entry.key,
            muscleId: svgSlugToMuscleId[entry.key],
            paths: [for (final d in entry.value) parseSvgPathData(d)],
          ),
      ];
      return ParsedBodyView(viewBox: vb, regions: regions);
    });
  }

  static Rect _parseViewBox(String raw) {
    final parts = raw
        .trim()
        .split(RegExp(r'\s+'))
        .map(double.parse)
        .toList(growable: false);
    return Rect.fromLTWH(parts[0], parts[1], parts[2], parts[3]);
  }
}
