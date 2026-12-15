import '../core/utils/number_format.dart';

enum ExtraKind {
  run('Running', 'activities'),
  walk('Walking', 'activities'),
  plan('Plan', 'calendar-plans'),
  steps('Daily Steps', 'daily-step-totals'),
  weight('Body Weight', 'body-weights');

  const ExtraKind(this.label, this.path);
  final String label, path;
  bool get activity => this == run || this == walk;
}

class ExtraRecord {
  const ExtraRecord(
    this.kind,
    this.date, {
    this.id,
    this.title = '',
    this.note = '',
    this.steps,
    this.meters,
    this.minutes,
    this.start,
    this.end,
    this.guide,
    this.created = '',
    this.exerciseIds = const [],
    this.weightKg,
  });
  final ExtraKind kind;
  final String date, title, note, created;
  final String? id, start, end, guide;
  final int? steps, meters, minutes;
  final double? weightKg;
  final List<String> exerciseIds;
  factory ExtraRecord.fromJson(Map<String, dynamic> j) => ExtraRecord(
    ExtraKind.values.byName(j['kind']),
    j['date'],
    id: j['id'],
    title: j['kind'] == 'plan' ? j['title'] ?? '' : ExtraKind.values.byName(j['kind']).label,
    note: j['note'] ?? '',
    steps: j['steps'],
    meters: j['distanceM'],
    minutes: j['durationMin'],
    start: j['startTime'],
    end: j['endTime'],
    guide: j['guide'],
    created: j['createdAt'] ?? '',
    exerciseIds: List<String>.from(j['exerciseIds'] ?? const []),
    weightKg: (j['weightKg'] as num?)?.toDouble(),
  );
  Map<String, dynamic> toJson() => {
    'date': date,
    'kind': kind.name,
    'title': title,
    'note': note,
    'steps': steps,
    'distanceM': meters,
    'durationMin': minutes,
    'startTime': start,
    'endTime': end,
    'guide': guide,
    if (kind == ExtraKind.plan) 'exerciseIds': exerciseIds,
    if (weightKg != null) 'weightKg': weightKg,
  };
  String get summary => kind == ExtraKind.weight
      ? '${AppNumberFormat.formatDecimal(weightKg!)} kg'
      : kind == ExtraKind.plan
      ? [start ?? 'Any time', ?end].join('–')
      : [
          if (meters != null) AppNumberFormat.formatKmFromMeters(meters!),
          if (minutes != null) '$minutes min',
          if (steps != null) AppNumberFormat.formatSteps(steps!),
        ].join(' · ');
}
