import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/local_records.dart';
import 'data/static/exercises.dart';

import 'data/records.dart';
import 'data/extra_record.dart';
import 'controllers/auth_controller.dart';
import 'controllers/theme_controller.dart';
import 'core/constants/api_config.dart';
import 'core/utils/date_utils.dart';
import 'data/reyncana_api.dart';

class ReyncanaController extends GetxController with WidgetsBindingObserver {
  ReyncanaController(this._api, this.auth, this.theme, this._prefs);
  final SharedPreferences _prefs;
  final ReyncanaApi _api;
  final AuthController auth;
  final ThemeController theme;
  final workouts = <WorkoutSession>[].obs,
      journals = <JournalEntry>[].obs,
      extras = <ExtraRecord>[].obs;
  final loading = false.obs, busy = false.obs, ready = false.obs;
  final failure = RxnString();
  final chosen = AppDateUtils.todayKey().obs,
      calendar = AppDateUtils.todayKey().obs,
      logDate = RxnString(),
      logType = 'All'.obs;
  LocalRecords? _local;
  Worker? _watcher;
  Timer? _retry;
  final queued = 0.obs, rejected = false.obs;
  final weightGoal = Rxn<double>();
  bool _again = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    if (ApiConfig.useFirebase) {
      _watcher = everAll([auth.uid, auth.emailVerified], (_) => _reset());
    }
    _reset();
  }

  void _reset() {
    _retry?.cancel();
    _local = null;
    _again = false;
    workouts.clear();
    journals.clear();
    extras.clear();
    queued.value = 0;
    weightGoal.value = null;
    rejected.value = false;
    loading.value = busy.value = ready.value = false;
    failure.value = null;
    auth.streakDays.value = 0;
    logDate.value = null;
    logType.value = 'All';
    if (ApiConfig.useFirebase && !auth.isVerified) return;
    final user = ApiConfig.useFirebase ? auth.uid.value! : 'local-demo';
    final local = LocalRecords(_prefs, 'records.v2|${_api.endpoint}|$user');
    _local = local;
    _publish(local);
    unawaited(refreshRecords());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refreshRecords());
  }

  void _publish(LocalRecords local) {
    if (_local != local) return;
    final rows = local.visible();
    workouts.assignAll(rows['workout-sessions']!.map(WorkoutSession.fromJson));
    journals.assignAll(rows['journal-entries']!.map(JournalEntry.fromJson));
    extras.assignAll([
      for (final path in ReyncanaApi.resources.skip(2))
        ...rows[path]!.map(ExtraRecord.fromJson),
    ]);
    weightGoal.value = local.goal;
    queued.value = local.pending.length;
    rejected.value = local.pending.any((op) => op['error'] != null);
    ready.value = true;
    _streak();
  }

  Future<void> refreshRecords() async {
    final local = _local;
    if (local == null) return;
    if (loading.value) { _again = true; return; }
    loading.value = true;
    _retry?.cancel();
    try {
      do {
        _again = false;
        while (local.pending.isNotEmpty) {
          final op = local.pending.first;
          if (op['error'] != null) throw ApiException(op['error'] as String);
          RecordJson? row;
          try {
            row = await _api.write(op['method'], op['path'], op['id'], op['body'], op['key']);
          } on ApiException catch (error) {
            if (_local != local) return;
            if ([400, 404, 409, 413, 422].contains(error.status)) {
              await local.change((state) {
                final first = (state['pending'] as List).firstOrNull;
                if (first?['key'] == op['key']) first['error'] = error.message;
              });
            }
            rethrow;
          }
          if (_local != local) return;
          await local.change((state) {
            LocalRecords.apply(state['base'] as Map, op, row);
            (state['pending'] as List).removeWhere((v) => v['key'] == op['key']);
          });
          if (_local != local) return;
          _publish(local);
        }
        final groups = await _api.snapshot();
        if (_local != local) return;
        await local.change((state) => state['base'] = groups);
        if (_local != local) return;
        _publish(local);
        failure.value = null;
      } while (_again || local.pending.isNotEmpty);
    } catch (error) {
      if (_local == local) {
        _publish(local);
        failure.value = error is ApiException ? error.message : 'Could not sync with the server.';
        if (local.pending.isNotEmpty && !rejected.value) {
          _retry = Timer(const Duration(seconds: 30), refreshRecords);
        }
      }
    } finally {
      if (_local == local) loading.value = false;
    }
  }

  Future<void> setWeightGoal(double value) async {
    final local = _local!;
    await local.change((state) => state['goal'] = value);
    _publish(local);
  }

  Future<void> discardRejectedChange() async {
    final local = _local;
    if (local == null || !rejected.value || loading.value) return;
    await local.change((state) {
      final queue = state['pending'] as List;
      final invalid = queue.first;
      if (invalid['error'] == null) return;
      queue.removeAt(0);
      if (invalid['method'] == 'POST') {
        queue.removeWhere((v) => v['id'] == invalid['id'] && v['path'] == invalid['path']);
        if (invalid['path'] == 'workout-sessions') {
          for (final op in queue) {
            if (op['body']['workoutSessionId'] == invalid['id']) op['body']['workoutSessionId'] = null;
          }
        }
      }
    });
    _publish(local);
    await refreshRecords();
  }

  void toggleTheme(Brightness brightness) => theme.toggleTheme(brightness);
  void showLog({String? day, String type = 'All'}) {
    logDate.value = day;
    logType.value = type;
    auth.activeTabIndex.value = 1;
  }

  ExtraRecord? manual(String d) =>
      extras.firstWhereOrNull((e) => e.kind == ExtraKind.steps && e.date == d);
  int? stepsFor(String d) {
    final total = manual(d);
    if (total != null) return total.steps;
    final counts = extras
        .where((e) => e.date == d && e.kind.activity)
        .map((e) => e.steps)
        .nonNulls;
    return counts.isEmpty ? null : counts.reduce((a, b) => a + b);
  }

  void _streak() {
    final dates = {
      for (final w in workouts) dateKey(w.date),
      for (final e in extras)
        if (e.kind.activity) e.date,
    };
    var d = AppDateUtils.todayKey(), n = 0;
    if (!dates.contains(d)) d = AppDateUtils.shiftDays(d, -1);
    while (dates.contains(d)) {
      n++;
      d = AppDateUtils.shiftDays(d, -1);
    }
    auth.streakDays.value = n;
  }

  ActivityDay day(DateTime date) {
    final key = dateKey(date);
    return ActivityDay(
      date: dateOnly(date),
      workouts: workouts.where((item) => dateKey(item.date) == key).toList(),
      journals: journals.where((item) => dateKey(item.date) == key).toList(),
    );
  }

  List<ActivityDay> get history {
    final dates = {
      for (final item in workouts) dateOnly(item.date),
      for (final item in journals) dateOnly(item.date),
    }.toList()..sort((a, b) => b.compareTo(a));
    return dates.map(day).toList(growable: false);
  }

  WorkoutSession? workoutById(String? id) {
    if (id == null) return null;
    for (final workout in workouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  JournalEntry? journalById(String id) {
    for (final entry in journals) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  Future<RecordJson> _stage(String path, String? id, RecordJson body, {
    String? key, bool delete = false,
  }) async {
    final local = _local;
    if (local == null) throw const ApiException('Sign in to save a record.');
    if (busy.value) throw const ApiException('Another change is being saved.');
    busy.value = true;
    final recordId = id ?? key ?? draftKey();
    final created = DateTime.now().toUtc().toIso8601String();
    try {
      await local.change((state) {
        final pending = state['pending'] as List;
        final invalid = pending.firstOrNull;
        final method = delete ? 'DELETE' : id == null ? 'POST' : 'PUT';
        final op = {'method': method, 'id': recordId, 'path': path, 'body': body,
          'key': key ?? draftKey(), 'createdAt': created};
        if (invalid != null && invalid['error'] != null &&
            invalid['id'] == recordId && invalid['path'] == path && !delete) {
          pending[0] = {...op, 'method': invalid['method']};
        } else {
          pending.add(op);
        }
      });
      if (_local != local) throw const ApiException('The signed-in account changed.');
      _publish(local);
      unawaited(refreshRecords());
      return {...body, 'id': recordId, 'createdAt': created};
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('This change could not be saved on the device. Please try again.');
    } finally {
      if (_local == local) busy.value = false;
    }
  }

  Future<WorkoutSession> saveWorkout(WorkoutSession value, {String? key}) async =>
      WorkoutSession.fromJson(await _stage('workout-sessions', value.id, value.toJson(), key: key));
  Future<JournalEntry> saveJournal(JournalEntry value, {String? key}) async =>
      JournalEntry.fromJson(await _stage('journal-entries', value.id, value.toJson(), key: key));
  Future<ExtraRecord> saveExtra(ExtraRecord value, String key) async =>
      ExtraRecord.fromJson(await _stage(value.kind.path, value.id, value.toJson(), key: key));
  Future<void> deleteWorkout(String id) async { await _stage('workout-sessions', id, {}, delete: true); }
  Future<void> deleteJournal(String id) async { await _stage('journal-entries', id, {}, delete: true); }
  Future<void> deleteExtra(ExtraRecord value) async { await _stage(value.kind.path, value.id!, {}, delete: true); }

  List<ExtraRecord> get weights => extras.where((e) => e.kind == ExtraKind.weight).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  ExtraRecord? weightOn(String date) =>
      extras.firstWhereOrNull((e) => e.kind == ExtraKind.weight && e.date == date);
  ExtraRecord? planOn(String date) {
    final list = extras.where((e) => e.kind == ExtraKind.plan && e.date == date).toList()
      ..sort((a, b) => (a.start ?? '99').compareTo(b.start ?? '99'));
    return list.firstOrNull;
  }

  Set<String> planMoves(ExtraRecord? plan) => {
    ...?guides[plan?.guide], ...?plan?.exerciseIds,
  };
  Future<void> addPlannedExercise(String day, String exerciseId) async {
    final plan = planOn(day);
    if (planMoves(plan).contains(exerciseId)) return;
    if (planMoves(plan).length >= 100) throw const ApiException('A plan can hold up to 100 exercises.');
    await saveExtra(ExtraRecord(ExtraKind.plan, day, id: plan?.id,
      title: plan?.title ?? 'Workout Plan', note: plan?.note ?? '',
      start: plan?.start, end: plan?.end, guide: plan?.guide,
      exerciseIds: [...?plan?.exerciseIds, exerciseId],
    ), draftKey());
  }
  @override
  void onClose() {
    _watcher?.dispose();
    _local = null;
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _api.close();
    super.onClose();
  }
}
