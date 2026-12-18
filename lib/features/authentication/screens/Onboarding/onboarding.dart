import 'package:cartify/features/authentication/controllers/onboarding/onboarding_controller.dart';
import 'package:cartify/features/authentication/screens/Onboarding/widget/onboarding_dot_navigation.dart';
import 'package:cartify/features/authentication/screens/Onboarding/widget/onboarding_next_button.dart';
import 'package:cartify/features/authentication/screens/Onboarding/widget/onboarding_page.dart';
import 'package:cartify/features/authentication/screens/Onboarding/widget/onboarding_skip.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnBoardingController());
    final configController = AppConfigController.orRegister;

    return Scaffold(
      body: Stack(
        children: [
          Obx(() {
            final slides = configController.config.value.onboardingSlides;
            return PageView(
              controller: controller.pageController,
              onPageChanged: controller.updatePageIndicator,
              children: slides
                  .map(
                    (slide) => OnBoardingPage(
                      image: slide.imageUrl,
                      title: slide.title,
                      subTitle: slide.subtitle,
                    ),
                  )
                  .toList(growable: false),
            );
          }),
          const OnBoardingSkip(),
          const OnBoardingDotNavigation(),
          const OnBoardingNextButton(),
        ],
      ),
    );
  }
}
