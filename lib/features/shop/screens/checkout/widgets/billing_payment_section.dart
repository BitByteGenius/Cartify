import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TBillingPaymentSection extends StatelessWidget {
  const TBillingPaymentSection({super.key});

  void _showPaymentPicker(
    BuildContext context,
    CheckoutController controller,
  ) {
    final dark = THelperFunction.isDarkMode(context);
    final cfg = AppConfigController.orRegister.config.value;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cfg.selectPaymentTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: TSizes.spaceBtwItems),
            for (final option in controller.paymentOptions)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: TRoundedContainer(
                  width: 56,
                  height: 36,
                  backgroundColor: dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  padding: const EdgeInsets.all(6),
                  child: option.image.isNotEmpty
                      ? Image.asset(option.image, fit: BoxFit.contain)
                      : const Icon(Icons.payments_outlined),
                ),
                title: Text(option.name),
                trailing: Obx(
                  () => Icon(
                    controller.selectedPayment.value.name == option.name
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: controller.selectedPayment.value.name == option.name
                        ? AppColors.primary
                        : AppColors.hint,
                  ),
                ),
                onTap: () {
                  controller.selectPaymentMethod(option);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final controller = Get.isRegistered<CheckoutController>()
        ? CheckoutController.instance
        : Get.put(CheckoutController());
    final cfg = AppConfigController.orRegister.config.value;

    return Column(
      children: [
        TSectionHeading(
          title: cfg.paymentMethodTitle,
          buttonTitle: cfg.changeLabel,
          onPressed: () => _showPaymentPicker(context, controller),
        ),
        const SizedBox(height: TSizes.spaceBtwItems / 2),
        Obx(() {
          final method = controller.selectedPayment.value;
          return Row(
            children: [
              TRoundedContainer(
                width: 60,
                height: 35,
                backgroundColor: dark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                padding: const EdgeInsets.all(TSizes.sm),
                child: method.image.isNotEmpty
                    ? Image(
                        image: AssetImage(method.image),
                        fit: BoxFit.contain,
                      )
                    : const Icon(Icons.payments_outlined, size: 18),
              ),
              const SizedBox(width: TSizes.spaceBtwItems / 2),
              Text(method.name, style: Theme.of(context).textTheme.bodyLarge),
            ],
          );
        }),
      ],
    );
  }
}
