import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../data/providers/auth_provider.dart';
import '../reyncana_controller.dart';
import '../data/reyncana_api.dart';
import '../core/constants/api_config.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/profile_repository.dart';

/// Registers permanent app-lifetime controllers before the first frame.
abstract final class AppBindings {
  static void initPermanent(
    SharedPreferences preferences, {
    AuthProvider? authProvider,
    ReyncanaApi? api,
  }) {
    if (!Get.isRegistered<ThemeController>()) {
      Get.put(ThemeController(preferences), permanent: true);
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.put(
        AuthRepository(authProvider ?? FirebaseAuthProvider()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ProfileRepository>()) {
      Get.put(ProfileRepository(preferences), permanent: true);
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.put(
        AuthController(
          authRepository: Get.find<AuthRepository>(),
          profileRepository: Get.find<ProfileRepository>(),
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ReyncanaController>()) {
      final auth = Get.find<AuthController>();
      Get.put(
        ReyncanaController(
          api ??
              ReyncanaApi(
                token: () async =>
                    ApiConfig.useFirebase ? await auth.getIdToken() : null,
              ),
          auth,
          Get.find<ThemeController>(),
          preferences,
        ),
        permanent: true,
      );
    }
  }
}
