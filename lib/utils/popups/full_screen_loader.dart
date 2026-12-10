import 'package:cartify/common_widget/widgets/login_singup/loaders/animation_loader.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TFullScreenLoader {
  static void openLoadingDialog(
    String text,
  ) {
    showDialog(
      context: Get.overlayContext!,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: THelperFunction.isDarkMode(Get.context!)
              ? AppColors.darkBackground
              : AppColors.background,
          body: SafeArea(
            child: Center(
              child: TAnimationLoaderWidget(
                text: text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void stopLoading() {
    if (Get.overlayContext != null &&
        Navigator.of(Get.overlayContext!).canPop()) {
      Navigator.of(Get.overlayContext!).pop();
    }
  }
}