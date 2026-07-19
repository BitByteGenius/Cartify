import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/authentication/screens/signup/verify_email.dart';
import 'package:cartify/utils/popups/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends GetxController {
  static SignupController get instance => Get.find();

  /// Checkbox
  final privacyPolicy = true.obs;

  /// Password Visibility
  final hidePassword = true.obs;

  /// Controllers
  final firstname = TextEditingController();
  final lastName = TextEditingController();
  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phoneNumber = TextEditingController();

  /// Form Key
  final signupFormKey = GlobalKey<FormState>();

  /// ===========================================================
  /// REGISTER USER
  ///
  /// This method:
  ///
  /// 1. Checks internet
  /// 2. Validates form
  /// 3. Checks privacy policy
  /// 4. Calls Backend API
  /// 5. Backend creates account
  /// 6. Backend sends verification email
  /// ===========================================================
  Future<void> signup() async {
    try {
      /// Loading
      TFullScreenLoader.openLoadingDialog(
        "Creating your account...",
      );

      /// Internet
      final connected =
          await NetworkManager.instance.isConnected();

      if (!connected) {
        TFullScreenLoader.stopLoading();

        TLoaders.errorSnackBar(
          title: "No Internet",
          message: "Please check your connection.",
        );

        return;
      }

      /// Form Validation
      if (!signupFormKey.currentState!.validate()) {
        TFullScreenLoader.stopLoading();
        return;
      }

      /// Privacy
      if (!privacyPolicy.value) {
        TFullScreenLoader.stopLoading();

        TLoaders.warningSnackBar(
          title: "Accept Privacy Policy",
          message:
              "Please accept Terms & Conditions.",
        );

        return;
      }

      /// Register API
      await AuthenticationRepo.instance.register(
        firstName: firstname.text.trim(),
        lastName: lastName.text.trim(),
        username: username.text.trim(),
        email: email.text.trim(),
        password: password.text.trim(),
        phoneNumber: phoneNumber.text.trim(),
      );

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Account Created",
        message:
            "Verification email has been sent.",
      );

      Get.to(
        () => VerifyEmailScreen(
          email: email.text.trim(),
        ),
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Registration Failed",
        message: e.toString(),
      );
    }
  }

  @override
  void onClose() {
    firstname.dispose();
    lastName.dispose();
    username.dispose();
    email.dispose();
    password.dispose();
    phoneNumber.dispose();

    super.onClose();
  }
}