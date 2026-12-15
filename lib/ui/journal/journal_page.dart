// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../shell/app_header.dart';
import '../training/common.dart';

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});
  @override
  Widget build(BuildContext c) {
    final store = Get.find<ReyncanaController>(), colors = c.appColors;
    return Obx(() {
      final selected = store.calendar.value,
          day = Dates.parseDateKey(selected),
          first = DateTime(day.year, day.month, 1),
          month = Dates.monthYearLabel(selected.substring(0, 7)),
          notes = timeline(store),
          dates = List.generate(
            Dates.daysInMonth(day.year, day.month),
            (i) => Dates.formatDateKey(DateTime(day.year, day.month, i + 1)),
          ),
          future = Dates.isFutureDateKey(selected);
      final current = notes
              .where(
                (it) =>
                    it.date == selected &&
                    (it.type == 'Journal' || it.type == 'Plan'),
              )
              .toList(),
          cells = <String?>[...List.filled(first.weekday - 1, null), ...dates];
      while (cells.length % 7 != 0) {
        cells.add(null);
      }
      return PageViewport(
        children: [
          const Heading('Journal', 'Reflections & workout schedule', trailing: SyncStatus()),
          ReyncanaCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => store.calendar.value =
                          Dates.shiftMonthRetainingDay(selected, -1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        month,
                        textAlign: TextAlign.center,
                        style: Theme.of(c).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: () => store.calendar.value =
                          Dates.shiftMonthRetainingDay(selected, 1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final d in Dates.shortWeekdays)
                      Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                small,
                for (var i = 0; i < cells.length; i += 7)
                  Row(
                    children: [
                      for (final d in cells.skip(i).take(7))
                        Expanded(
                          child: d == null
                              ? const SizedBox(height: 45)
                              : Semantics(
                                  selected: d == selected,
                                  button: true,
                                  label: Dates.dayLabel(d, weekday: true),
                                  child: InkWell(
                                    onTap: () => store.calendar.value = d,
                                    borderRadius: BorderRadius.circular(11),
                                    child: Container(
                                      height: 45,
                                      decoration: BoxDecoration(
                                        color: d == selected
                                            ? colors.action
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '${Dates.parseDateKey(d).day}',
                                            style: TextStyle(
                                              color: d == selected
                                                  ? colors.onAction
                                                  : colors.textPrimary,
                                              fontWeight: d == selected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          SizedBox(
                                            height: 5,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                for (final t in [
                                                  'Journal',
                                                  'Plan',
                                                ])
                                                  if (notes.any(
                                                    (n) =>
                                                        n.type == t &&
                                                        n.date == d,
                                                  ))
                                                    Container(
                                                      margin:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 1,
                                                          ),
                                                      width: 5,
                                                      height: 5,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: d == selected
                                                            ? colors.onAction
                                                            : typeColor(
                                                                colors,
                                                                t,
                                                              ),
                                                      ),
                                                    ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                    ],
                  ),
                small,
                Wrap(
                  spacing: 14,
                  children: [
                    for (final t in ['Journal', 'Plan'])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            color: typeColor(colors, t),
                            size: 7,
                          ),
                          const SizedBox(width: 4),
                          Text(t, style: Theme.of(c).textTheme.labelSmall),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          space,
          ReyncanaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Section('${Dates.dayLabel(selected, shortMonth: true)} Reflection',
              action: future ? '+ Plan' : '+ Note',
              onTap: () => editAt(future ? Routes.planEditor : Routes.journalEditor, selected)),
            if (current.isEmpty)
              Text(future ? 'No workout scheduled for this day.' : 'No reflection yet. Add a note for this day.',
                style: Theme.of(c).textTheme.bodySmall)
            else for (final item in current)
              ListTile(contentPadding: EdgeInsets.zero, title: Text(item.title),
                subtitle: Text(item.value is JournalEntry ? (item.value as JournalEntry).body : item.detail,
                  maxLines: 3, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right), onTap: () => openDetail(item.value)),
          ])),
          space,
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () => editAt(Routes.planEditor, selected),
                icon: const Icon(Icons.event_outlined),
                label: const Text('Schedule Workout'),
              ),
            ],
          ),
        ],
      );
    });
  }
}
