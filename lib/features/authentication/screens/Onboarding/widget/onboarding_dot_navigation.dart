import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/authentication/controllers/onboarding/onboarding_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/device/device_utility.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnBoardingDotNavigation extends StatelessWidget {
  const OnBoardingDotNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OnBoardingController.instance;
    final dark = THelperFunction.isDarkMode(context);
    return Positioned(
      bottom: TDeviceUtils.getBottomNavigationBarHeight() + 25,
      left: TSizes.defaultSpace,
      child: SmoothPageIndicator(
        count: 3,
        controller: controller.pageController,
        onDotClicked: controller.dotNavigationClick,
        effect: ExpandingDotsEffect(
          activeDotColor: dark ? AppColors.primaryLight : AppColors.primary,
          dotColor: dark ? AppColors.darkBorder : AppColors.border,
          dotHeight: 6,
        ),
      ),
    );
  }
}
