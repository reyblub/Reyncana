String dateKey(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

const shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String dayLabel(DateTime date, {bool weekday = false}) {
  final prefix = weekday ? '${weekdays[date.weekday - 1]}, ' : '';
  return '$prefix${months[date.month - 1]} ${date.day}';
}

String formatWeight(double weight) {
  final value = weight == weight.truncateToDouble()
      ? weight.toInt().toString()
      : weight.toString();
  return value;
}

enum JournalMood {
  calm('Tenang', 'Calm'),
  focused('Fokus', 'Focused'),
  relieved('Lega', 'Relieved'),
  tired('Lelah', 'Tired');

  const JournalMood(this.wire, this.label);
  final String wire, label;

  static JournalMood fromLabel(String label) =>
      values.firstWhere((mood) => mood.wire == label || mood.label == label);
}

class WorkoutSet {
  const WorkoutSet({
    required this.exercise,
    this.exerciseId,
    required this.weightKg,
    required this.repetitions,
    this.done = true,
  });

  final String exercise;
  final String? exerciseId;
  final double weightKg;
  final int repetitions;
  final bool done;

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
    exercise: json['exercise'] as String,
    exerciseId: json['exerciseId'] as String?,
    weightKg: (json['weightKg'] as num).toDouble(),
    repetitions: json['repetitions'] as int,
    done: json['done'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'exercise': exercise,
    if (exerciseId != null) 'exerciseId': exerciseId,
    'weightKg': weightKg,
    'repetitions': repetitions,
    'done': done,
  };
}

class WorkoutSession {
  const WorkoutSession({
    this.id,
    required this.title,
    required this.date,
    required this.sets,
    this.durationMin,
  });

  final String? id;
  final String title;
  final DateTime date;
  final List<WorkoutSet> sets;
  final int? durationMin;
  int get doneSets => sets.where((s) => s.done).length;

  int get exerciseCount => sets.map((set) => set.exercise).toSet().length;

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    durationMin: json['durationMin'] as int?,
    sets: (json['sets'] as List)
        .map((set) => WorkoutSet.fromJson(set as Map<String, dynamic>))
        .toList(growable: false),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'date': dateKey(date),
    'durationMin': durationMin,
    'sets': sets.map((set) => set.toJson()).toList(growable: false),
  };
}

class JournalEntry {
  const JournalEntry({
    this.id,
    this.workoutSessionId,
    required this.title,
    required this.body,
    required this.mood,
    required this.date,
  });

  final String? id;
  final String? workoutSessionId;
  final String title;
  final String body;
  final JournalMood mood;
  final DateTime date;

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    workoutSessionId: json['workoutSessionId'] as String?,
    title: json['title'] as String,
    body: json['body'] as String,
    mood: JournalMood.fromLabel(json['mood'] as String),
    date: DateTime.parse(json['date'] as String),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'mood': mood.wire,
    'date': dateKey(date),
    'workoutSessionId': workoutSessionId,
  };

  JournalEntry withoutWorkout() =>
      JournalEntry(id: id, title: title, body: body, mood: mood, date: date);
}

class ActivityDay {
  const ActivityDay({
    required this.date,
    required this.workouts,
    required this.journals,
  });

  final DateTime date;
  final List<WorkoutSession> workouts;
  final List<JournalEntry> journals;

  bool get hasActivity => workouts.isNotEmpty || journals.isNotEmpty;
  WorkoutSession? get latestWorkout => workouts.isEmpty ? null : workouts.first;
  JournalEntry? get latestJournal => journals.isEmpty ? null : journals.first;
  int get setCount =>
      workouts.fold(0, (total, session) => total + session.sets.length);
}
