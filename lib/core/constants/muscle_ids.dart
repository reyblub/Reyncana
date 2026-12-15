/// Muscle groups selectable on the anatomical diagram.
enum MuscleId {
  chest('chest', 'Chest'),
  shoulders('shoulders', 'Shoulders'),
  back('back', 'Back'),
  biceps('biceps', 'Biceps'),
  triceps('triceps', 'Triceps'),
  abs('abs', 'Abs'),
  quads('quads', 'Quads'),
  hamstrings('hamstrings', 'Hamstrings'),
  glutes('glutes', 'Glutes'),
  calves('calves', 'Calves'),
  forearms('forearms', 'Forearms');

  const MuscleId(this.id, this.label);
  final String id;
  final String label;

  static MuscleId? fromId(String? value) {
    for (final item in values) {
      if (item.id == value) return item;
    }
    return null;
  }
}

/// Maps MuscleMap SVG path slugs (18 anatomical regions + inert silhouette)
/// onto Reyncana's canonical [MuscleId] values.
const Map<String, MuscleId?> svgSlugToMuscleId = {
  // Chest
  'chest': MuscleId.chest,
  // Shoulders
  'deltoids': MuscleId.shoulders,
  // Back
  'upper-back': MuscleId.back,
  'lower-back': MuscleId.back,
  'trapezius': MuscleId.back,
  // Arms
  'biceps': MuscleId.biceps,
  'triceps': MuscleId.triceps,
  'forearm': MuscleId.forearms,
  // Core / Abs
  'abs': MuscleId.abs,
  'obliques': MuscleId.abs,
  'serratus': MuscleId.abs,
  // Quads
  'quadriceps': MuscleId.quads,
  'adductors': MuscleId.quads,
  'hip-flexors': MuscleId.quads,
  // Hamstrings & Glutes
  'hamstring': MuscleId.hamstrings,
  'gluteal': MuscleId.glutes,
  // Calves
  'calves': MuscleId.calves,
  'tibialis': MuscleId.calves,
  // Inert silhouette
  'head': null,
  'hair': null,
  'neck': null,
  'hands': null,
  'feet': null,
  'knees': null,
  'ankles': null,
};
