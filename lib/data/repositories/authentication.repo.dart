import 'package:cartify/data/services/auth_api.dart';
import 'package:cartify/features/authentication/screens/Onboarding/onboarding.dart';
import 'package:cartify/features/authentication/screens/login/login.dart';
import 'package:cartify/features/authentication/screens/signup/verify_email.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthenticationRepo extends GetxController {
  static AuthenticationRepo get instance => Get.find();

  /// Local Storage
  final GetStorage _storage = GetStorage();

  /// API Service
  final AuthApi _authApi = AuthApi.instance;

  /// Returns JWT Token
  String? get token => _storage.read("TOKEN");

  /// Returns Current User
  Map<String, dynamic>? get currentUser {
    final user = _storage.read("USER");

    if (user == null) return null;

    return Map<String, dynamic>.from(user);
  }

  /// Check Login Status
  bool get isLoggedIn => token != null;

  @override
  void onReady() {
    FlutterNativeSplash.remove();
    screenRedirect();
    super.onReady();
  }

  /// ============================================================
  /// SCREEN REDIRECT
  ///
  /// Runs when app starts.
  ///
  /// 1. If JWT exists -> Home
  /// 2. Otherwise check onboarding
  /// 3. Show Login
  /// ============================================================
  Future<void> screenRedirect() async {
    if (isLoggedIn) {
      Get.offAll(() => const NavigationMenu());
      return;
    }

    _storage.writeIfNull("IsFirstTime", true);

    final firstTime = _storage.read("IsFirstTime") ?? true;

    if (firstTime) {
      _storage.write("IsFirstTime", false);
      Get.offAll(() => const OnboardingScreen());
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  /// ============================================================
  /// LOGIN
  ///
  /// Calls backend:
  ///
  /// POST /auth/login
  ///
  /// Backend returns:
  /// - JWT
  /// - User
  ///
  /// AuthApi stores them automatically.
  /// ============================================================
  Future<Map<String, dynamic>> loginWithEmailAndPassword({
  required String email,
  required String password,
}) async {
  try {
    final response = await _authApi.login(
      email: email.trim(),
      password: password.trim(),
    );

    await fetchProfile();

    Get.offAll(() => const NavigationMenu());

    return Map<String, dynamic>.from(response.data);
  } catch (e) {
    rethrow;
  }
}

  /// ============================================================
  /// REGISTER
  ///
  /// Creates a new user.
  ///
  /// Backend sends verification email.
  /// ============================================================
  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    try {
      await _authApi.register(
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email.trim(),
        password: password.trim(),
        phoneNumber: phoneNumber,
      );

      Get.to(
        () => VerifyEmailScreen(
          email: email,
        ),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// SEND VERIFICATION EMAIL AGAIN
  ///
  /// POST /auth/resend-verification
  /// ============================================================
  Future<void> resendVerificationEmail(
    String email,
  ) async {
    try {
      await _authApi.resendVerification(
        email: email,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// VERIFY EMAIL
  ///
  /// GET /auth/verify-email?token=
  ///
  /// Normally called from deep-link.
  /// ============================================================
  Future<void> verifyEmail(
    String token,
  ) async {
    try {
      await _authApi.verifyEmail(
        token: token,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// FORGOT PASSWORD
  ///
  /// Backend emails reset link.
  /// ============================================================
  Future<void> forgotPassword(
    String email,
  ) async {
    try {
      await _authApi.forgotPassword(
        email: email,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// RESET PASSWORD
  ///
  /// PATCH /auth/reset-password/:token
  /// ============================================================
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    try {
      await _authApi.resetPassword(
        token: token,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// GET PROFILE
  ///
  /// Reads latest user from backend and updates local storage.
  /// ============================================================
  // Future<Map<String, dynamic>> fetchProfile() async {
  //   try {
  //     final response = await _authApi.getProfile();

  //     final user = Map<String, dynamic>.from(response.data["user"]);

  //     _storage.write("USER", user);

  //     return user;
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  Future<Map<String, dynamic>> fetchProfile() async {
  try {
    final response = await _authApi.getProfile();

    final user = Map<String, dynamic>.from(
      response.data["data"],
    );

    _storage.write("USER", user);

    return user;
  } catch (e) {
    rethrow;
  }
}

  /// ============================================================
  /// LOGOUT
  ///
  /// Clears local storage.
  ///
  /// JWT becomes unavailable.
  /// ============================================================
  Future<void> logout() async {
    try {
      await _authApi.logout();

      Get.offAll(() => const LoginScreen());
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// DELETE ACCOUNT
  ///
  /// Call your backend endpoint:
  ///
  /// DELETE /users/me
  ///
  /// (Implement later)
  /// ============================================================
  Future<void> deleteAccount() async {
    try {
      // TODO:
      // await UserApi.instance.deleteAccount();

      await logout();
    } catch (e) {
      rethrow;
    }
  }

  /// ============================================================
  /// REAUTHENTICATE
  ///
  /// Firebase required re-authentication before deleting
  /// an account.
  ///
  /// JWT authentication does not require this method.
  ///
  /// Keep empty unless your backend introduces it.
  /// ============================================================
  Future<void> reAuthenticateWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return;
  }
}