import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/authentication/screens/password_configuration/reset_password.dart';
import 'package:cartify/utils/popups/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  final email = TextEditingController();

  final GlobalKey<FormState> forgetPasswordFormKey =
      GlobalKey<FormState>();

  /// Send Reset Password Email
  Future<void> sendPasswordResetEmail() async {
    try {
      TFullScreenLoader.openLoadingDialog(
        "Processing your request...",
      );

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      if (!forgetPasswordFormKey.currentState!.validate()) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepo.instance.forgotPassword(
        email.text.trim(),
      );

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Email Sent",
        message: "Password reset link has been sent.",
      );

      Get.to(
        () => ResetPasswordScreen(
          email: email.text.trim(),
        ),
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Error",
        message: e.toString(),
      );
    }
  }

  /// Resend Reset Password Email
  Future<void> resendPasswordResetEmail(
    String email,
  ) async {
    try {
      TFullScreenLoader.openLoadingDialog(
        "Sending email...",
      );

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepo.instance.forgotPassword(
        email,
      );

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Email Sent",
        message: "Password reset email sent successfully.",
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