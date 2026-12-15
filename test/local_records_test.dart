import 'package:flutter_test/flutter_test.dart';
import 'package:reyncana/data/local_records.dart';
import 'package:reyncana/data/reyncana_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('A restart restores pending edits, deletions and workout links in order', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = LocalRecords(prefs, 'demo');
    await store.change((s) {
      s['base'] = {
        'workout-sessions': [{'id':'w', 'date':'2026-01-02', 'title':'First'}],
        'journal-entries': [{'id':'j', 'date':'2026-01-02', 'workoutSessionId':'w'}],
      };
      s['pending'] = [
        {'method':'PUT', 'path':'workout-sessions', 'id':'w', 'key':'k1',
          'body':{'date':'2026-01-03', 'title':'Updated'}, 'createdAt':'2026-01-03'},
      ];
    });
    final restored = LocalRecords(prefs, 'demo');
    expect(restored.visible()['workout-sessions']!.single['title'], 'Updated');
    expect(restored.visible()['journal-entries']!.single['workoutSessionId'], isNull);
    expect(LocalRecords(prefs, 'another-account').pending, isEmpty);
    await restored.change((s) {
      final queue = s['pending'] as List;
      final op = queue.removeAt(0);
      LocalRecords.apply(s['base'] as Map, op, {'id':'w', ...(op['body'] as RecordJson)});
      queue.add({'method':'DELETE', 'path':'workout-sessions', 'id':'w', 'key':'k2', 'body':{}});
    });
    final after = LocalRecords(prefs, 'demo');
    expect(after.visible()['workout-sessions'], isEmpty);
    expect(after.pending.single['key'], 'k2');
    expect(after.visible().keys, containsAll(ReyncanaApi.resources));
  });
}
