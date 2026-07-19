import 'dart:async';

import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/succes_screen/success_screen.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/services/auth_api.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/text_string.dart';
import 'package:get/get.dart';

class VerifyEmailController extends GetxController {
  static VerifyEmailController get instance => Get.find();

  final AuthApi _authApi = AuthApi.instance;

  Timer? _verificationTimer;
  Timer? _resendTimer;

  final canResendEmail = true.obs;
  final resendCountdown = 60.obs;

  @override
  void onInit() {
    super.onInit();

    // Registration already sends verification email.
    // Only start checking verification status.
    startVerificationChecker();
  }

  @override
  void onClose() {
    _verificationTimer?.cancel();
    _resendTimer?.cancel();
    super.onClose();
  }

  /// Resend Verification Email
  Future<void> sendEmailVerification() async {
    if (!canResendEmail.value) return;

    try {
      final email =
          AuthenticationRepo.instance.currentUser?["email"];

      if (email == null || email.isEmpty) {
        throw Exception("Email not found");
      }

      canResendEmail.value = false;
      resendCountdown.value = 60;

      await AuthenticationRepo.instance
          .resendVerificationEmail(email);

      TLoaders.successSnackBar(
        title: "Success",
        message: "Verification email has been sent.",
      );

      startCountdown();
    } catch (e) {
      canResendEmail.value = true;

      TLoaders.errorSnackBar(
        title: "Error",
        message: e.toString(),
      );
    }
  }

  /// Countdown for resend button
  void startCountdown() {
    _resendTimer?.cancel();

    _resendTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (resendCountdown.value <= 1) {
          timer.cancel();
          resendCountdown.value = 0;
          canResendEmail.value = true;
        } else {
          resendCountdown.value--;
        }
      },
    );
  }

  /// Start checking verification status
  void startVerificationChecker() {
    _verificationTimer?.cancel();

    _verificationTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => checkEmailVerificationStatus(),
    );
  }

  /// Ask backend whether email is verified
  Future<void> checkEmailVerificationStatus() async {
    try {
      final response = await _authApi.verificationStatus();

      final bool verified =
          response.data["verified"] == true;

      if (!verified) return;

      _verificationTimer?.cancel();

      TLoaders.successSnackBar(
        title: "Verified",
        message: "Email verified successfully.",
      );

      Get.offAll(
        () => SuccessScreen(
          image: TImage.successfulPaymentIcon,
          title: TTexts.yourAccountCreatedTitle,
          subTitle: TTexts.yourAccountCreatedSubTitle,
          onPressed: () =>
              AuthenticationRepo.instance.screenRedirect(),
        ),
      );
    } catch (_) {
      // Ignore while waiting for verification
    }
  }
}