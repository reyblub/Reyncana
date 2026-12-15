import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/number_format.dart';
import '../../data/reyncana_api.dart';
import '../widgets/training_sheet.dart';
import 'common.dart';

Future<bool?> showWeightSheet(BuildContext context, String date, {bool goal = false, bool beforeWorkout = false}) {
  return trainingSheet<bool>(context,
    title: goal ? 'Weight Goal' : 'Log Body Weight',
    subtitle: goal ? 'Your target in kilograms' : Dates.dayLabel(date, weekday: true),
    builder: (_) => _WeightForm(date, goal: goal, beforeWorkout: beforeWorkout));
}

class _WeightForm extends StatefulWidget {
  const _WeightForm(this.date, {required this.goal, required this.beforeWorkout});
  final String date;
  final bool goal, beforeWorkout;
  @override
  State<_WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<_WeightForm> {
  final store = Get.find<ReyncanaController>();
  late final existing = store.weightOn(widget.date);
  late final input = TextEditingController(text: (widget.goal
      ? store.weightGoal.value : existing?.weightKg)?.toString() ?? '');
  final requestKey = draftKey();
  bool saving = false;
  String? error;
  @override
  void dispose() { input.dispose(); super.dispose(); }

  Future<void> save() async {
    final kg = AppNumberFormat.parseDecimalInput(input.text, maxDecimals: 2);
    if (kg == null || kg < 1 || kg > 650) {
      setState(() => error = 'Enter a weight from 1 to 650 kg, with up to two decimals.');
      return;
    }
    setState(() { saving = true; error = null; });
    try {
      if (widget.goal) {
        await store.setWeightGoal(kg);
      } else {
        await store.saveExtra(ExtraRecord(ExtraKind.weight, widget.date,
          id: existing?.id, title: 'Body Weight', weightKg: kg), requestKey);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() { saving = false; error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = store.weights.lastOrNull;
    return ListView(padding: const EdgeInsets.all(20), children: [
      if (last != null) ...[
        Text('Last entry · ${last.summary} on ${Dates.dayLabel(last.date, shortMonth: true)}',
            style: Theme.of(context).textTheme.bodySmall), space,
      ],
      TextField(controller: input, enabled: !saving,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: (_) { if (!saving) save(); },
        decoration: InputDecoration(labelText: widget.goal ? 'Target weight' : 'Body weight',
          suffixText: 'kg', hintText: '72.4', errorText: error, errorMaxLines: 3)),
      space,
      FilledButton(onPressed: saving ? null : save, child: Text(widget.beforeWorkout ? 'Save & Start' : 'Save')),
      if (widget.beforeWorkout) TextButton(onPressed: saving ? null : () => Navigator.pop(context, true),
          child: const Text('Start without logging weight')),
    ]);
  }
}

class WeightCard extends StatelessWidget {
  const WeightCard(this.store, this.date, {super.key});
  final ReyncanaController store;
  final String date;
  @override
  Widget build(BuildContext c) => Obx(() {
    final rows = store.weights.where((e) => e.date.compareTo(date) <= 0).toList();
    final goal = store.weightGoal.value;
    return ReyncanaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text('Body Weight', style: Theme.of(c).textTheme.titleMedium),
        Wrap(children: [
          TextButton(onPressed: () => showWeightSheet(c, date, goal: true),
            child: Text(goal == null ? 'Goal' : 'Goal ${AppNumberFormat.formatDecimal(goal)} kg')),
          TextButton(onPressed: Dates.isFutureDateKey(date) ? null : () => showWeightSheet(c, date),
              child: const Text('+ Log')),
        ]),
      ]),
      if (rows.isEmpty) Text('No entries yet. Log your weight to start the curve.',
        style: Theme.of(c).textTheme.bodySmall)
      else ...[
        Text(rows.last.summary, style: Theme.of(c).textTheme.headlineMedium),
        Text(Dates.dayLabel(rows.last.date, shortMonth: true), style: Theme.of(c).textTheme.bodySmall),
        small,
        Semantics(label: 'Weight trend, ${rows.length} entries', child: SizedBox(height: 55,
          child: CustomPaint(painter: _WeightLine(rows, c.appColors.action, goal)))),
      ],
    ]));
  });
}

class _WeightLine extends CustomPainter {
  const _WeightLine(this.rows, this.color, this.goal);
  final List<ExtraRecord> rows;
  final Color color;
  final double? goal;
  @override
  void paint(Canvas canvas, Size size) {
    if (rows.isEmpty || size.width < 8) return;
    final values = rows.map((r) => r.weightKg!).toList();
    final all = [...values, ?goal];
    final low = all.reduce(math.min) - .5, high = all.reduce(math.max) + .5;
    final start = DateTime.parse(rows.first.date).toUtc().millisecondsSinceEpoch;
    final end = DateTime.parse(rows.last.date).toUtc().millisecondsSinceEpoch;
    double y(double v) => 4 + (size.height - 8) * (1 - (v - low) / (high - low));
    final paint = Paint()..color = color..strokeWidth = 2.2..style = PaintingStyle.stroke;
    if (goal != null) {
      final line = Paint()..color = color.withValues(alpha: .4)..strokeWidth = 1;
      for (var x = 0.0; x < size.width; x += 8) canvas.drawLine(Offset(x,y(goal!)), Offset(math.min(x+4, size.width),y(goal!)),line);
    }
    final path = Path();
    late Offset last;
    for (var i=0; i<rows.length; i++) {
      final t = DateTime.parse(rows[i].date).toUtc().millisecondsSinceEpoch;
      final x = end == start ? size.width / 2 : 4 + (size.width - 8) * (t - start) / (end - start);
      last = Offset(x, y(values[i]));
      if (i == 0) { path.moveTo(last.dx,last.dy); } else { path.lineTo(last.dx,last.dy); }
    }
    canvas.drawPath(path, paint);
    canvas.drawCircle(last, 3.3, Paint()..color = color);
  }
  @override
  bool shouldRepaint(_WeightLine old) => old.rows != rows || old.goal != goal || old.color != color;
}
