// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../reyncana_controller.dart';
import '../core/utils/date_utils.dart';
import '../data/records.dart';
import '../data/extra_record.dart';
import '../ui/workout_editor.dart';
import '../ui/journal_editor.dart';
import '../ui/activity.dart';
import '../ui/auth/login_page.dart';
import '../ui/auth/register_page.dart';
import '../ui/auth/profile_page.dart';
import '../ui/auth/verify_page.dart';
import '../ui/auth/forgot_password_page.dart';
import '../ui/shell/app_shell.dart';
import '../ui/training/catalog.dart';
import '../ui/training/extra_page.dart';
import 'middleware/auth_guard.dart';

abstract final class Routes {
  static const today = '/today',
      log = '/log',
      progress = '/progress',
      journal = '/journal',
      login = '/login',
      register = '/register',
      verify = '/verify',
      forgotPassword = '/forgot-password',
      profile = '/profile',
      catalog = '/catalog',
      guide = '/guide/:key',
      workoutEditor = '/workout/edit',
      runEditor = '/run/edit',
      walkEditor = '/walk/edit',
      journalEditor = '/journal/edit',
      planEditor = '/plan/edit',
      stepsEditor = '/steps/edit',
      detail = '/record';
}

abstract final class AppPages {
  static Map get args => Get.arguments is Map ? Get.arguments as Map : const {};
  static String get day => args['date'] ?? AppDateUtils.todayKey();
  static ReyncanaController get store => Get.find<ReyncanaController>();
  static GetPage<dynamic> page(String path, Widget Function() build) =>
      GetPage(name: path, page: build, middlewares: [AuthGuard()]);
  static final pages = <GetPage<dynamic>>[
    for (final (i, r) in [
      Routes.today,
      Routes.log,
      Routes.progress,
      Routes.journal,
    ].indexed)
      page(r, () => AppShell(initialTab: i)),
    GetPage(
      name: Routes.login,
      page: () => const LoginPage(),
      middlewares: [GuestOnlyGuard()],
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterPage(),
      middlewares: [GuestOnlyGuard()],
    ),
    GetPage(
      name: Routes.verify,
      page: () => const VerifyPage(),
      middlewares: [VerifyGuard()],
    ),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordPage(),
      middlewares: [GuestOnlyGuard()],
    ),
    page(Routes.profile, () => const ProfilePage()),
    page(Routes.catalog, () => CatalogPage(day: day)),
    page(Routes.guide, () => GuidePage(Get.parameters['key'] ?? 'Push', day)),
    page(
      Routes.workoutEditor,
      () => WorkoutEditor(
        controller: store,
        date: DateTime.parse(day),
        guide: args['guide'],
        exercise: args['exercise'],
        plannedIds: args['plannedIds'],
        planTitle: args['planTitle'],
        session: args['record'],
      ),
    ),
    page(
      Routes.journalEditor,
      () => JournalEditor(
        controller: store,
        date: DateTime.parse(day),
        entry: args['record'],
      ),
    ),
    for (final (k, r) in [
      (ExtraKind.run, Routes.runEditor),
      (ExtraKind.walk, Routes.walkEditor),
      (ExtraKind.plan, Routes.planEditor),
      (ExtraKind.steps, Routes.stepsEditor),
    ])
      page(
        r,
        () => ExtraEditor(k, day, record: args['record'], guide: args['guide']),
      ),
    page(Routes.detail, () {
      final r = Get.arguments;
      if (r is WorkoutSession) {
        return WorkoutDetails(controller: store, id: r.id!);
      }
      if (r is JournalEntry) {
        return JournalDetails(controller: store, id: r.id!);
      }
      return ExtraDetail(r as ExtraRecord);
    }),
  ];
}
