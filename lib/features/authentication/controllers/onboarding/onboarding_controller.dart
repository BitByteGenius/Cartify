import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class OnBoardingController extends GetxController {
  static OnBoardingController get instance => Get.find();

  /// variables
  final PageController pageController = PageController();
  Rx<int> currentPageIndex = 0.obs;

  // Update Current Index when page Scroll
  void updatePageIndicator(int index) => currentPageIndex.value = index;

  // Jump to the specific dot selected page.
  void dotNavigationClick(int index) {
    currentPageIndex.value = index;
    pageController.jumpToPage(index);
  }

  // Update Current Index & jump to next Page
  void nextPage() {
    if (currentPageIndex.value == 2) {
      final storage = GetStorage();
       if (kDebugMode) {
      print('============GetStorage===============');
      print(storage.read('IsFirstTime'));
    }
      storage.write('IsFirstTime', false);
      Get.offAll(() => const OjiKartLoginScreen());
    } else {
      int page = currentPageIndex.value + 1;
      pageController.jumpToPage(page);
    }
  }

  // Update Current Index & jump to the last page
  void skipPage() {
    currentPageIndex.value = 2;
    pageController.jumpToPage(2);
  }
}
