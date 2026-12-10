import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TCartCounterIcon extends StatelessWidget {
  const TCartCounterIcon({
    super.key,
    required this.onPressed,
    this.iconColor,
    this.counterBgColor,
    this.counterTextColor,
  });

  final VoidCallback onPressed;
  final Color? iconColor;
  final Color? counterBgColor;
  final Color? counterTextColor;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    return Stack(
      children: [
        IconButton(
          onPressed: () => Get.to(() => const CartScreen()),
          icon: Icon(
            Iconsax.shopping_bag,
            color: iconColor ?? (dark ? AppColors.darkHeading : AppColors.heading),
          ),
        ),
        Positioned(
          right: 4,
          top: 4,
          child: Obx(() {
            final count = cartController.totalCartItems;
            if (count <= 0) return const SizedBox.shrink();
            return Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: counterBgColor ?? AppColors.secondary,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: Text(
                  count > 99 ? '99+' : count.toString(),
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: counterTextColor ?? AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
