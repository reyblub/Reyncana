// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/muscle_ids.dart';
import '../training/weight.dart';
import '../../data/static/exercises.dart';
import '../shell/app_header.dart';
import '../today/today_page.dart' show MetricTile;
import '../training/common.dart';
import '../widgets/segmented_pill.dart';
import 'body_map.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});
  @override
  State<ProgressPage> createState() => _ProgressState();
}

class _ProgressState extends State<ProgressPage> {
  bool week = true;
  String anchor = Dates.todayKey();
  MuscleId? selected;
  @override
  Widget build(BuildContext c) {
    final store = Get.find<ReyncanaController>(), colors = c.appColors;
    final dt = Dates.parseDateKey(anchor),
        days = week
            ? Dates.weekDatesFor(anchor)
            : List.generate(
                Dates.daysInMonth(dt.year, dt.month),
                (i) => Dates.formatDateKey(DateTime(dt.year, dt.month, i + 1)),
              );
    void shift(int n) => setState(
      () => anchor = week
          ? Dates.shiftDays(anchor, n * 7)
          : Dates.shiftMonthRetainingDay(anchor, n),
    );
    return Obx(() {
      final items = timeline(store),
          active = items.where((i) => i.active).toList();
      final sessions = store.workouts
          .where((w) => days.contains(dateKey(w.date)))
          .toList();
      final period = active.where((i) => days.contains(i.date)).toList(),
          sets = sessions.fold<int>(0, (n, w) => n + w.doneSets);
      final minutes = period.fold<int>(
        0,
        (n, i) =>
            n +
            switch (i.value) {
              WorkoutSession w => w.durationMin ?? 0,
              ExtraRecord e => e.minutes ?? 0,
              _ => 0,
            },
      );
      final measurements = store.weights.where((e) => e.date.compareTo(days.last) <= 0);
      final counts = <MuscleId, int>{};
      for (final w in sessions) {
        for (final s in w.sets.where((s) => s.done)) {
          final m = (exercisesById[s.exerciseId]?.muscle ?? exerciseMuscle(s.exercise));
          if (m != null) {
            counts[m] = (counts[m] ?? 0) + 1;
          }
        }
      }
      final bars = [
            for (final d in days) active.where((i) => i.date == d).length,
          ],
          max = bars.fold<int>(1, (a, b) => a > b ? a : b);
      final tapped = selected,
          matches = items
              .where(
                (i) =>
                    i.value is WorkoutSession &&
                    days.contains(i.date) &&
                    (i.value as WorkoutSession).sets.any(
                      (s) =>
                          s.done && (exercisesById[s.exerciseId]?.muscle ?? exerciseMuscle(s.exercise)) == tapped,
                    ),
              )
              .toList();
      return PageViewport(
        children: [
          const Heading(
            'Progress', 'Activity summary & muscle volume', trailing: SyncStatus(),
          ),
          SegmentedPill<bool>(
            value: week,
            options: const [
              SegmentedOption(value: true, label: 'Week'),
              SegmentedOption(value: false, label: 'Month'),
            ],
            onChanged: (v) => setState(() => week = v),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous period',
                onPressed: () => shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  week
                      ? '${Dates.dayLabel(days.first, shortMonth: true)} – ${Dates.dayLabel(days.last, shortMonth: true, includeYear: true)}'
                      : Dates.monthYearLabel(anchor.substring(0, 7)),
                  textAlign: TextAlign.center,
                  style: Theme.of(c).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Next period',
                onPressed: days.last.compareTo(Dates.todayKey()) >= 0
                    ? null
                    : () => shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  'Workouts',
                  '${period.length}',
                  Icons.bolt_outlined,
                  colors.action,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricTile(
                  'Active Min',
                  '$minutes',
                  Icons.timer_outlined,
                  colors.chartBlue,
                ),
              ),
            ],
          ),
          small,
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  'Sets Done',
                  '$sets',
                  Icons.fitness_center,
                  colors.purple,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricTile(
                  'Body Weight', measurements.lastOrNull?.summary ?? '—',
                  Icons.monitor_weight_outlined,
                  colors.teal,
                ),
              ),
            ],
          ),
          space,
          const Section('Activity — Last 12 Months'),
          small,
          _YearGrid(
            active: active,
            onTap: (d) => store.showLog(day: d),
          ),
          space,
          const Section('Daily Activity'),
          small,
          ReyncanaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 82,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, d) in days.indexed)
                        Expanded(
                          child: Semantics(
                            button: true,
                            label:
                                '${Dates.dayLabel(d)} · ${bars[i]} activities',
                            child: InkWell(
                              onTap: () => store.showLog(day: d),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (week && bars[i] > 0)
                                    Text(
                                      '${bars[i]}',
                                      style: Theme.of(c).textTheme.labelSmall,
                                    ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: week ? 4 : 1,
                                    ),
                                    child: Container(
                                      height: bars[i] == 0
                                          ? 3
                                          : 8 + 44 * bars[i] / max,
                                      decoration: BoxDecoration(
                                        color: bars[i] == 0
                                            ? colors.surfaceControl
                                            : colors.action,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                  if (week) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      Dates.shortWeekdays[i],
                                      style: Theme.of(c).textTheme.labelSmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!week)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('1'), Text('${days.length}')],
                  ),
                if (period.isEmpty) ...[
                  small,
                  Text(
                    'No workouts in this period.',
                    style: Theme.of(c).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          space,
          const Section('Muscle Volume'),
          small,
          ReyncanaCard(
            child: Column(
              children: [
                BodyMap(
                  mode: BodyMapMode.progress,
                  gender: store.theme.bodyDiagram.value,
                  setCounts: counts,
                  selectedMuscle: selected,
                  onMuscleTap: (m) =>
                      setState(() => selected = selected == m ? null : m),
                  maxFigureHeight: 175,
                ),
                small,
                const BodyMapSetLegend(),
                if (tapped != null) ...[
                  space,
                  Text(
                    '${tapped.label} · ${counts[tapped] ?? 0} sets completed',
                    style: Theme.of(c).textTheme.titleSmall,
                  ),
                ],
              ],
            ),
          ),
          if (tapped != null && matches.isNotEmpty) ...[small, Items(matches)],
          space,
          WeightCard(store, Dates.todayKey()),
        ],
      );
    });
  }
}

