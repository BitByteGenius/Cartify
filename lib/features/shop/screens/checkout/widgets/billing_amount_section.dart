import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TBillingAmountSection extends StatelessWidget {
  const TBillingAmountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;
    final checkoutController = Get.isRegistered<CheckoutController>()
        ? CheckoutController.instance
        : Get.put(CheckoutController());

    return Obx(() {
      final subtotal = cartController.totalCartPrice;
      final discount = checkoutController.discountAmount(subtotal);
      final shippingFee = checkoutController.shippingFee(subtotal);
      final orderTotal = checkoutController.orderTotal(subtotal);

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '₹${subtotal.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwItems / 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery Fee',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                shippingFee == 0 ? 'Free' : '₹${shippingFee.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: shippingFee == 0 ? AppColors.success : null,
                    ),
              ),
            ],
          ),
          if (discount > 0) ...[
            const SizedBox(height: TSizes.spaceBtwItems / 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Coupon Discount',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  '-₹${discount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.success,
                      ),
                ),
              ],
            ),
          ],
          const SizedBox(height: TSizes.spaceBtwItems / 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Total',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                '₹${orderTotal.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwItems / 2),
        ],
      );
    });
  }
}
