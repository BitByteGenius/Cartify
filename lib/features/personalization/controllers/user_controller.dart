import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/user_repo.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:cartify/features/authentication/screens/login/login.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/popups/full_screen_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final profileLoading = false.obs;
  final imageUploading = false.obs;
  final hidePassword = false.obs;

  Rx<UserModel> user = UserModel.empty().obs;

  final verifyEmail = TextEditingController();
  final verifyPassword = TextEditingController();

  final userRepository = Get.put(UserRepo());

  final GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    fetchUserRecord();
  }

  /// Fetch Logged-in User (skipped in guest mode)
  Future<void> fetchUserRecord() async {
    if (!AuthenticationRepo.instance.isLoggedIn) {
      user(UserModel.empty());
      profileLoading.value = false;
      return;
    }

    try {
      profileLoading.value = true;

      final userData = await userRepository.fetchUserDetails();

      user(userData);
    } catch (e) {
      user(UserModel.empty());
      TLoaders.errorSnackBar(
        title: "Error",
        message: e.toString(),
      );
    } finally {
      profileLoading.value = false;
    }
  }

  /// Delete Confirmation
  void deleteAccountWarningPopup() {
    Get.defaultDialog(
      title: "Delete Account",
      middleText:
          "Are you sure you want to delete your account permanently?",
      contentPadding: const EdgeInsets.all(TSizes.md),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.onPrimary,
        ),
        onPressed: () => deleteUserAccount(),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: TSizes.lg),
          child: Text("Delete"),
        ),
      ),
      cancel: OutlinedButton(
        onPressed: () => Get.back(),
        child: const Text("Cancel"),
      ),
    );
  }

  /// Delete Account
  Future<void> deleteUserAccount() async {
    try {
      TFullScreenLoader.openLoadingDialog("Deleting account...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await userRepository.removeUserRecord();

      await AuthenticationRepo.instance.logout();

      TFullScreenLoader.stopLoading();

      Get.offAll(() => const LoginScreen());

      TLoaders.successSnackBar(
        title: "Success",
        message: "Account deleted successfully.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }

  /// Optional Password Confirmation before Delete
  Future<void> reAuthenticateEmailAndPasswordUser() async {
    try {
      TFullScreenLoader.openLoadingDialog("Processing...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      if (!reAuthFormKey.currentState!.validate()) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepo.instance
          .reAuthenticateWithEmailAndPassword(
        email: verifyEmail.text.trim(),
        password: verifyPassword.text.trim(),
      );

      await deleteUserAccount();
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }

  /// Upload Profile Picture
  Future<void> uploadUserProfilePicture() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxHeight: 512,
        maxWidth: 512,
      );

      if (image == null) return;

      imageUploading.value = true;

      final imageUrl =
          await userRepository.uploadImage(image);

      await userRepository.updateSingleField({
        "profilePicture": imageUrl,
      });

      user.update((value) {
        value?.profilePicture = imageUrl;
      });

      TLoaders.successSnackBar(
        title: "Congratulations",
        message: "Profile image updated successfully.",
      );
    } catch (e) {
      TLoaders.errorSnackBar(
        title: "Error",
        message: e.toString(),
      );
    } finally {
      imageUploading.value = false;
    }
  }
}