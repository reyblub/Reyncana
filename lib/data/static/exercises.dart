import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/constants/muscle_ids.dart';

String titleCase(String text) => text.split(' ').map((word) {
  if (word.isEmpty) return word;
  return word[0].toUpperCase() + word.substring(1);
}).join(' ');

const _displayNames = {
  '3211': 'Knee Push-Up',
  '0294': 'Dumbbell Biceps Curl',
  '0001': '3/4 Sit-Up',
  '0739': 'Sled 45° Leg Press',
};

const _legacyIds = {
  'Push-up lutut': '3211', 'Shoulder press dumbbell': '0405',
  'Row dengan resistance band': '0988', 'Biceps curl dumbbell': '0294',
  'Glute bridge': '3013',
  'Seated cable row': '0861', 'Ekstensi trisep kabel': '0201',
  'Crunch pendek': '0274', 'Leg press': '0739', 'Leg curl': '0586',
  'Calf raise berdiri': '1373',
};

const _targets = {
  'pectorals': MuscleId.chest, 'chest': MuscleId.chest,
  'delts': MuscleId.shoulders, 'shoulders': MuscleId.shoulders,
  'lats': MuscleId.back, 'upper back': MuscleId.back, 'spine': MuscleId.back,
  'traps': MuscleId.back, 'lower back': MuscleId.back, 'rhomboids': MuscleId.back,
  'levator scapulae': MuscleId.back, 'biceps': MuscleId.biceps,
  'triceps': MuscleId.triceps, 'abs': MuscleId.abs, 'obliques': MuscleId.abs,
  'serratus anterior': MuscleId.abs, 'quads': MuscleId.quads,
  'quadriceps': MuscleId.quads, 'adductors': MuscleId.quads,
  'hamstrings': MuscleId.hamstrings, 'glutes': MuscleId.glutes,
  'abductors': MuscleId.glutes, 'calves': MuscleId.calves,
  'forearms': MuscleId.forearms,
};

class Exercise {
  Exercise.fromJson(Map<String, dynamic> row)
      : id = row['id'] as String,
        name = _displayNames[row['id']] ?? titleCase((row['n'] as String).replaceAll('в°', '°')),
        equipment = titleCase(row['eq'] as String),
        bodyPart = titleCase(row['bp'] as String),
        target = row['tg'] as String,
        secondary = List<String>.from(row['sm'] as List),
        steps = List<String>.from(row['st'] as List),
        image = row['img'] as String,
        animation = row['gif'] as String;

  final String id, name, equipment, bodyPart, target, image, animation;
  final List<String> secondary, steps;
  MuscleId? get muscle => _targets[target];
  Set<MuscleId> get secondaryMuscles =>
      secondary.map((name) => _targets[name]).nonNulls.toSet();
  String get muscleLabel => muscle?.label ?? titleCase(target);
  late final String searchText = [
    name, target, muscleLabel, bodyPart, equipment, ...secondary,
  ].join(' ').toLowerCase().replaceAll('-', ' ');
}

List<Exercise> exercises = const [];
Map<String, Exercise> exercisesById = const {};
Map<String, Exercise> _byName = const {};
Future<void> loadExercises() async {
  if (exercises.isNotEmpty) return;
  final json = jsonDecode(await rootBundle.loadString('assets/catalog/exercises.json')) as List;
  final list = json.map((row) => Exercise.fromJson(row as Map<String, dynamic>)).toList();
  const featured = {'3211': 0, '0294': 1, '0001': 2};
  list.sort((a, b) {
    final rank = (featured[a.id] ?? 3).compareTo(featured[b.id] ?? 3);
    if (rank != 0) return rank;
    final order = a.name.compareTo(b.name);
    return order == 0 ? a.id.compareTo(b.id) : order;
  });
  exercises = List.unmodifiable(list);
  exercisesById = {for (final item in list) item.id: item};
  _byName = {for (final item in list) item.name.toLowerCase(): item};
}

Exercise? exerciseNamed(String name) =>
    _byName[name.toLowerCase()] ?? exercisesById[_legacyIds[name]];
String displayExerciseName(String name) => name == 'Squat berat badan'
    ? 'Bodyweight Squat' : exerciseNamed(name)?.name ?? name;
MuscleId? exerciseMuscle(String name) => name == 'Squat berat badan' || name == 'Bodyweight Squat'
    ? MuscleId.quads : exerciseNamed(name)?.muscle;

const guides = {
  'Push': ['3211', '0405'],
  'Pull': ['0988', '0294'],
  'Legs': ['2368', '3013'],
};
const focusLabels = {
  'Push': 'Chest & shoulders', 'Pull': 'Back & biceps', 'Legs': 'Legs & hips',
};
