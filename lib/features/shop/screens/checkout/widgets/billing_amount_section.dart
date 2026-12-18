import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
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
    final cfg = AppConfigController.orRegister.config.value;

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
              Text(cfg.subtotalLabel, style: Theme.of(context).textTheme.bodyMedium),
              Text(
                cfg.formatPrice(subtotal),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwItems / 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cfg.deliveryFeeLabel,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                shippingFee == 0 ? cfg.freeLabel : cfg.formatPrice(shippingFee),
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
                  cfg.couponDiscountLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  '-${cfg.formatPrice(discount)}',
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
                cfg.orderTotalLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                cfg.formatPrice(orderTotal),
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
