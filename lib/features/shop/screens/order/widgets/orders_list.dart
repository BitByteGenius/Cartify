import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/order_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class TOrderListItems extends StatelessWidget {
  const TOrderListItems({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final orderController = Get.isRegistered<OrderController>()
        ? OrderController.instance
        : Get.put(OrderController());
    final cfg = AppConfigController.orRegister.config.value;
    final dateFmt = DateFormat('dd MMM yyyy');

    return Obx(() {
      if (orderController.isLoading.value && orderController.orders.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (orderController.hasError.value && orderController.orders.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  orderController.errorMessage.value.isNotEmpty
                      ? orderController.errorMessage.value
                      : cfg.errorGenericSubtitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: TSizes.sm),
                ElevatedButton(
                  onPressed: orderController.fetchOrders,
                  child: Text(cfg.retryLabel),
                ),
              ],
            ),
          ),
        );
      }

      if (orderController.orders.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwSections),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Iconsax.box, size: 56, color: AppColors.hint),
                const SizedBox(height: TSizes.sm),
                Text(
                  cfg.emptyOrdersTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: TSizes.xs),
                Text(
                  cfg.emptyOrdersSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }

      return ListView.separated(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: orderController.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: TSizes.spaceBtwItems),
        itemBuilder: (_, index) {
          final order = orderController.orders[index];
          final shortId = order.id.length > 8
              ? order.id.substring(order.id.length - 6).toUpperCase()
              : order.id.toUpperCase();
          final deliveryStr = order.deliveryDate != null
              ? dateFmt.format(order.deliveryDate!)
              : 'Within 24 hrs';
          final amountLabel =
              AppConfigController.orRegister.formatPrice(order.totalAmount);

          return RepaintBoundary(
            child: TRoundedContainer(
              showBorder: true,
              borderColor: dark ? AppColors.darkBorder : AppColors.border,
              padding: const EdgeInsets.all(TSizes.md),
              backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Iconsax.ship, color: AppColors.primary),
                      const SizedBox(width: TSizes.spaceBtwItems / 2),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderStatusText,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .apply(
                                    color: dark
                                        ? AppColors.primaryLight
                                        : AppColors.primary,
                                    fontWeightDelta: 1,
                                  ),
                            ),
                            Text(
                              dateFmt.format(order.orderDate),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        amountLabel,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Iconsax.tag, size: 18),
                            const SizedBox(width: TSizes.spaceBtwItems / 2),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order',
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                  Text(
                                    '[#$shortId]',
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Iconsax.calendar, size: 18),
                            const SizedBox(width: TSizes.spaceBtwItems / 2),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Shipping Date',
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                  Text(
                                    deliveryStr,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
