// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/records.dart';
import '../data/static/exercises.dart';
import '../data/reyncana_api.dart';
import '../reyncana_controller.dart';
import 'journal_editor.dart';
import 'widgets.dart';
import 'workout_editor.dart';

class WorkoutListPage extends StatelessWidget {
  const WorkoutListPage({super.key, required this.controller});
  final ReyncanaController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final sessions = controller.workouts.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return PageList(
      onRefresh: controller.refreshRecords,
      children: [
        Text(
          'Strength',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => openWorkoutEditor(context, controller),
            icon: const Icon(Icons.add),
            label: const Text('Start Workout'),
          ),
        ),
        const SizedBox(height: 12),
        if (sessions.isEmpty)
          const EmptyActivity(
            icon: Icons.fitness_center_outlined,
            title: 'No workouts yet',
            message: 'Log your first set to start your workout history.',
          ),
        for (final session in sessions)
          WorkoutTile(session: session, controller: controller, showDate: true),
      ],
    );
  });
}

class JournalListPage extends StatelessWidget {
  const JournalListPage({super.key, required this.controller});
  final ReyncanaController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final entries = controller.journals.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return PageList(
      onRefresh: controller.refreshRecords,
      children: [
        Text(
          'Journal',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => openJournalEditor(context, controller),
            icon: const Icon(Icons.edit_note_outlined),
            label: const Text('Write a Reflection'),
          ),
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const EmptyActivity(
            icon: Icons.menu_book_outlined,
            title: 'No journal entries yet',
            message: 'Choose a mood and write something to remember.',
          ),
        for (final entry in entries)
          JournalTile(entry: entry, controller: controller, showDate: true),
      ],
    );
  });
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});
  final ReyncanaController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final days = controller.history;
    return PageList(
      onRefresh: controller.refreshRecords,
      children: [
        Text(
          'History',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        if (days.isEmpty)
          const EmptyActivity(
            icon: Icons.calendar_month_outlined,
            title: 'No activity yet',
            message:
                'Your workouts and notes appear here by date.',
          ),
        for (final day in days) HistoryTile(day: day, controller: controller),
      ],
    );
  });
}

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.day, required this.controller});
  final ActivityDay day;
  final ReyncanaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = day.date;
    final title = day.latestWorkout?.title ?? day.journals.first.title;
    final summary = [
      if (day.workouts.isNotEmpty) '${day.workouts.length} workouts',
      if (day.journals.isNotEmpty)
        '${day.journals.length} notes · ${day.journals.first.mood.label}',
    ].join(' + ');
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: 10,
          leading: SizedBox(
            width: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: theme.dividerColor)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${date.day}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      months[date.month - 1].substring(0, 3).toUpperCase(),
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(summary),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openDay(context, controller, date),
        ),
      ],
    );
  }
}

Future<void> openDay(
  BuildContext context,
  ReyncanaController controller,
  DateTime date,
) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    builder: (_) => DayPage(controller: controller, date: date),
  ),
);

class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.controller, required this.date});
  final ReyncanaController controller;
  final DateTime date;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ReyncanaBar(controller: controller, title: 'Day Summary'),
    body: Obx(() {
      final day = controller.day(date);
      final theme = Theme.of(context);
      return PageList(
        children: [
          Text(
            dayLabel(date, weekday: true),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          Text('Strength', style: theme.textTheme.titleLarge),
          if (day.workouts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No workouts on this date.'),
            ),
          for (final session in day.workouts)
            WorkoutTile(session: session, controller: controller),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  openWorkoutEditor(context, controller, date: date),
              icon: const Icon(Icons.add),
              label: const Text('Add Workout'),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Text('Journal', style: theme.textTheme.titleLarge),
          if (day.journals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No journal entries on this date.'),
            ),
          for (final entry in day.journals)
            JournalTile(entry: entry, controller: controller),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => openJournalEditor(
                context,
                controller,
                date: date,
                session: day.latestWorkout,
              ),
              icon: const Icon(Icons.edit_note_outlined),
              label: const Text('Write a Reflection'),
            ),
          ),
        ],
      );
    }),
  );
}

class WorkoutTile extends StatelessWidget {
  const WorkoutTile({
    super.key,
    required this.session,
    required this.controller,
    this.showDate = false,
  });

  final WorkoutSession session;
  final ReyncanaController controller;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final date = showDate ? '${dayLabel(session.date)} · ' : '';
    final summary =
        '$date${session.exerciseCount} exercises · ${session.doneSets}/${session.sets.length} sets completed';
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.fitness_center_outlined, size: 22),
          title: Text(
            session.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(summary),
          trailing: const Icon(Icons.chevron_right),
          onTap: session.id == null
              ? null
              : () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) =>
                        WorkoutDetails(controller: controller, id: session.id!),
                  ),
                ),
        ),
      ],
    );
  }
}

