import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/records.dart';
import '../data/reyncana_api.dart';
import '../reyncana_controller.dart';
import '../data/static/exercises.dart';
import 'training/catalog.dart';
import 'training/weight.dart';
import 'journal_editor.dart';
import 'widgets.dart';

Future<void> openWorkoutEditor(
  BuildContext context,
  ReyncanaController controller, {
  DateTime? date,
  WorkoutSession? session,
}) async {
  final day = date ?? session?.date ?? dateOnly(DateTime.now());
  if (session == null && await showWeightSheet(context, dateKey(day), beforeWorkout: true) != true) return;
  if (!context.mounted) return;
  final saved = await Navigator.of(context).push<WorkoutSession>(
    MaterialPageRoute(
      builder: (_) => WorkoutEditor(
        controller: controller,
        session: session,
        date: day,
      ),
    ),
  );
  if (saved == null || session != null || !context.mounted) return;

  final reflect = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Workout Saved',
            style: Theme.of(sheetContext).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            '${saved.title} · ${saved.sets.length} sets on ${dayLabel(saved.date)}',
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            icon: const Icon(Icons.edit_note_outlined),
            label: const Text('Write a Reflection'),
            onPressed: () => Navigator.pop(sheetContext, true),
          ),
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: const Text('Later'),
          ),
        ],
      ),
    ),
  );
  if (reflect == true && context.mounted) {
    await openJournalEditor(context, controller, session: saved);
  }
}

class WorkoutEditor extends StatefulWidget {
  const WorkoutEditor({
    super.key,
    required this.controller,
    required this.date,
    this.session,
    this.guide,
    this.exercise,
    this.plannedIds,
    this.planTitle,
  });

  final ReyncanaController controller;
  final DateTime date;
  final WorkoutSession? session;
  final String? guide, exercise, planTitle;
  final List<String>? plannedIds;

  @override
  State<WorkoutEditor> createState() => _WorkoutEditorState();
}

