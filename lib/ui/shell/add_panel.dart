import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes.dart';
import '../../core/utils/number_format.dart';
import '../../data/static/exercises.dart';
import '../training/common.dart';
import '../training/weight.dart';
import '../widgets/training_sheet.dart';

Future<void> showAddPanel(BuildContext context, {required String initialDateKey}) async {
  var date = initialDateKey;
  final action = await trainingSheet<String>(context, title: 'Quick Actions',
    subtitle: 'Choose an action to begin', builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) {
        final future = Dates.isFutureDateKey(date);
        Widget row(String title, String detail, IconData icon, String target, {bool allowed = true}) =>
          Padding(padding: const EdgeInsets.only(bottom: 8), child: ReyncanaCard(padding: EdgeInsets.zero,
            child: ListTile(leading: Icon(icon, color: ctx.appColors.action), title: Text(title),
              subtitle: Text(detail), enabled: allowed, trailing: const Icon(Icons.chevron_right),
              onTap: allowed ? () => Navigator.pop(ctx, target) : null)));
        return ListView(padding: const EdgeInsets.all(16), children: [
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(Dates.dayLabel(date, weekday: true)), onPressed: () async {
              final next = await pickDay(ctx, date);
              if (next != null && ctx.mounted) update(() => date = next);
            })),
          FilledButton.icon(onPressed: future ? null : () => Navigator.pop(ctx, Routes.workoutEditor),
            icon: const Icon(Icons.fitness_center), label: const Text('Start Empty Workout')),
          small,
          row('Log Body Weight', 'Update your weight trend', Icons.monitor_weight_outlined, 'weight', allowed: !future),
          row('Add Journal Entry', 'Write a daily reflection', Icons.edit_note, Routes.journalEditor, allowed: !future),
          row('Browse ${AppNumberFormat.formatInt(exercises.length)} Exercises', 'Filter by muscle or equipment',
            Icons.accessibility_new, Routes.catalog),
          row('Schedule a Workout', 'Add a plan to the calendar', Icons.event_outlined, Routes.planEditor),
          row('Log a Run', 'Record distance and duration', Icons.directions_run, Routes.runEditor, allowed: !future),
          row('Log a Walk', 'Record steps and distance', Icons.directions_walk, Routes.walkEditor, allowed: !future),
          row('Daily Steps', 'Set the total for this day', Icons.directions_walk_outlined, Routes.stepsEditor, allowed: !future),
        ]);
      }));
  if (action == null || !context.mounted) return;
  if (action == 'weight') {
    await showWeightSheet(context, date);
  } else if (action == Routes.catalog) {
    await Get.toNamed<void>(Routes.catalog, arguments: {'date': date});
  } else {
    await editAt(action, date, record: action == Routes.stepsEditor ? Get.find<ReyncanaController>().manual(date) : null);
  }
}
