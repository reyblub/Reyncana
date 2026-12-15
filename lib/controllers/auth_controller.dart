import 'dart:async';

import 'package:get/get.dart';

import '../app/routes.dart';
import '../core/errors/api_exception.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/profile_repository.dart';

/// Permanent session & identity controller following Architecture.md §5.4.
class AuthController extends GetxController {
  AuthController({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  }) : _authRepo = authRepository,
       _profileRepo = profileRepository;

  final AuthRepository _authRepo;
  final ProfileRepository _profileRepo;

  final RxBool loading = false.obs;
  final RxBool busy = false.obs;
  final RxnString failure = RxnString();
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  final Rxn<UserProfile> profile = Rxn<UserProfile>();
  final RxnString uid = RxnString();
  final RxString displayName = ''.obs;
  final RxString email = ''.obs;
  final RxBool emailVerified = false.obs;
  final RxString calendarTimeZone = 'Asia/Jakarta'.obs;
  final RxInt streakDays = 0.obs;
  final RxInt activeTabIndex = 0.obs;
  final RxInt resendCooldownSec = 0.obs;

  Timer? _cooldownTimer;
  StreamSubscription<UserProfile?>? _sessionSub;

  bool get isSignedIn => uid.value != null;
  bool get isVerified => isSignedIn && emailVerified.value;
  bool get isProviderConfigured => _authRepo.isConfigured;

  String get initials {
    final current = profile.value;
    if (current != null) return current.initials;
    final parts = displayName.value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'R';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  void onInit() {
    super.onInit();
    syncFromProvider();
    _sessionSub = _authRepo.watchSession().listen((user) {
      if (user == null) {
        _clearMemorySession();
      } else {
        _applyUser(user);
      }
    });
  }

  void syncFromProvider() {
    final current = _authRepo.currentUser;
    if (current == null) {
      _clearMemorySession();
    } else {
      _applyUser(current);
    }
  }

  void clearErrors() {
    failure.value = null;
    fieldErrors.clear();
  }

  Future<bool> signIn({
    required String emailInput,
    required String password,
  }) async {
    if (loading.value) return false;
    loading.value = true;
    clearErrors();
    try {
      final user = await _authRepo.signIn(
        email: emailInput.trim(),
        password: password,
      );
      _applyUser(user);
      Get.offAllNamed<void>(user.emailVerified ? Routes.today : Routes.verify);
      return true;
    } on ApiException catch (e) {
      _setException(e);
      return false;
    } catch (_) {
      failure.value = 'Sign-in failed. Try again.';
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> signUp({
    required String displayNameInput,
    required String emailInput,
    required String password,
  }) async {
    if (loading.value) return false;
    loading.value = true;
    clearErrors();
    try {
      final user = await _authRepo.signUp(
        displayName: displayNameInput.trim(),
        email: emailInput.trim(),
        password: password,
      );
      _applyUser(user);
      _startResendCooldown(60);
      Get.offAllNamed<void>(user.emailVerified ? Routes.today : Routes.verify);
      return true;
    } on ApiException catch (e) {
      _setException(e);
      return false;
    } catch (_) {
      failure.value = 'Could not create the account. Try again.';
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> checkVerification() async {
    if (loading.value) return false;
    loading.value = true;
    clearErrors();
    try {
      final refreshed = await _authRepo.reloadUser(forceTokenRefresh: true);
      if (refreshed == null) {
        _clearMemorySession();
        Get.offAllNamed<void>(Routes.login);
        return false;
      }
      _applyUser(refreshed);
      if (!refreshed.emailVerified) {
        failure.value = 'Verify your email to continue.';
        return false;
      }
      Get.offAllNamed<void>(Routes.today);
      return true;
    } on ApiException catch (e) {
      _setException(e);
      return false;
    } catch (_) {
      failure.value = 'Could not check verification status. Try again.';
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> resendVerification() async {
    if (busy.value || resendCooldownSec.value > 0) return false;
    busy.value = true;
    clearErrors();
    try {
      await _authRepo.sendEmailVerification();
      _startResendCooldown(60);
      return true;
    } on ApiException catch (e) {
      _setException(e);
      if (e.retryAfterSec != null) {
        _startResendCooldown(e.retryAfterSec!);
      }
      return false;
    } catch (_) {
      failure.value = 'Could not resend the verification link.';
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<bool> sendPasswordReset(String emailInput) async {
    if (loading.value) return false;
    loading.value = true;
    clearErrors();
    try {
      await _authRepo.sendPasswordResetEmail(emailInput.trim());
      return true;
    } on ApiException catch (e) {
      _setException(e);
      return false;
    } catch (_) {
      failure.value = 'Could not send the reset email. Try again.';
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> updateDisplayName(String newName) async {
    if (busy.value) return false;
    busy.value = true;
    clearErrors();
    try {
      final updated = await _authRepo.updateDisplayName(newName.trim());
      final saved = _profileRepo
          .loadOrInitialize(updated)
          .copyWith(displayName: updated.displayName);
      await _profileRepo.saveLocal(saved);
      profile.value = saved;
      displayName.value = saved.displayName;
      return true;
    } on ApiException catch (e) {
      _setException(e);
      return false;
    } catch (_) {
      failure.value = 'Could not update your display name.';
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<String?> getIdToken({bool forceRefresh = false}) =>
      _authRepo.getIdToken(forceRefresh: forceRefresh);

  /// Signs out, wipes user data from memory (R02), and returns to LoginPage.
  Future<void> signOut() async {
    if (busy.value) return;
    busy.value = true;
    clearErrors();
    _cooldownTimer?.cancel();
    resendCooldownSec.value = 0;
    try {
      await _authRepo.signOut();
    } finally {
      _clearMemorySession();
      busy.value = false;
      Get.offAllNamed<void>(Routes.login);
    }
  }

  void _applyUser(UserProfile user) {
    final previousUid = uid.value;
    if (previousUid != null && previousUid != user.uid) {
      _clearMemorySession();
    }
    final resolved = user.emailVerified
        ? _profileRepo.loadOrInitialize(user)
        : user;
    profile.value = resolved;
    uid.value = resolved.uid;
    displayName.value = resolved.displayName;
    email.value = resolved.email;
    emailVerified.value = resolved.emailVerified;
    calendarTimeZone.value = resolved.calendarTimeZone;
  }

  void _clearMemorySession() {
    profile.value = null;
    uid.value = null;
    displayName.value = '';
    email.value = '';
    emailVerified.value = false;
    calendarTimeZone.value = 'Asia/Jakarta';
    streakDays.value = 0;
    activeTabIndex.value = 0;
  }

  void _startResendCooldown(int seconds) {
    _cooldownTimer?.cancel();
    resendCooldownSec.value = seconds;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldownSec.value <= 1) {
        resendCooldownSec.value = 0;
        timer.cancel();
      } else {
        resendCooldownSec.value -= 1;
      }
    });
  }

  void _setException(ApiException e) {
    failure.value = e.message;
    fieldErrors.assignAll(e.fields);
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    unawaited(_sessionSub?.cancel());
    super.onClose();
  }
}
