// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import 'weight.dart';
import '../../core/utils/date_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../data/records.dart';
import '../../data/extra_record.dart';
import '../../reyncana_controller.dart';
import '../widgets/inset_section.dart';
export '../../core/theme/app_colors.dart';
export '../../data/records.dart'
    show WorkoutSession, JournalEntry, WorkoutSet, dateKey;
export '../../data/extra_record.dart';
export '../../reyncana_controller.dart';
export '../widgets/inset_section.dart';

typedef Dates = AppDateUtils;
const space = SizedBox(height: 16), small = SizedBox(height: 8);

class Heading extends StatelessWidget {
  const Heading(this.title, this.sub, {this.trailing, super.key});
  final Widget? trailing;
  final String title, sub;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LayoutBuilder(builder: (ctx, size) {
        final titleWidget = Text(title, style: Theme.of(c).textTheme.displaySmall);
        if (trailing == null) return titleWidget;
        if (size.maxWidth < 305 || MediaQuery.textScalerOf(ctx).scale(1) > 1.45) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleWidget, trailing!]);
        }
        return Row(children: [Expanded(child: titleWidget), trailing!]);
      }),
      const SizedBox(height: 4),
      Text(
        sub,
        style: TextStyle(color: c.appColors.textSecondary, fontSize: 14),
      ),
      space,
    ],
  );
}

class Section extends StatelessWidget {
  const Section(this.title, {this.action, this.onTap, super.key});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext c) => Row(
    children: [
      Expanded(child: Text(title, style: Theme.of(c).textTheme.titleMedium)),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class Glyph extends StatelessWidget {
  const Glyph(this.icon, this.tint, {super.key});
  final IconData icon;
  final Color tint;
  @override
  Widget build(BuildContext c) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: tint.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(
      icon,
      color: Theme.of(c).brightness == Brightness.light
          ? Color.alphaBlend(Colors.black26, tint)
          : tint,
      size: 20,
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext c) => ReyncanaCard(
    child: Row(
      children: [
        Icon(Icons.inbox_outlined, color: c.appColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ],
    ),
  );
}

class SyncStatus extends StatelessWidget {
  const SyncStatus({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<ReyncanaController>();
    return Obx(() {
      final queued = c.queued.value, message = c.failure.value, loading = c.loading.value;
      final label = c.rejected.value ? 'Review sync' : message != null
          ? (queued > 0 ? '$queued pending' : 'Offline') : queued > 0 ? '$queued pending'
          : loading ? 'Syncing' : 'Offline Ready';
      return TextButton(
        style: TextButton.styleFrom(foregroundColor: context.appColors.textSecondary,
          textStyle: const TextStyle(fontSize: 12)),
        onPressed: () => showDialog<void>(context: context, builder: (ctx) => Obx(() {
          final issue = c.rejected.value;
          return AlertDialog(title: const Text('Sync status'),
            content: Text(c.failure.value ?? (c.queued.value > 0
              ? 'Changes are saved on this device and waiting to upload.'
              : 'Records are saved on this device and synced with the REST API.')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
              if (issue) TextButton(onPressed: c.loading.value ? null : () async {
                if (await confirm(ctx, 'Discard rejected change?',
                    'The last server version of this entry will be restored. Other entries stay on this device.', 'Discard')) {
                  await c.discardRejectedChange();
                }
              }, child: const Text('Discard rejected change')),
              TextButton(onPressed: c.loading.value ? null : c.refreshRecords, child: const Text('Sync now')),
            ]);
        })),
        child: Text(label),
      );
    });
  }
}

class DayItem {
  const DayItem(this.value, this.date, this.type, this.title, this.detail);
  final Object value;
  final String date, type, title, detail;
  bool get active =>
      value is WorkoutSession ||
      value is ExtraRecord && (value as ExtraRecord).kind.activity;
}

List<DayItem> timeline(ReyncanaController c) {
  final list = [
    for (final w in c.workouts)
      DayItem(
        w,
        dateKey(w.date),
        'Strength',
        w.title,
        '${w.doneSets}/${w.sets.length} sets completed${w.durationMin == null ? "" : " · ${w.durationMin} min"}',
      ),
    for (final j in c.journals)
      DayItem(
        j,
        dateKey(j.date),
        'Journal',
        j.title.isEmpty ? j.body.split('\n').first : j.title,
        j.mood.label,
      ),
    for (final e in c.extras)
      DayItem(e, e.date, e.kind.label, e.title, e.summary),
  ];
  list.sort((a, b) => b.date.compareTo(a.date));
  return list;
}

void openDetail(Object record) => Get.toNamed<void>(
  Routes.detail,
  arguments: record,
  preventDuplicates: false,
);
Future<void> editAt(
  String route,
  String date, {
  String? guide,
  String? exercise,
  Object? record,
  List<String>? plannedIds,
  String? planTitle,
}) async {
  if (route == Routes.workoutEditor && record == null) {
    final context = Get.context;
    if (context != null && await showWeightSheet(context, date, beforeWorkout: true) != true) return;
  }
  final result = await Get.toNamed<Object?>(
    route,
    arguments: {
      'date': date,
      'guide': guide,
      'exercise': exercise,
      'record': record,
      'plannedIds': plannedIds,
      'planTitle': planTitle,
    },
  );
  if (record == null && result != null) openDetail(result);
}

IconData typeIcon(String type) => switch (type) {
  'Strength' => Icons.fitness_center_rounded,
  'Journal' => Icons.edit_note_rounded,
  'Running' => Icons.directions_run,
  'Plan' => Icons.event_outlined,
  'Body Weight' => Icons.monitor_weight_outlined,
  _ => Icons.directions_walk,
};
Color typeColor(AppColors c, String type) => switch (type) {
  'Strength' => c.action,
  'Journal' => c.purple,
  'Running' => c.chartBlue,
  'Plan' => c.warning,
  'Body Weight' => c.chartBlue,
  _ => c.teal,
};

class Items extends StatelessWidget {
  const Items(this.rows, {super.key});
  final List<DayItem> rows;
  @override
  Widget build(BuildContext c) => ReyncanaCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const Divider(indent: 64),
          ListTile(
            leading: Glyph(typeIcon(r.type), typeColor(c.appColors, r.type)),
            title: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(r.detail),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openDetail(r.value),
          ),
        ],
      ],
    ),
  );
}

class FormBody extends StatelessWidget {
  const FormBody(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext c) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    ),
  );
}

Future<String?> pickDay(
  BuildContext c,
  String day, {
  bool future = true,
}) async {
  final d = Dates.parseDateKey(day), now = DateTime.now();
  final r = await showDatePicker(
    context: c,
    initialDate: d,
    firstDate: DateTime(d.year < 2000 ? d.year : 2000),
    lastDate: future
        ? DateTime(d.year > now.year + 20 ? d.year : now.year + 20, 12, 31)
        : DateTime(now.year, now.month, now.day),
  );
  return r == null ? null : Dates.formatDateKey(r);
}

Future<bool> confirm(
  BuildContext c,
  String title,
  String message,
  String action,
) async =>
    await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
