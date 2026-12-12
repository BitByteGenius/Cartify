import 'package:cartify/common_widget/widgets/animations/wavy_success_badge.dart';
import 'package:cartify/common_widget/widgets/icons/t_circular_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TBottonAddToCart extends StatelessWidget {
  const TBottonAddToCart({super.key, this.product});

  final ProductModel? product;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TSizes.defaultSpace,
        vertical: TSizes.defaultSpace / 2,
      ),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: dark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(TSizes.cardRadiusLg),
          topRight: Radius.circular(TSizes.cardRadiusLg),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(
            () => Row(
              children: [
                TCircularIcon(
                  icon: Iconsax.minus,
                  backgroundColor: dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  width: 40,
                  height: 40,
                  color: dark ? AppColors.darkHeading : AppColors.heading,
                  onPressed: cartController.decrementDraftQuantity,
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                Text(
                  cartController.productQuantityInCart.value.toString(),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                TCircularIcon(
                  icon: Iconsax.add,
                  backgroundColor: AppColors.primary,
                  width: 40,
                  height: 40,
                  color: AppColors.onPrimary,
                  onPressed: cartController.incrementDraftQuantity,
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: product == null
                ? null
                : () {
                    cartController.addToCart(product!, showToast: false);
                    cartController.resetDraftQuantity();
                    WavyAddToCartSuccessOverlay.show(
                      context,
                      productTitle: product!.title,
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: TSizes.lg,
                vertical: TSizes.md,
              ),
            ),
            child: const Text('Add to cart'),
          ),
        ],
      ),
    );
  }
}
