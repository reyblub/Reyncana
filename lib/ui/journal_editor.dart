// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/records.dart';
import '../data/reyncana_api.dart';
import '../reyncana_controller.dart';
import 'widgets.dart';

Future<JournalEntry?> openJournalEditor(
  BuildContext context,
  ReyncanaController controller, {
  JournalEntry? entry,
  WorkoutSession? session,
  DateTime? date,
}) => Navigator.of(context).push<JournalEntry>(
  MaterialPageRoute(
    builder: (_) => JournalEditor(
      controller: controller,
      entry: entry,
      session: session,
      date: date ?? entry?.date ?? session?.date ?? dateOnly(DateTime.now()),
    ),
  ),
);

class JournalEditor extends StatefulWidget {
  const JournalEditor({
    super.key,
    required this.controller,
    required this.date,
    this.entry,
    this.session,
  });

  final ReyncanaController controller;
  final JournalEntry? entry;
  final WorkoutSession? session;
  final DateTime date;

  @override
  State<JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<JournalEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _body = TextEditingController(text: widget.entry?.body);
  late DateTime _date = widget.date;
  late JournalMood? _mood = widget.entry?.mood ?? JournalMood.calm;
  late String? _sessionId =
      widget.entry?.workoutSessionId ?? widget.session?.id;
  String? _error;
  bool _saving = false;
  final _requestKey = draftKey();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final mood = _mood;
    final valid = _form.currentState?.validate() ?? false;
    if (!valid || mood == null) {
      setState(() => _error = mood == null ? 'Choose a mood.' : null);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.controller.saveJournal(
        JournalEntry(
          id: widget.entry?.id,
          title: _title.text.trim(),
          body: _body.text.trim(),
          mood: mood,
          date: _date,
          workoutSessionId: _sessionId,
        ),
        key: _requestKey,
      );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: ReyncanaBar(
        controller: widget.controller,
        title: widget.entry == null ? 'New Journal Entry' : 'Edit Journal Entry',
      ),
      body: Form(
        key: _form,
        child: PageList(
          children: [
            Text(
              widget.entry == null ? 'Write a Reflection' : 'Edit Reflection',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            ActivityDateButton(
              date: _date,
              enabled: !_saving,
              onChanged: (value) => setState(() {
                _date = value;
                _sessionId = null;
              }),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final sessions = widget.controller.day(_date).workouts;
              if (sessions.isEmpty) return const SizedBox.shrink();
              final selected =
                  sessions.any((session) => session.id == _sessionId)
                  ? _sessionId
                  : '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(dateKey(_date)),
                  initialValue: selected,
                  isExpanded: true,
                  decoration: fieldDecoration('Link to workout'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Daily Journal'),
                    ),
                    for (final session in sessions)
                      DropdownMenuItem(
                        value: session.id,
                        child: Text(
                          '${session.title} · ${session.sets.length} sets',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _sessionId = value == '' ? null : value;
                        }),
                ),
              );
            }),
            Text('Mood', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final mood in JournalMood.values)
                  ChoiceChip(
                    label: Text(mood.label),
                    selected: mood == _mood,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() {
                            _mood = mood;
                            _error = null;
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              enabled: !_saving,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: fieldDecoration('Title (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _body,
              enabled: !_saving,
              maxLength: 5000,
              minLines: 5,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration('Notes'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Write your note.'
                  : null,
            ),
            const SizedBox(height: 16),
            FormError(_error),
            SaveButton(
              saving: _saving,
              label: 'Save Entry',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
