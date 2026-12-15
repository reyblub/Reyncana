/// Environment filter choices from PRD §5.1.
enum ExerciseEnvironment {
  all('all', 'All'),
  bodyweight('none', 'Body Weight'),
  home('home', 'Home'),
  gym('gym', 'Gym');

  const ExerciseEnvironment(this.id, this.label);
  final String id;
  final String label;
}

/// Equipment IDs matching the initial Reyncana catalog in PRD §5.1.
enum EquipmentType {
  none('none', 'Body Weight'),
  dumbbell('dumbbell', 'Dumbbell'),
  resistanceBand('resistance_band', 'Resistance band'),
  cable('cable', 'Cable'),
  machine('machine', 'Machine'),
  barbell('barbell', 'Barbell');

  const EquipmentType(this.id, this.label);
  final String id;
  final String label;

  static String labelFor(String id) {
    for (final item in values) {
      if (item.id == id) return item.label;
    }
    return id;
  }
}
