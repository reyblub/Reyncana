// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/validators.dart';
import '../../data/reyncana_api.dart';
import '../../data/static/exercises.dart';
import 'weight.dart';
import 'common.dart';

class ExtraEditor extends StatefulWidget {
  const ExtraEditor(
    this.kind,
    this.initialDay, {
    this.record,
    this.guide,
    super.key,
  });
  final ExtraKind kind;
  final String initialDay;
  final ExtraRecord? record;
  final String? guide;
  @override
  State<ExtraEditor> createState() => _ExtraState();
}

class _ExtraState extends State<ExtraEditor> {
  final form = GlobalKey<FormState>(),
      keyForSave = draftKey(),
      store = Get.find<ReyncanaController>();
  late String date = widget.initialDay;
  late final planned = [...?widget.record?.exerciseIds];
  late String? from = widget.record?.start, to = widget.record?.end;
  late final title = TextEditingController(
        text: widget.record?.title ?? widget.guide ?? '',
      ),
      notes = TextEditingController(text: widget.record?.note ?? ''),
      steps = TextEditingController(
        text: widget.record?.steps?.toString() ?? '',
      ),
      minutes = TextEditingController(
        text: widget.record?.minutes?.toString() ?? '',
      ),
      km = TextEditingController(
        text: widget.record?.meters == null
            ? ''
            : (widget.record!.meters! / 1000).toString(),
      );
  bool busy = false, dirty = false, leave = false;
  String? error;
  @override
  void dispose() {
    for (final c in [title, notes, steps, minutes, km]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> time(bool first) async {
    final old = (first ? from : to)?.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: old == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: int.parse(old.first), minute: int.parse(old.last)),
    );
    if (t != null && mounted) {
      setState(() {
        final v =
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
        if (first) {
          from = v;
        } else {
          to = v;
        }
        dirty = true;
      });
    }
  }

