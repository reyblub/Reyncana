// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../shell/app_header.dart';
import '../shell/add_panel.dart';
import '../../data/static/exercises.dart';
import '../../core/utils/number_format.dart';
import '../training/common.dart';

class LogPage extends StatefulWidget {
  const LogPage({super.key});
  @override
  State<LogPage> createState() => _LogState();
}

class _LogState extends State<LogPage> {
  final query = TextEditingController();
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final store = Get.find<ReyncanaController>();
    return Obx(() {
      final type = store.logType.value,
          date = store.logDate.value,
          q = query.text.trim().toLowerCase(),
          groups = <String, List<DayItem>>{};
      for (final i in timeline(store)) {
        final more = switch (i.value) {
          WorkoutSession w => w.sets.map((s) => s.exercise).join(' '),
          JournalEntry j => j.body,
          ExtraRecord e => e.note,
          _ => '',
        };
        if ((type == 'All' || i.type == type) &&
            (date == null || i.date == date) &&
            '${i.title} ${i.detail} $more'.toLowerCase().contains(q)) {
          (groups[i.date] ??= []).add(i);
        }
      }
      return PageViewport(
        children: [
          Heading('Log', 'Workout history & session notes', trailing: TextButton(
            onPressed: () => showAddPanel(c, initialDateKey: date ?? Dates.todayKey()), child: const Text('+ Log'))),
          TextField(
            controller: query,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search sessions, exercises or notes',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () => setState(query.clear),
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          small,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final t in [
                  'All',
                  'Strength',
                  'Running',
                  'Walking',
                  'Journal',
                  'Plan',
                  'Daily Steps',
                  'Body Weight',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(t),
                      selected: t == type,
                      onSelected: (_) => store.logType.value = t,
                    ),
                  ),
              ],
            ),
          ),
          small,
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text(
                      date == null ? 'All dates' : Dates.dayLabel(date),
                    ),
                    avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                    onPressed: () async {
                      final d = await pickDay(c, date ?? Dates.todayKey());
                      if (d != null) store.logDate.value = d;
                    },
                    onDeleted: date == null
                        ? null
                        : () => store.logDate.value = null,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Exercises',
                onPressed: () => Get.toNamed<void>(Routes.catalog),
                icon: const Icon(Icons.fitness_center),
              ),
            ],
          ),
          if (groups.isEmpty && !store.loading.value) ...[
            space,
            Empty(
              q.isNotEmpty || type != 'All' || date != null
                  ? 'No matching entries. Try another filter.'
                  : 'Your log is empty. Tap + Log to record an activity.',
            ),
          ],
          for (final entry in groups.entries) ...[
            space,
            Section(
              Dates.dayLabel(entry.key, weekday: true, includeYear: true),
            ),
            small,
            for (final it in entry.value) ...[
              if (it.value case final WorkoutSession w)
                ReyncanaCard(onTap: () => openDetail(w), child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(w.title, style: Theme.of(c).textTheme.titleMedium),
                    Text([
                      if (w.durationMin != null) '${w.durationMin} min',
                      '${w.doneSets} sets',
                      '${AppNumberFormat.formatDecimal(w.sets.where((s) => s.done).fold<double>(0, (n, s) => n + s.weightKg * s.repetitions))} kg volume',
                    ].join(' · '), style: Theme.of(c).textTheme.bodySmall),
                    small,
                    Wrap(spacing: 5, runSpacing: 5, children: [
                      for (final name in w.sets.map((s) => displayExerciseName(s.exercise)).toSet())
                        DecoratedBox(decoration: BoxDecoration(color: c.appColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(12)), child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          child: Text(name, style: Theme.of(c).textTheme.labelSmall))),
                    ]),
                ]))
              else Items([it]),
              small,
            ],
          ],
        ],
      );
    });
  }
}
