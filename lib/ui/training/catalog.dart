import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../controllers/theme_controller.dart';
import '../../core/constants/muscle_ids.dart';
import '../../core/utils/number_format.dart';
import '../../data/static/exercises.dart';
import '../progress/body_map.dart';
import '../widgets/training_sheet.dart';
import 'common.dart';

const _defaultMediaRoot = 'https://cdn.jsdelivr.net/gh/hasaneyldrm/exercises-dataset@7455efae41b330c265e7cd4b78dfa848e7ce5ebd';
const _mediaRoot = String.fromEnvironment('EXERCISE_MEDIA_URL', defaultValue: _defaultMediaRoot);
const _mediaCredit = '© Gym visual — https://gymvisual.com/';

class _ExerciseMedia extends StatelessWidget {
  const _ExerciseMedia(this.exercise, this.gender, {this.animated = false});
  final Exercise exercise;
  final String gender;
  final bool animated;
  @override
  Widget build(BuildContext c) {
    final fallback = BodyThumbnail(muscle: exercise.muscle, gender: gender);
    final file = animated ? 'videos/${exercise.animation}' : 'images/${exercise.image}';
    Widget imageAt(String root, ImageErrorWidgetBuilder onError) => Image.network(
      '$root/$file', fit: BoxFit.contain, cacheWidth: animated ? 180 : 104,
      frameBuilder: (_, child, frame, _) => frame == null ? fallback : child,
      errorBuilder: onError,
    );
    return Semantics(image: true, label: '${exercise.name}. $_mediaCredit', child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(color: c.appColors.surfaceRaised,
        child: imageAt(_mediaRoot, (_, _, _) {
          if (_mediaRoot != _defaultMediaRoot) return fallback;
          return imageAt('https://raw.githubusercontent.com/hasaneyldrm/exercises-dataset/main',
            (_, _, _) => fallback);
        }),
      ),
    ));
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({this.picking = false, this.day, super.key});
  final bool picking;
  final String? day;
  @override
  State<CatalogPage> createState() => _CatalogState();
}

class _CatalogState extends State<CatalogPage> {
  final query = TextEditingController();
  final store = Get.find<ReyncanaController>();
  final equipment = exercises.map((e) => e.equipment).toSet().toList()..sort();
  String? gear;
  MuscleId? muscle;
  bool mapOpen = true;
  late String date = widget.day ?? Dates.todayKey();

  @override
  void dispose() { query.dispose(); super.dispose(); }