class JournalTile extends StatelessWidget {
  const JournalTile({
    super.key,
    required this.entry,
    required this.controller,
    this.showDate = false,
  });

  final JournalEntry entry;
  final ReyncanaController controller;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final date = showDate ? '${dayLabel(entry.date)} · ' : '';
    final linked = entry.workoutSessionId == null ? '' : ' · Workout reflection';
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.menu_book_outlined, size: 22),
          title: Text(
            entry.title.isEmpty ? 'Journal' : entry.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('$date${entry.mood.label}$linked'),
          trailing: const Icon(Icons.chevron_right),
          onTap: entry.id == null
              ? null
              : () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) =>
                        JournalDetails(controller: controller, id: entry.id!),
                  ),
                ),
        ),
      ],
    );
  }
}

Future<void> _deleteRecord(
  BuildContext context, {
  required String heading,
  required String detail,
  required Future<void> Function() remove,
}) async {
  final approved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(heading),
      content: Text(detail),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (approved != true || !context.mounted) return;
  try {
    await remove();
    if (context.mounted) Navigator.of(context).pop();
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class WorkoutDetails extends StatelessWidget {
  const WorkoutDetails({super.key, required this.controller, required this.id});
  final ReyncanaController controller;
  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ReyncanaBar(controller: controller, title: 'Workout Details'),
    body: Obx(() {
      final session = controller.workoutById(id);
      final busy = controller.busy.value;
      final theme = Theme.of(context);
      if (session == null) {
        return const PageList(
          children: [
            EmptyActivity(
              icon: Icons.fitness_center_outlined,
              title: 'Workout not found',
            ),
          ],
        );
      }
      return PageList(
        children: [
          Text(
            dayLabel(session.date, weekday: true),
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(
            session.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${session.exerciseCount} exercises · ${session.doneSets}/${session.sets.length} sets completed',
          ),
          const SizedBox(height: 18),
          for (final item in session.sets.asMap().entries) ...[
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text('${item.key + 1}'),
              title: Text(displayExerciseName(item.value.exercise)),
              subtitle: Text(item.value.done ? 'Completed' : 'Incomplete'),
              trailing: Text(
                '${formatWeight(item.value.weightKg)} kg × ${item.value.repetitions}',
              ),
            ),
          ],
          const Divider(height: 1),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: busy
                ? null
                : () =>
                      openJournalEditor(context, controller, session: session),
            icon: const Icon(Icons.edit_note_outlined),
            label: const Text('Write a Reflection'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => openWorkoutEditor(
                        context,
                        controller,
                        session: session,
                      ),
                child: const Text('Edit Workout'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => _deleteRecord(
                        context,
                        heading: 'Delete workout?',
                        detail: 'This removes the workout and unlinks its journal entries.',
                        remove: () => controller.deleteWorkout(id),
                      ),
                child: Text(
                  'Delete',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
          if (busy) const LinearProgressIndicator(),
        ],
      );
    }),
  );
}

class JournalDetails extends StatelessWidget {
  const JournalDetails({super.key, required this.controller, required this.id});
  final ReyncanaController controller;
  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ReyncanaBar(controller: controller, title: 'Journal Details'),
    body: Obx(() {
      final entry = controller.journalById(id);
      final busy = controller.busy.value;
      final theme = Theme.of(context);
      if (entry == null) {
        return const PageList(
          children: [
            EmptyActivity(
              icon: Icons.menu_book_outlined,
              title: 'Journal entry not found',
            ),
          ],
        );
      }
      final session = controller.workoutById(entry.workoutSessionId);
      return PageList(
        children: [
          Text(
            dayLabel(entry.date, weekday: true),
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(
            entry.title.isEmpty ? 'Journal' : entry.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            entry.mood.label,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (session != null) ...[
            const SizedBox(height: 12),
            WorkoutTile(session: session, controller: controller),
          ],
          const SizedBox(height: 16),
          Text(
            entry.body,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () =>
                          openJournalEditor(context, controller, entry: entry),
                child: const Text('Edit Journal Entry'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => _deleteRecord(
                        context,
                        heading: 'Delete journal entry?',
                        detail: 'This removes the entry from your history.',
                        remove: () => controller.deleteJournal(id),
                      ),
                child: Text(
                  'Delete',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
          if (busy) const LinearProgressIndicator(),
        ],
      );
    }),
  );
}
