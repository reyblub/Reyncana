import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'reyncana_api.dart';

typedef RecordJson = Map<String, dynamic>;
typedef RecordGroups = Map<String, List<RecordJson>>;

/// The acknowledged server snapshot and the ordered upload queue share one
/// preference value. A restart can always rebuild the same visible records.
class LocalRecords {
  LocalRecords(this.prefs, this.key) {
    final raw = prefs.getString(key);
    _state = raw == null ? {'base': {}, 'pending': []} : jsonDecode(raw) as RecordJson;
  }

  final SharedPreferences prefs;
  final String key;
  late RecordJson _state;
  Future<void> _tail = Future.value();
  List<RecordJson> get pending => (_state['pending'] as List).cast<RecordJson>();
  double? get goal => (_state['goal'] as num?)?.toDouble();

  Future<void> change(void Function(RecordJson) update) {
    final task = _tail.then((_) async {
      final next = jsonDecode(jsonEncode(_state)) as RecordJson;
      update(next);
      if (!await prefs.setString(key, jsonEncode(next))) {
        throw const ApiException('Could not save to this device. Please try again.');
      }
      _state = next;
    });
    _tail = task.catchError((Object _) {});
    return task;
  }

  RecordGroups visible() {
    final groups = <String, List<RecordJson>>{
      for (final path in ReyncanaApi.resources)
        path: [for (final row in (_state['base'][path] ?? [])) Map<String, dynamic>.from(row as Map)],
    };
    for (final op in pending) {
      apply(groups, op, op['method'] == 'DELETE' ? null : {
        ...(op['body'] as RecordJson), 'id': op['id'], 'createdAt': op['createdAt'],
      });
    }
    return groups;
  }

  static void apply(Map groups, RecordJson op, RecordJson? row) {
    final path = op['path'], id = op['id'];
    final rows = (groups[path] ??= []) as List;
    rows.removeWhere((item) => item['id'] == id);
    if (row != null) rows.insert(0, row);
    if (path == 'workout-sessions') {
      for (final note in (groups['journal-entries'] ?? []) as List) {
        if (note['workoutSessionId'] == id && (row == null || note['date'] != row['date'])) {
          note['workoutSessionId'] = null;
        }
      }
    }
  }
}
