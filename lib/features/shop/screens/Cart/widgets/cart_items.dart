import 'package:cartify/common_widget/widgets/image_text_widgets/product_price_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/add_remove_button.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_item.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TCartItems extends StatelessWidget {
  const TCartItems({
    super.key,
    this.showAddRemoveButtons = true,
  });

  final bool showAddRemoveButtons;

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;
    final cfg = AppConfigController.orRegister.config.value;

    return Obx(() {
      if (cartController.cartItems.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwSections),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Iconsax.shopping_bag,
                  size: 64,
                  color: AppColors.hint,
                ),
                const SizedBox(height: TSizes.spaceBtwItems),
                Text(
                  cfg.emptyCartTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: TSizes.xs),
                Text(
                  cfg.emptyCartSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }

      if (!showAddRemoveButtons) {
        // Non-scrollable compact checkout summary (typically 1-5 items inside parent scroll)
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < cartController.cartItems.length; i++) ...[
              if (i > 0) const SizedBox(height: TSizes.spaceBtwSections),
              TCartItem(cartItem: cartController.cartItems[i]),
            ],
          ],
        );
      }

      return ListView.separated(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        separatorBuilder: (_, _) =>
            const SizedBox(height: TSizes.spaceBtwSections),
        itemCount: cartController.cartItems.length,
        itemBuilder: (_, index) {
          final item = cartController.cartItems[index];
          return RepaintBoundary(
            child: Column(
              children: [
                TCartItem(cartItem: item),
                const SizedBox(height: TSizes.spaceBtwItems),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 70),
                        TProductQualityWithAddRemoveButton(
                          quantity: item.quantity,
                          onAdd: () =>
                              cartController.updateItemQuantity(index, 1),
                          onRemove: () =>
                              cartController.updateItemQuantity(index, -1),
                        ),
                      ],
                    ),
                    TProductPriceText(
                      price: item.totalPrice.toStringAsFixed(0),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
