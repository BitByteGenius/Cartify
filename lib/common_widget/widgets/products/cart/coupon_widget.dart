import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TCouponCode extends StatefulWidget {
  const TCouponCode({super.key});

  @override
  State<TCouponCode> createState() => _TCouponCodeState();
}

class _TCouponCodeState extends State<TCouponCode> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final checkoutController = Get.isRegistered<CheckoutController>()
        ? CheckoutController.instance
        : Get.put(CheckoutController());
    final cartController = CartController.instance;

    return Obx(() {
      final applied = checkoutController.appliedCoupon.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TRoundedContainer(
            showBorder: true,
            borderColor: dark ? AppColors.darkBorder : AppColors.border,
            backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
            padding: const EdgeInsets.only(
              top: TSizes.sm,
              bottom: TSizes.sm,
              right: TSizes.sm,
              left: TSizes.md,
            ),
            child: Row(
              children: [
                Flexible(
                  child: TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      filled: false,
                      hintText: AppConfigController
                          .orRegister.config.value.promoHint,
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
                SizedBox(
                  width: 92,
                  child: ElevatedButton(
                    onPressed: checkoutController.isApplyingCoupon.value
                        ? null
                        : () => checkoutController.applyCoupon(
                              _codeController.text,
                              cartController.totalCartPrice,
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dark
                          ? AppColors.darkSurfaceVariant
                          : AppColors.primaryLight,
                      foregroundColor:
                          dark ? AppColors.primaryLight : AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: checkoutController.isApplyingCoupon.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            AppConfigController
                                .orRegister.config.value.applyLabel,
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (applied != null) ...[
            const SizedBox(height: TSizes.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.discount_shape,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${applied.code} (-${AppConfigController.orRegister.formatPrice(applied.discountAmount)})',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.primaryDark,
                        ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: checkoutController.removeCoupon,
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}
