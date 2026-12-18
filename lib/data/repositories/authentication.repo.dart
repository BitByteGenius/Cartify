import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/repositories/phone_auth_repository.dart';
import 'package:cartify/data/services/auth_api_service.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:cartify/utils/local_storage/storage_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Central authentication & session coordinator for OjiKart.
///
/// Switches cleanly between [MockAuthRepository] and [RemoteAuthRepository]
/// via [AppEnv.useMockApi].
class AuthenticationRepo extends GetxController {
  AuthenticationRepo({AuthRepository? phoneAuthRepository})
      : _phoneAuthRepo = phoneAuthRepository ??
            (AppEnv.useMockApi ? MockAuthRepository() : RemoteAuthRepository());

  static AuthenticationRepo get instance => Get.find();

  final GetStorage _storage = GetStorage();
  final TLocalStorage _localStorage = TLocalStorage();
  final AuthRepository _phoneAuthRepo;

  /// Tracks guest browsing state and any deferred checkout action.
  final RxBool isGuest = false.obs;
  VoidCallback? _pendingCheckoutAction;

  /// Returns active JWT access token.
  String? get token => _storage.read('TOKEN')?.toString();

  /// Returns persisted refresh token.
  String? get refreshToken => _storage.read('REFRESH_TOKEN')?.toString();

  /// Whether the current session was issued by [MockAuthRepository].
  bool get isMockSession =>
      _phoneAuthRepo is MockAuthRepository ||
      (token?.startsWith('ojk_mock_') ?? false);

  /// Returns current authenticated user map if present.
  Map<String, dynamic>? get currentUser {
    final user = _storage.read('USER');
    if (user == null) return null;
    return Map<String, dynamic>.from(user as Map);
  }

  /// Check Login Status
  bool get isLoggedIn => token != null && token!.isNotEmpty;

  @override
  void onReady() {
    FlutterNativeSplash.remove();
    screenRedirect();
    super.onReady();
  }

  /// Runs once when app starts:
  /// 1. If JWT exists -> Home Dashboard ([NavigationMenu])
  /// 2. Otherwise -> Unified Phone Auth ([OjiKartLoginScreen], with Skip option)
  Future<void> screenRedirect() async {
    if (isLoggedIn) {
      isGuest.value = false;
      Get.offAll(() => const NavigationMenu());
      return;
    }

    _storage.writeIfNull('IsFirstTime', false);
    Get.offAll(() => const OjiKartLoginScreen());
  }

  /// Allows users to skip login and browse/add to cart as a guest.
  void continueAsGuest() {
    isGuest.value = true;
    _pendingCheckoutAction = null;
    Get.offAll(() => const NavigationMenu());
  }

  /// Requires authentication only when proceeding to checkout/payment.
  void requireAuthForCheckout(VoidCallback onAuthenticated) {
    if (isLoggedIn) {
      onAuthenticated();
      return;
    }

    _pendingCheckoutAction = onAuthenticated;
    Get.to(() => const OjiKartLoginScreen(isCheckoutGate: true));
  }

  /// Sends a 6-digit SMS OTP to an Indian mobile number (`+91`).
  Future<SendOtpResult> sendPhoneOtp({required String phoneNumber}) {
    return _phoneAuthRepo.sendOtp(phoneNumber: phoneNumber);
  }

  /// Verifies the submitted OTP, persists session tokens + user, and routes to Home.
  Future<AuthSessionResult> verifyPhoneOtpAndSignIn({
    required String phoneNumber,
    required String otp,
  }) async {
    final result = await _phoneAuthRepo.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
    );

    await _persistSession(result);
    isGuest.value = false;

    if (Get.isRegistered<UserController>()) {
      UserController.instance.user(result.user);
      if (!isMockSession) {
        await UserController.instance.fetchUserRecord();
      }
    }
    if (Get.isRegistered<AddressController>() && !isMockSession) {
      await AddressController.instance.fetchAddresses();
    }

    final pendingAction = _pendingCheckoutAction;
    _pendingCheckoutAction = null;

    Get.offAll(() => const NavigationMenu());
    if (pendingAction != null) {
      pendingAction();
    }

    return result;
  }

  Future<void> _persistSession(AuthSessionResult session) async {
    final userJson = session.user.toJson();
    await _storage.write('TOKEN', session.accessToken);
    if (session.refreshToken.isNotEmpty) {
      await _storage.write('REFRESH_TOKEN', session.refreshToken);
    }
    await _storage.write('USER', userJson);
    await _localStorage.saveToken(session.accessToken);
    await _localStorage.setLoggedIn(true);
    await THiveStorage.saveUserProfile(userJson);
  }

  /// Reads latest user from backend and updates local storage.
  Future<Map<String, dynamic>> fetchProfile() async {
    if (isMockSession && currentUser != null) {
      return currentUser!;
    }
    final response = await AuthApiService.instance.getProfile();
    final raw = response.data;
    final user = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map
            ? Map<String, dynamic>.from(raw)
            : <String, dynamic>{});
    await _storage.write('USER', user);
    await THiveStorage.saveUserProfile(user);
    return user;
  }

  /// Clears tokens & user session and redirects to [OjiKartLoginScreen].
  Future<void> logout() async {
    try {
      await _phoneAuthRepo.logout();
    } finally {
      await _storage.remove('TOKEN');
      await _storage.remove('REFRESH_TOKEN');
      await _storage.remove('USER');
      await _localStorage.removeToken();
      await _localStorage.setLoggedIn(false);
      await THiveStorage.clearUserProfile();
      isGuest.value = false;
      _pendingCheckoutAction = null;
      Get.offAll(() => const OjiKartLoginScreen());
    }
  }

  /// Deletes account session and redirects to phone login.
  Future<void> deleteAccount() async {
    await logout();
  }
}
