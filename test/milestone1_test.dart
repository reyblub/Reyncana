// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_api.dart';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:reyncana/app/bindings.dart';
import 'package:reyncana/controllers/auth_controller.dart';
import 'package:reyncana/controllers/theme_controller.dart';
import 'package:reyncana/core/constants/muscle_ids.dart';
import 'package:reyncana/core/theme/app_colors.dart';
import 'package:reyncana/core/theme/app_theme.dart';
import 'package:reyncana/core/theme/muscle_map_theme.dart';
import 'package:reyncana/core/utils/date_utils.dart';
import 'package:reyncana/core/utils/number_format.dart';
import 'package:reyncana/core/utils/svg_path_parser.dart';
import 'package:reyncana/core/utils/validators.dart';
import 'package:reyncana/main.dart';
import 'package:reyncana/data/static/exercises.dart';
import 'package:reyncana/ui/progress/body_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadExercises);
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
  });

  group('Milestone 1 Core & Tokens', () {
    test(
      'ThemeController defaults and SharedPreferences persistence',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final ctrl = ThemeController(prefs);

        expect(ctrl.themeMode.value, ThemeMode.dark);
        expect(ctrl.accentKey.value, AccentKey.sky);
        expect(ctrl.bodyDiagram.value, 'male');
        expect(ctrl.restSec.value, 90);

        await ctrl.setThemeMode(ThemeMode.dark);
        await ctrl.setAccent(AccentKey.sky);
        await ctrl.setBodyDiagram('female');
        await ctrl.setRestSec(120);

        final reloaded = ThemeController(prefs);
        expect(reloaded.themeMode.value, ThemeMode.dark);
        expect(reloaded.accentKey.value, AccentKey.sky);
        expect(reloaded.bodyDiagram.value, 'female');
        expect(reloaded.restSec.value, 120);
      },
    );

    test('ThemeData attaches AppColors and MuscleMapTheme for all accents', () {
      for (final accent in AccentKey.values) {
        final light = reyncanaTheme(Brightness.light, accent: accent);
        final dark = reyncanaTheme(Brightness.dark, accent: accent);
        expect(light.extension<AppColors>(), isNotNull);
        expect(light.extension<MuscleMapTheme>(), isNotNull);
        expect(dark.extension<AppColors>(), isNotNull);
        expect(dark.extension<MuscleMapTheme>(), isNotNull);
      }
    });

    test('DateUtils, NumberFormat, and Validators follow PRD rules', () {
      expect(
        AppDateUtils.shiftMonthRetainingDay('2026-01-31', 1),
        '2026-02-28',
      );
      expect(AppDateUtils.weekDatesFor('2026-11-26'), [
        '2026-11-23',
        '2026-11-24',
        '2026-11-25',
        '2026-11-26',
        '2026-11-27',
        '2026-11-28',
        '2026-11-29',
      ]);

      expect(AppNumberFormat.formatSteps(2300), '2,300 steps');
      expect(AppNumberFormat.formatKmFromMeters(2400), '2.4 km');
      expect(AppNumberFormat.parseDecimalInput('2,4'), 2.4);
      expect(AppNumberFormat.parseDecimalInput('2.4'), 2.4);
      expect(AppNumberFormat.parseDecimalInput('2,4.5'), isNull);

      expect(AppValidators.validateDistanceKm('0'), isNotNull);
      expect(AppValidators.validateDistanceKm('2,4'), isNull);
      expect(AppValidators.validatePlanTimes(null, '19:00'), isNotNull);
      expect(AppValidators.validatePlanTimes('19:00', '18:00'), isNotNull);
      expect(AppValidators.validatePlanTimes('18:00', '19:00'), isNull);
    });

    test('BodyGeometryCache parses male & female front/back paths for all selectable muscles', () {
      for (final gender in ['male', 'female']) {
        final front = BodyGeometryCache.resolve(gender, front: true);
        final back = BodyGeometryCache.resolve(gender, front: false);
        expect(front.viewBox.width, greaterThan(0));
        expect(back.viewBox.width, greaterThan(0));

        final mapped = <MuscleId>{
          for (final r in [...front.regions, ...back.regions])
            if (r.muscleId != null) r.muscleId!,
        };
        expect(mapped, MuscleId.values.toSet());
      }
    });
  });

  group('Milestone 1 Shell & Navigation', () {
    testWidgets('Navigates the four tabs and returns from quick actions and start', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      AppBindings.initPermanent(prefs, api: testApi());
      await tester.pumpWidget(const ReyncanaApp());
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsWidgets);
      expect(find.text('Body Weight'), findsOneWidget);
      await tester.tap(find.text('Progress').last);
      await tester.pumpAndSettle();
      expect(find.text('Active Min'), findsOneWidget);
      expect(find.byType(BodyMap), findsOneWidget);
      await tester.tap(find.text('Journal').last);
      await tester.pumpAndSettle();
      expect(find.text('+ Note'), findsOneWidget);
      await tester.tap(find.text('Log').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Log'));
      await tester.pumpAndSettle();
      expect(find.text('Start Empty Workout'), findsOneWidget);
      expect(find.text('Log Body Weight'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(Get.find<AuthController>().activeTabIndex.value, 1);
      await tester.tap(find.text('Start').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start without logging weight'));
      await tester.pumpAndSettle();
      expect(find.text('New Workout'), findsOneWidget);
    });

    testWidgets('Appearance sheet switches accent and body diagram', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      AppBindings.initPermanent(prefs, api: testApi());

      await tester.pumpWidget(const ReyncanaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Appearance & Preferences'), findsOneWidget);
      await tester.ensureVisible(find.text('Female'));
      await tester.tap(find.text('Female'));
      await tester.pumpAndSettle();
      expect(Get.find<ThemeController>().bodyDiagram.value, 'female');
    });

    testWidgets(
      'BodyMap adapts to narrow <300 dp container with Front/Back toggle',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: reyncanaTheme(Brightness.dark),
            home: const Scaffold(
              body: SizedBox(
                width: 260,
                child: BodyMap(mode: BodyMapMode.progress),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Front'), findsWidgets);
        expect(find.text('Back'), findsOneWidget);
        await tester.tap(find.text('Back').last);
        await tester.pumpAndSettle();
        expect(find.text('Back'), findsWidgets);
      },
    );
  });
}