  Future<void> select(Exercise e) async {
    if (widget.picking) { Navigator.pop(context, e); return; }
    try {
      await store.addPlannedExercise(date, e.id);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> info(Exercise e) async {
    final gender = store.theme.bodyDiagram.value;
    final added = !widget.picking && store.planMoves(store.planOn(date)).contains(e.id);
    final use = await trainingSheet<bool>(context, title: e.name, subtitle: '${e.muscleLabel} · ${e.equipment}',
      builder: (ctx) => ListView(padding: const EdgeInsets.all(18), children: [
        Center(child: SizedBox.square(dimension: 180, child: _ExerciseMedia(e, gender, animated: true))),
        small, Text(_mediaCredit, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.bodySmall), space,
        ReyncanaCard(child: BodyMap(mode: BodyMapMode.detail, gender: gender,
          primaryMuscle: e.muscle, secondaryMuscles: e.secondaryMuscles, maxFigureHeight: 158)),
        space, const Section('How to perform'), small,
        for (final (i, step) in e.steps.indexed)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('${i + 1}.  $step')),
        if (e.secondary.isNotEmpty) Text('Also works · ${e.secondary.map(titleCase).join(', ')}',
          style: Theme.of(ctx).textTheme.bodySmall),
        space, FilledButton(onPressed: added ? null : () => Navigator.pop(ctx, true),
          child: Text(widget.picking ? 'Use Exercise' : added ? 'Added to Plan' : '+ Plan')),
      ]));
    if (use == true && mounted) await select(e);
  }

  @override
  Widget build(BuildContext c) {
    final needle = query.text.trim().toLowerCase().replaceAll('-', ' ');
    final filtered = exercises.where((e) => (gear == null || e.equipment == gear) &&
      (muscle == null || e.muscle == muscle) && e.searchText.contains(needle)).toList();
    final anyFilter = needle.isNotEmpty || muscle != null || gear != null;
    void reset() => setState(() { query.clear(); muscle = null; gear = null; });
    return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Obx(() {
        final gender = store.theme.bodyDiagram.value;
        final selected = store.planMoves(store.planOn(date));
        final busy = store.busy.value;
        return CustomScrollView(key: const PageStorageKey('exercise-catalog'), slivers: [
          SliverPadding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), sliver: SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Align(alignment: Alignment.centerLeft, child: BackButton(onPressed: () => Navigator.pop(c))),
              Heading(widget.picking ? 'Choose Exercise' : 'Exercises',
                '${AppNumberFormat.formatInt(filtered.length)} exercises',
                trailing: anyFilter ? TextButton(onPressed: reset, child: const Text('Reset')) : null),
              if (!widget.picking) Align(alignment: Alignment.centerLeft, child: TextButton.icon(
                icon: const Icon(Icons.event_outlined, size: 16), label: Text('Plan for ${Dates.dayLabel(date, shortMonth: true)}'),
                onPressed: () async {
                  final next = await pickDay(c, date);
                  if (next != null && mounted) setState(() => date = next);
                })),
              TextField(controller: query, onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search exercise or muscle')),
              small,
              ReyncanaCard(child: Column(children: [
                InkWell(onTap: () => setState(() => mapOpen = !mapOpen), child: Row(children: [
                  Expanded(child: Text(muscle?.label ?? 'Target Muscle Area', style: Theme.of(c).textTheme.titleMedium)),
                  Icon(mapOpen ? Icons.expand_less : Icons.expand_more),
                ])),
                if (mapOpen) ...[small,
                  BodyMap(mode: BodyMapMode.picker, selectedMuscle: muscle, gender: gender,
                    maxFigureHeight: 154, onMuscleTap: (m) => setState(() => muscle = m == muscle ? null : m)),
                ],
              ])),
              small,
              Row(children: [
                Expanded(child: DropdownButtonFormField<String>(initialValue: gear ?? '', key: ValueKey(gear),
                  isExpanded: true, decoration: const InputDecoration(labelText: 'Equipment', isDense: true),
                  items: [const DropdownMenuItem(value: '', child: Text('All equipment')),
                    for (final g in equipment) DropdownMenuItem(value: g, child: Text(g))],
                  onChanged: (g) => setState(() => gear = g == '' ? null : g))),
                const SizedBox(width: 8),
                Expanded(child: DropdownButtonFormField<String>(initialValue: muscle?.id ?? '', key: ValueKey('muscle-${muscle?.id}'),
                  isExpanded: true, decoration: const InputDecoration(labelText: 'Muscle', isDense: true),
                  items: [const DropdownMenuItem(value: '', child: Text('All muscles')), for (final m in MuscleId.values)
                    DropdownMenuItem(value: m.id, child: Text(m.label))],
                  onChanged: (id) => setState(() => muscle = MuscleId.fromId(id)))),
              ]),
              small,
              if (filtered.isNotEmpty) Text(_mediaCredit, style: Theme.of(c).textTheme.labelSmall),
              if (filtered.isEmpty) const Empty('No matching exercises. Try another name or reset your filters.'),
            ]),
          )),
          SliverPadding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), sliver: SliverList.builder(
            itemCount: filtered.length, itemBuilder: (ctx, i) {
              final e = filtered[i], added = !widget.picking && selected.contains(e.id);
              return Padding(key: ValueKey(e.id), padding: const EdgeInsets.only(bottom: 7),
                child: ReyncanaCard(padding: const EdgeInsets.fromLTRB(10, 10, 8, 10), child: Row(children: [
                  Expanded(child: InkWell(onTap: () => info(e), child: Row(children: [
                    SizedBox(width: 46, height: 50, child: _ExerciseMedia(e, gender)),
                    const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(e.name, style: Theme.of(c).textTheme.titleSmall),
                        Text('${e.muscleLabel} · ${e.equipment}', style: Theme.of(c).textTheme.bodySmall)])),
                  ]))),
                  const SizedBox(width: 5),
                  TextButton(style: TextButton.styleFrom(backgroundColor: added ? c.appColors.action : c.appColors.actionSoft,
                    disabledBackgroundColor: added ? c.appColors.action : null,
                    disabledForegroundColor: added ? c.appColors.onAction : null,
                    foregroundColor: added ? c.appColors.onAction : c.appColors.action, minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10)),
                    onPressed: busy || added ? null : () => select(e),
                    child: Text(widget.picking ? 'Use' : added ? 'Added' : '+ Plan',
                      style: TextStyle(color: added ? c.appColors.onAction : null))),
                ])));
            },
          )),
        ]);
      }),
    ))));
  }
}
class GuidePage extends StatelessWidget {
  const GuidePage(this.name, this.day, {super.key});
  final String name, day;
  @override
  Widget build(BuildContext c) {
    final moves = (guides[name] ?? <String>[]).map((id) => exercisesById[id]).nonNulls.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Guide')),
      body: FormBody([
        Heading(name, '${focusLabels[name]} · ${moves.length} exercises'),
        if (moves.isNotEmpty)
          ReyncanaCard(
            child: BodyMap(
              mode: BodyMapMode.detail,
              gender: Get.find<ThemeController>().bodyDiagram.value,
              primaryMuscle: moves.first.muscle,
              secondaryMuscles: {?moves.last.muscle},
              maxFigureHeight: 175,
            ),
          ),
        space,
        const Section('Exercise Order'),
        small,
        ReyncanaCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, e) in moves.indexed)
                ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(e.name),
                  subtitle: Text(e.equipment),
                ),
            ],
          ),
        ),
        space,
        FilledButton.icon(
          onPressed: () => editAt(
            Routes.workoutEditor,
            day.compareTo(Dates.todayKey()) > 0 ? Dates.todayKey() : day,
            guide: name,
          ),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start with These Exercises'),
        ),
        small,
        OutlinedButton.icon(
          onPressed: () => editAt(Routes.planEditor, day, guide: name),
          icon: const Icon(Icons.event_outlined),
          label: const Text('Schedule Workout'),
        ),
      ]),
    );
  }
}
