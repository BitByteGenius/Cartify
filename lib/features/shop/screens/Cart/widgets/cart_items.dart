import 'package:cartify/common_widget/widgets/image_text_widgets/product_price_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/add_remove_button.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_item.dart';
import 'package:cartify/core/theme/app_colors.dart';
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
                  'Your cart is empty',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: TSizes.xs),
                Text(
                  'Browse daily essentials and add items to get started.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: showAddRemoveButtons
            ? const AlwaysScrollableScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        separatorBuilder: (_, _) =>
            const SizedBox(height: TSizes.spaceBtwSections),
        itemCount: cartController.cartItems.length,
        itemBuilder: (_, index) {
          final item = cartController.cartItems[index];
          return Column(
            children: [
              //----cart items---
              TCartItem(cartItem: item),
              if (showAddRemoveButtons)
                const SizedBox(height: TSizes.spaceBtwItems),

              //----Add Remove Buttons with total price----
              if (showAddRemoveButtons)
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
          );
        },
      );
    });
  }
}
