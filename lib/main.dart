// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bindings.dart';
import 'data/static/exercises.dart';
import 'app/routes.dart';
import 'core/constants/api_config.dart';
import 'data/providers/auth_provider.dart';
import 'controllers/theme_controller.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadExercises();
  if (ApiConfig.useFirebase) await FirebaseBootstrap.initialize();
  final preferences = await SharedPreferences.getInstance();
  AppBindings.initPermanent(preferences);
  runApp(const ReyncanaApp());
}

class ReyncanaApp extends StatelessWidget {
  const ReyncanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(() {
      final accent = themeController.accentKey.value;
      return GetMaterialApp(
        title: 'Reyncana',
        debugShowCheckedModeBanner: false,
        theme: reyncanaTheme(Brightness.light, accent: accent),
        darkTheme: reyncanaTheme(Brightness.dark, accent: accent),
        themeMode: themeController.themeMode.value,
        // ignore: deprecated_member_use
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en', 'US')],
        locale: const Locale('en', 'US'),
        initialRoute: Routes.today,
        getPages: AppPages.pages,
      );
    });
  }
}
