import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes.dart';
import '../../data/static/exercises.dart';
import '../shell/app_header.dart';
import '../shell/add_panel.dart';
import '../training/common.dart';
import '../training/weight.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext c) {
    final store = Get.find<ReyncanaController>();
    return Obx(() {
      final date = store.chosen.value, today = Dates.todayKey();
      final days = Dates.weekDatesFor(date);
      final currentWeek = Dates.weekDatesFor(today).first == days.first;
      final future = Dates.isFutureDateKey(date);
      final plan = store.planOn(date);
      final items = timeline(store);
      final logged = items.where((i) => i.active).toList();
      final thisWeek = Dates.weekDatesFor(today);
      final weekly = logged.where((i) => thisWeek.contains(i.date)).length;
      final activeWeeks = logged.map((i) => Dates.weekDatesFor(i.date).first).toSet();
      var monday = thisWeek.first, streak = 0;
      if (!activeWeeks.contains(monday)) monday = Dates.shiftDays(monday, -7);
      while (activeWeeks.contains(monday)) { streak++; monday = Dates.shiftDays(monday, -7); }
      final colors = c.appColors;
      return PageViewport(children: [
        Heading('Today', Dates.dayLabel(date, weekday: true, shortMonth: true), trailing:
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            const SyncStatus(),
            IconButton(tooltip: 'Appearance', onPressed: () => showAppearanceSheet(c),
              icon: const Icon(Icons.tune_rounded, size: 20)),
          ])),
        ReyncanaCard(padding: const EdgeInsets.all(12), child: Column(children: [
          Row(children: [
            IconButton(tooltip: 'Previous week', icon: const Icon(Icons.chevron_left),
              onPressed: () => store.chosen.value = Dates.shiftDays(date, -7)),
            Expanded(child: TextButton(onPressed: () async {
              final next = await pickDay(c, date); if (next != null) store.chosen.value = next;
            }, child: Text(currentWeek ? 'This Week' : Dates.dayLabel(days.first, shortMonth: true)))),
            IconButton(tooltip: 'Next week', icon: const Icon(Icons.chevron_right),
              onPressed: () => store.chosen.value = Dates.shiftDays(date, 7)),
          ]),
          Row(children: [for (final (i, d) in days.indexed)
            Expanded(child: Semantics(button: true, selected: d == date, label: Dates.dayLabel(d, weekday: true),
              child: InkWell(onTap: () => store.chosen.value = d,
                borderRadius: BorderRadius.circular(14), child: Padding(padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(children: [
                    Text(Dates.shortWeekdays[i].substring(0,2).toUpperCase(),
                      style: TextStyle(fontSize: 10, color: d == date ? colors.action : colors.textSecondary)),
                    const SizedBox(height: 4),
                    Container(constraints: const BoxConstraints(minWidth: 27, minHeight: 27),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: d == date ? colors.action : null),
                      child: Text('${Dates.parseDateKey(d).day}', style: TextStyle(fontSize: 14,
                        fontWeight: FontWeight.w600, color: d == date ? colors.onAction : colors.textPrimary))),
                    const SizedBox(height: 3), Icon(Icons.circle, size: 4,
                      color: items.any((i) => i.date == d) ? colors.action : Colors.transparent),
                  ]))))),
          ]),
          small,
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: colors.surfaceRaised, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(date == today ? 'TODAY' : Dates.dayLabel(date, shortMonth: true).toUpperCase(),
                  style: Theme.of(c).textTheme.labelSmall),
                Text(plan?.title ?? 'Open Workout', style: Theme.of(c).textTheme.titleMedium),
              ])), const SizedBox(width: 8),
              FilledButton(onPressed: () {
                if (future && plan != null) { openDetail(plan); return; }
                editAt(future ? Routes.planEditor : Routes.workoutEditor, date, guide: plan?.guide,
                  plannedIds: plan?.exerciseIds, planTitle: plan?.title);
              }, child: Text(future ? (plan == null ? 'Plan' : 'View') : 'Start')),
            ])),
        ])),
        small, WeightCard(store, date), small,
        ReyncanaCard(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$streak Week Streak', style: Theme.of(c).textTheme.titleMedium),
            Text('$weekly this week · ${logged.length} workouts total', style: Theme.of(c).textTheme.bodySmall),
          ])),
          TextButton(onPressed: () => store.showLog(), child: const Text('History')),
        ])),
        space,
        Section('Training', action: 'Quick Actions', onTap: () => showAddPanel(c, initialDateKey: date)),
        small,
        ReyncanaCard(padding: EdgeInsets.zero, child: Column(children: [
          ListTile(leading: Icon(Icons.fitness_center, color: colors.action), title: const Text('Exercises'),
            subtitle: const Text('Find a movement for your plan'), trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.toNamed<void>(Routes.catalog, arguments: {'date': date})),
          const Divider(indent: 54),
          ExpansionTile(leading: Icon(Icons.layers_outlined, color: colors.action), title: const Text('Workout Guides'),
            children: [for (final g in guides.keys) ListTile(title: Text(g), subtitle: Text(focusLabels[g]!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed<void>('/guide/$g', arguments: {'date': date}))]),
        ])),
        if (date != today) TextButton(onPressed: () => store.chosen.value = today, child: const Text('Back to Today')),
      ]);
    });
  }
}

// Positional tap action keeps the four dashboard cells consistent.
class MetricTile extends StatelessWidget {
  // ignore: use_key_in_widget_constructors
  const MetricTile(this.label, this.value, this.icon, this.tint, [this.onTap]);
  final String label, value;
  final IconData icon;
  final Color tint;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext c) => ReyncanaCard(
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: tint, size: 17),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: c.appColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, color: c.appColors.textMuted, size: 16),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: Theme.of(c).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.8),
        ),
      ],
    ),
  );
}