  void close([ExtraRecord? record]) {
    setState(() => leave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, record);
    });
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    final issue = AppValidators.validatePlanTimes(from, to);
    if (issue != null) {
      setState(() => error = issue);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final draft = ExtraRecord(
        widget.kind,
        date,
        id: widget.record?.id,
        title: title.text.trim(),
        note: notes.text.trim(),
        steps: int.tryParse(steps.text.trim()),
        minutes: int.tryParse(minutes.text.trim()),
        meters: km.text.trim().isEmpty
            ? null
            : AppNumberFormat.kmToMeters(
                AppNumberFormat.parseDecimalInput(km.text)!,
              ),
        exerciseIds: planned,
        start: from,
        end: to,
        guide: widget.record?.guide ?? widget.guide,
      );
      final saved = await store.saveExtra(draft, keyForSave);
      if (mounted) close(saved);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    final k = widget.kind,
        run = k == ExtraKind.run,
        plan = k == ExtraKind.plan,
        manual = k == ExtraKind.steps;
    final name = widget.record != null
        ? 'Edit ${k.label.toLowerCase()}'
        : plan
        ? 'Schedule Workout'
        : manual
        ? 'Daily Step Total'
        : 'Log ${k.label.toLowerCase()}';
    return PopScope(
      canPop: leave || (!dirty && !busy),
      onPopInvokedWithResult: (p, _) async {
        if (!p &&
            !busy &&
            await confirm(
              c,
              'Discard changes?',
              'You have unsaved changes.',
              'Discard',
            ) &&
            mounted) {
          close();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(name)),
        body: AbsorbPointer(
          absorbing: busy,
          child: Form(
            key: form,
            onChanged: () => dirty = true,
            child: FormBody([
              OutlinedButton.icon(
                onPressed: manual && widget.record != null
                    ? null
                    : () async {
                        final d = await pickDay(c, date, future: plan);
                        if (d != null && mounted) {
                          setState(() {
                            date = d;
                            dirty = true;
                          });
                        }
                      },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  Dates.dayLabel(date, weekday: true, includeYear: true),
                ),
              ),
              space,
              if (plan) ...[
                for (final id in planned)
                  ListTile(title: Text(exercisesById[id]?.name ?? id),
                    trailing: IconButton(tooltip: 'Remove exercise', icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setState(() { planned.remove(id); dirty = true; }))),

                TextFormField(
                  controller: title,
                  maxLength: 80,
                  validator: AppValidators.validatePlanTitle,
                  decoration: const InputDecoration(labelText: 'Plan name'),
                ),
                small,
                Wrap(
                  spacing: 8,
                  children: [
                    for (final first in [true, false])
                      ActionChip(
                        avatar: const Icon(Icons.schedule, size: 16),
                        label: Text(
                          (first ? from : to) ??
                              (first ? 'Start time' : 'End time'),
                        ),
                        onPressed: () => time(first),
                      ),
                    if (from != null || to != null)
                      TextButton(
                        onPressed: () => setState(() {
                          from = null;
                          to = null;
                          dirty = true;
                        }),
                        child: const Text('Any time'),
                      ),
                  ],
                ),
                space,
              ],
              if (k.activity) ...[
                TextFormField(
                  controller: km,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: run ? 'Distance' : 'Distance (optional)',
                    hintText: '2,4',
                    suffixText: 'km',
                  ),
                  validator: (v) =>
                      AppValidators.validateDistanceKm(v, required: run) ??
                      ((AppNumberFormat.parseDecimalInput(v ?? '') ?? 0) > 1000
                          ? 'Maximum distance is 1,000 km.'
                          : null),
                ),
                space,
                TextFormField(
                  controller: minutes,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: run ? 'Duration' : 'Duration (optional)',
                    suffixText: 'mnt',
                  ),
                  validator: (v) =>
                      AppValidators.validateDurationMin(v, required: run),
                ),
                space,
              ],
              if (!plan) ...[
                if (manual) ...[
                  Text(
                    'Steps from activities: ${store.extras.where((e) => e.kind.activity && e.date == date).fold<int>(0, (n, e) => n + (e.steps ?? 0))}. A manual total takes priority for this day.',
                  ),
                  space,
                ],
                TextFormField(
                  controller: steps,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: run ? 'Steps (optional)' : 'Step count',
                    hintText: '2300',
                  ),
                  validator: (v) => AppValidators.validateSteps(
                    v,
                    required: !run,
                    allowZero: manual,
                  ),
                ),
                space,
              ],
              if (!manual)
                TextFormField(
                  controller: notes,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
              if (error != null)
                Text(error!, style: TextStyle(color: c.appColors.error)),
              space,
              FilledButton.icon(
                onPressed: busy ? null : save,
                icon: const Icon(Icons.check),
                label: Text(busy ? 'Saving…' : 'Save'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class ExtraDetail extends StatefulWidget {
  const ExtraDetail(this.initial, {super.key});
  final ExtraRecord initial;
  @override
  State<ExtraDetail> createState() => _ExtraDetailState();
}

class _ExtraDetailState extends State<ExtraDetail> {
  bool busy = false;
  String? error;
  @override
  Widget build(BuildContext context) {
    final store = Get.find<ReyncanaController>();
    return Obx(() {
      final e =
          store.extras.firstWhereOrNull((r) => r.id == widget.initial.id) ??
          widget.initial;
      return Scaffold(
        appBar: AppBar(title: Text('Details · ${e.kind.label.toLowerCase()}')),
        body: FormBody([
          Heading(
            e.title,
            Dates.dayLabel(e.date, weekday: true, includeYear: true),
          ),
          ReyncanaCard(
            child: Row(
              children: [
                Glyph(
                  typeIcon(e.kind.label),
                  typeColor(context.appColors, e.kind.label),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(e.summary)),
              ],
            ),
          ),
          if (e.note.isNotEmpty) ...[
            space,
            const Section('Notes'),
            small,
            ReyncanaCard(child: Text(e.note)),
          ],
          if (e.kind == ExtraKind.plan) ...[
            for (final id in store.planMoves(e))
              ListTile(title: Text(exercisesById[id]?.name ?? id), leading: const Icon(Icons.fitness_center)),
            if (!Dates.isFutureDateKey(e.date))
              TextButton(onPressed: () => editAt(Routes.workoutEditor, e.date, guide: e.guide,
                plannedIds: e.exerciseIds, planTitle: e.title), child: const Text('Start Workout')),
          ],
          if (e.guide != null)
            TextButton(
              onPressed: () => Get.toNamed<void>(
                '/guide/${e.guide}',
                arguments: {'date': e.date},
              ),
              child: const Text('View Guide'),
            ),
          space,
          FilledButton.icon(
            onPressed: busy
                ? null
                : e.kind == ExtraKind.weight ? () => showWeightSheet(context, e.date) : () => editAt(
                    switch (e.kind) {
                      ExtraKind.run => Routes.runEditor,
                      ExtraKind.walk => Routes.walkEditor,
                      ExtraKind.plan => Routes.planEditor,
                      ExtraKind.steps => Routes.stepsEditor,
                      ExtraKind.weight => throw StateError('Use the weight sheet'),
                    },
                    e.date,
                    record: e,
                  ),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Entry'),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    if (!await confirm(
                          context,
                          'Delete entry?',
                          '${e.title} · ${Dates.dayLabel(e.date)}',
                          'Delete',
                        ) ||
                        !mounted) {
                      return;
                    }
                    setState(() => busy = true);
                    try {
                      await store.deleteExtra(e);
                      if (context.mounted) Navigator.pop(context);
                    } catch (err) {
                      if (mounted) {
                        setState(() {
                          busy = false;
                          error = err.toString();
                        });
                      }
                    }
                  },
            child: Text(
              'Delete Entry',
              style: TextStyle(color: context.appColors.error),
            ),
          ),
          if (error != null) Text(error!),
        ]),
      );
    });
  }
}