class _YearGrid extends StatelessWidget {
  const _YearGrid({required this.active, required this.onTap});
  final List<DayItem> active;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext c) {
    final today = Dates.todayKey();
    final end = Dates.parseDateKey(today);
    final first = Dates.formatDateKey(DateTime(end.year, end.month - 11, 1));
    final monday = Dates.weekDatesFor(first).first;
    final weeks = (DateTime.parse(today + 'T12:00:00Z')
        .difference(DateTime.parse(monday + 'T12:00:00Z')).inDays ~/ 7) + 1;
    final minutes = <String, int>{};
    for (final item in active) {
      final duration = switch (item.value) {
        WorkoutSession session => session.durationMin ?? 0,
        ExtraRecord activity => activity.minutes ?? 0,
        _ => 0,
      };
      minutes.update(item.date, (v) => v + duration, ifAbsent: () => duration);
    }
    return ReyncanaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Time trained', style: Theme.of(c).textTheme.titleSmall),
      small,
      SingleChildScrollView(reverse: true, scrollDirection: Axis.horizontal, child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (var w = 0; w < weeks; w++)
          Column(children: [
            for (var d = 0; d < 7; d++)
              Builder(builder: (ctx) {
                final date = Dates.shiftDays(monday, w * 7 + d);
                final valid = date.compareTo(first) >= 0 && date.compareTo(today) <= 0;
                final duration = minutes[date];
                final color = !valid ? Colors.transparent : duration == null
                    ? c.appColors.surfaceControl : c.appColors.action.withValues(
                        alpha: duration >= 60 ? 1 : duration >= 30 ? .76 : .47);
                return Semantics(button: valid,
                  label: '${Dates.dayLabel(date)} · ${duration ?? 0} minutes',
                  child: InkWell(onTap: valid ? () => onTap(date) : null,
                    child: Container(width: 11, height: 11, margin: const EdgeInsets.all(1.3),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2.6)))));
              }),
          ]),
        ],
      )),
      small,
      Text('${Dates.dayLabel(first, shortMonth: true, includeYear: true)} – ${Dates.dayLabel(today, shortMonth: true, includeYear: true)}',
        style: Theme.of(c).textTheme.bodySmall),
    ]));
  }
}
