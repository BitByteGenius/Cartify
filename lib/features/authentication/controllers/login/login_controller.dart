import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/utils/popups/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find();

  final rememberMe = false.obs;
  final hidePassword = true.obs;

  final localStorage = GetStorage();

  final email = TextEditingController();
  final password = TextEditingController();

  final loginFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();

    email.text = localStorage.read("REMEMBER_ME_EMAIL") ?? "";
    password.text = localStorage.read("REMEMBER_ME_PASSWORD") ?? "";

    rememberMe.value = email.text.isNotEmpty;
  }

  /// Login with Email & Password
  Future<void> signInWithEmailAndPassword() async {
  try {
    final isConnected = await NetworkManager.instance.isConnected();

    if (!isConnected) return;

    if (!loginFormKey.currentState!.validate()) return;

    TFullScreenLoader.openLoadingDialog("Logging you in...");

    if (rememberMe.value) {
      localStorage.write("REMEMBER_ME_EMAIL", email.text.trim());
      localStorage.write("REMEMBER_ME_PASSWORD", password.text.trim());
    } else {
      localStorage.remove("REMEMBER_ME_EMAIL");
      localStorage.remove("REMEMBER_ME_PASSWORD");
    }

    await AuthenticationRepo.instance.loginWithEmailAndPassword(
      email: email.text.trim(),
      password: password.text.trim(),
    );

    TFullScreenLoader.stopLoading();
  } catch (e) {
    TFullScreenLoader.stopLoading();

    TLoaders.errorSnackBar(
      title: "Login Failed",
      message: e.toString(),
    );
  }
}

  /// Google Sign In
  Future<void> signInWithGoogle() async {
    TLoaders.warningSnackBar(
      title: "Google Sign-In",
      message: "Google Sign-In is currently unavailable. Please login with email/password.",
    );
  }

  /// Forgot Password
  Future<void> sendPasswordResetEmail(
    String emailText,
  ) async {
    try {
      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) return;

      TFullScreenLoader.openLoadingDialog(
        "Sending reset link...",
      );

      await AuthenticationRepo.instance
          .forgotPassword(
        emailText.trim(),
      );

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Email Sent",
        message:
            "Password reset email sent successfully.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Error",
        message: e.toString(),
      );
    }
  }
}