class _WorkoutEditorState extends State<WorkoutEditor> {
  final _form = GlobalKey<FormState>();
  final _key = draftKey();
  final _started = DateTime.now();
  DateTime? _deadline;
  late final _title = TextEditingController(
    text: widget.session?.title ?? widget.planTitle ?? widget.guide ?? 'Open Workout',
  );
  late final List<_ExerciseDraft> _exercises;
  late DateTime _date = widget.date;
  final _seconds = ValueNotifier<int?>(null);
  Timer? _timer;
  _SetDraft? _timerSet;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    if (session == null) {
      _exercises = [
        if (widget.exercise != null)
          _ExerciseDraft(widget.exercise!, [_SetDraft(reps: '10')]),
        for (final id in {...?guides[widget.guide], ...?widget.plannedIds})
          if (exercisesById[id] case final move?)
            _ExerciseDraft(move.name, [_SetDraft(reps: '10')], id: move.id),
      ];
    } else {
      final groups = <String, _ExerciseDraft>{};
      for (final set in session.sets) {
        final item = groups.putIfAbsent(set.exerciseId ?? set.exercise, () =>
          _ExerciseDraft(displayExerciseName(set.exercise), [], id: set.exerciseId));
        item.sets.add(_SetDraft(
          weight: formatWeight(set.weightKg),
          reps: set.repetitions.toString(),
          done: set.done,
        ));
      }
      _exercises = groups.values.toList();
    }
  }

  void _startTimer(_SetDraft set) {
    _timer?.cancel();
    _timerSet = set;
    final rest = widget.controller.theme.restSec.value;
    if (rest == 0) {
      _stopTimer(null);
      return;
    }
    _seconds.value = rest;
    _deadline = DateTime.now().add(Duration(seconds: rest));
    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      final milliseconds = _deadline!.difference(DateTime.now()).inMilliseconds;
      final remaining = milliseconds <= 0 ? 0 : (milliseconds / 1000).ceil();
      _seconds.value = remaining;
      if (remaining == 0) {
        timer.cancel();
        _timerSet = null;
      }
    });
  }

  void _stopTimer(int? value) {
    _timer?.cancel();
    _timerSet = null;
    _seconds.value = value;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _seconds.dispose();
    _title.dispose();
    super.dispose();
  }

  int get _total =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get _done => _exercises.fold(
    0,
    (sum, exercise) => sum + exercise.sets.where((set) => set.done).length,
  );

  void _toggle(_ExerciseDraft exercise, _SetDraft set) {
    if (!set.done && (exercise.name.trim().isEmpty || !set.isValid)) {
      setState(
        () => set.error = 'Enter a movement, weight and rep count to complete the set.',
      );
      return;
    }
    setState(() {
      set.done = !set.done;
      set.error = null;
      _error = null;
    });
    if (set.done) {
      _startTimer(set);
    } else if (identical(_timerSet, set)) {
      _stopTimer(null);
    }
  }

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    final sets = <WorkoutSet>[];
    for (final exercise in _exercises) {
      for (final set in exercise.sets) {
        if (!set.isValid || exercise.name.trim().isEmpty) {
          setState(
            () => _error =
                'Check the exercise name, weight and reps for each set.',
          );
          return;
        }
        sets.add(
          WorkoutSet(
            exercise: exercise.name.trim(),
            exerciseId: exercise.id,
            weightKg: set.weightValue!,
            repetitions: set.repsValue!,
            done: set.done,
          ),
        );
      }
    }
    if (_done == 0) {
      setState(
        () => _error = 'Complete at least one set before saving.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.controller.saveWorkout(
        WorkoutSession(
          id: widget.session?.id,
          title: _title.text.trim(),
          date: _date,
          sets: sets,
          durationMin:
              widget.session?.durationMin ??
              ((DateTime.now().difference(_started).inSeconds + 59) ~/ 60)
                  .clamp(1, 1440),
        ),
        key: _key,
      );
      if (!mounted) return;
      _stopTimer(null);
      Navigator.of(context).pop(saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _exercise(BuildContext context, _ExerciseDraft exercise, int index) {
    final colors = Theme.of(context).colorScheme;
    final count = exercise.sets.where((set) => set.done).length;
    return ExpansionTile(
      key: ObjectKey(exercise),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      initiallyExpanded: true,
      maintainState: true,
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(
        exercise.name.trim().isEmpty ? 'New Exercise' : exercise.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '$count/${exercise.sets.length} sets completed',
        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
      ),
      children: [
        TextFormField(
          initialValue: exercise.name,
          enabled: !_saving,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration('Exercise name'),
          onChanged: (value) => setState(() {
            exercise.name = value;
            if (exercisesById[exercise.id]?.name != value) exercise.id = null;
          }),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < exercise.sets.length; i++) _setRow(exercise, i),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Set'),
              onPressed: _saving || _total >= 100
                  ? null
                  : () => setState(
                      () => exercise.sets.add(_SetDraft(reps: '10')),
                    ),
            ),
            TextButton(
              onPressed: _saving
                  ? null
                  : () {
                      if (exercise.sets.contains(_timerSet)) _stopTimer(null);
                      setState(() => _exercises.remove(exercise));
                    },
              child: const Text('Remove Exercise'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _setRow(_ExerciseDraft exercise, int index) {
    final set = exercise.sets[index];
    return Padding(
      key: ObjectKey(set),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(width: 23, child: Text('${index + 1}')),
              Expanded(
                child: TextFormField(
                  initialValue: set.weight,
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: fieldDecoration('Kg'),
                  onChanged: (value) => set.weight = value,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: set.reps,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration('Reps'),
                  onChanged: (value) => set.reps = value,
                ),
              ),
              const SizedBox(width: 3),
              IconButton(
                isSelected: set.done,
                tooltip: set.done
                    ? 'Uncheck set ${index + 1}'
                    : 'Complete set ${index + 1}',
                icon: const Icon(Icons.check_box_outline_blank),
                selectedIcon: Icon(
                  Icons.check_box,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: _saving ? null : () => _toggle(exercise, set),
              ),
              IconButton(
                tooltip: 'Remove set ${index + 1}',
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                onPressed: _saving || exercise.sets.length == 1
                    ? null
                    : () {
                        if (identical(_timerSet, set)) _stopTimer(null);
                        setState(() => exercise.sets.removeAt(index));
                      },
              ),
            ],
          ),
          FormError(set.error),
        ],
      ),
    );
  }

  Widget _restTimer() => ValueListenableBuilder<int?>(
    valueListenable: _seconds,
    builder: (context, seconds, _) {
      final theme = Theme.of(context);
      final running = seconds != null && seconds > 0;
      if (!running) return const SizedBox.shrink();
      final remaining = seconds;
      final clock =
          '${(remaining ~/ 60).toString().padLeft(2, '0')}:'
          '${(remaining % 60).toString().padLeft(2, '0')}';
      return Panel(
        child: Row(
          children: [
            SizedBox.square(
              dimension: 37,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: (remaining / widget.controller.theme.restSec.value)
                          .clamp(0.0, 1.0),
                      strokeWidth: 3,
                      backgroundColor: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  Icon(
                    Icons.timer_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rest Timer',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text('Time remaining', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Add 15 seconds',
              onPressed: () {
                _deadline = _deadline!.add(const Duration(seconds: 15));
                _seconds.value = remaining + 15;
              },
              icon: const Icon(Icons.more_time),
            ),
            const SizedBox(width: 6),
            Column(
              children: [
                Text(
                  clock,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: () => _stopTimer(0),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: ReyncanaBar(
        controller: widget.controller,
        title: widget.session == null ? 'New Workout' : 'Edit Workout',
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _restTimer(),
                  SaveButton(
                    saving: _saving,
                    label: 'Save Workout',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: PageList(
          children: [
            ActivityDateButton(
              date: _date,
              onChanged: (date) => setState(() => _date = date),
              enabled: !_saving,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              maxLength: 80,
              enabled: !_saving,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration('Session name'),
              validator: (title) => title == null || title.trim().isEmpty
                  ? 'Enter a session name.'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sets Done', style: theme.textTheme.titleSmall),
                Text(
                  '$_done / $_total',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _total == 0 ? 0 : _done / _total),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  semanticsLabel: 'Workout progress',
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < _exercises.length; index++) ...[
              const Divider(height: 1),
              _exercise(context, _exercises[index], index),
            ],
            const Divider(height: 1),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Exercise'),
                onPressed: _saving || _total >= 100
                    ? null
                    : () async {
                        final move = await Navigator.push<Exercise>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CatalogPage(picking: true),
                          ),
                        );
                        if (move == null || !mounted) return;
                        if (_exercises.any((e) => e.id == move.id || (e.id == null && e.name == move.name))) {
                          setState(
                            () => _error = 'This exercise is already in your workout. Select Add Set instead.',
                          );
                          return;
                        }
                        setState(() {
                          _error = null;
                          _exercises.add(
                            _ExerciseDraft(move.name, [_SetDraft(reps: '10')], id: move.id),
                          );
                        });
                      },
              ),
            ),
            const SizedBox(height: 8),
            FormError(_error),
          ],
        ),
      ),
    );
  }
}

class _ExerciseDraft {
  _ExerciseDraft(this.name, this.sets, {this.id});
  String? id;
  String name;
  final List<_SetDraft> sets;
}

class _SetDraft {
  _SetDraft({this.weight = '0', required this.reps, this.done = false});
  String weight;
  String reps;
  bool done;
  String? error;

  double? get weightValue =>
      double.tryParse(weight.trim().replaceAll(',', '.'));
  int? get repsValue => int.tryParse(reps.trim());

  bool get isValid {
    final kg = weightValue;
    final count = repsValue;
    return kg != null &&
        kg.isFinite &&
        kg >= 0 &&
        kg <= 9999 &&
        count != null &&
        count >= 1 &&
        count <= 999;
  }
}
