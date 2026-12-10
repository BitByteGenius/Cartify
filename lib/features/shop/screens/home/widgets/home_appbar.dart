import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/utils/constants/text_string.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class THomeAppBar extends StatelessWidget {
  const THomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());
    return TAppBar(
      backgroundColor: Colors.transparent,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            TTexts.homeAppbarTitle,
            style: Theme.of(context).textTheme.labelMedium!.apply(
                  color: AppColors.onPrimary.withValues(alpha: 0.85),
                ),
          ),
          Obx(() {
            final authRepo = AuthenticationRepo.instance;
            final _ = authRepo.isGuest.value;
            if (controller.profileLoading.value) {
              return const TShimmerEffect(width: 80, height: 15);
            }
            final displayName =
                authRepo.isLoggedIn && controller.user.value.fullName.isNotEmpty
                    ? controller.user.value.fullName
                    : 'Guest Shopper';
            return Text(
              displayName,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .apply(color: AppColors.onPrimary),
            );
          }),
        ],
      ),
      action: [
        TCartCounterIcon(
          onPressed: () => Get.to(() => const CartScreen()),
          iconColor: AppColors.onPrimary,
        ),
      ],
    );
  }
}
