import '../../core/constants/api_config.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../controllers/auth_controller.dart';

/// Protects private routes: requires signed-in AND verified user (Architecture.md §5.4).
class AuthGuard extends GetMiddleware {
  AuthGuard({super.priority});

  @override
  RouteSettings? redirect(String? route) {
    if (!ApiConfig.useFirebase || !Get.isRegistered<AuthController>()) {
      return null;
    }
    final auth = Get.find<AuthController>();
    if (!auth.isSignedIn) {
      return const RouteSettings(name: Routes.login);
    }
    if (!auth.emailVerified.value) {
      return const RouteSettings(name: Routes.verify);
    }
    return null;
  }
}

/// Redirects already-authenticated users away from Login / Register / ForgotPassword.
class GuestOnlyGuard extends GetMiddleware {
  GuestOnlyGuard({super.priority});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    if (!auth.isSignedIn) return null;
    return RouteSettings(
      name: auth.emailVerified.value ? Routes.today : Routes.verify,
    );
  }
}

/// Keeps unverified users on `/verify` and forwards verified/logged-out users properly.
class VerifyGuard extends GetMiddleware {
  VerifyGuard({super.priority});

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthController>()) return null;
    final auth = Get.find<AuthController>();
    if (!auth.isSignedIn) {
      return const RouteSettings(name: Routes.login);
    }
    if (auth.emailVerified.value) {
      return const RouteSettings(name: Routes.today);
    }
    return null;
  }
}
