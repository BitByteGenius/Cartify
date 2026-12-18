import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/screens/address/widgets/address.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TBillingAddressSection extends StatelessWidget {
  const TBillingAddressSection({super.key});

  void _selectOrAddAddress(BuildContext context) {
    final addressController = Get.isRegistered<AddressController>()
        ? AddressController.instance
        : Get.put(AddressController());
    final checkoutController = Get.isRegistered<CheckoutController>()
        ? CheckoutController.instance
        : Get.put(CheckoutController());

    if (addressController.addresses.isEmpty) {
      Get.to(() => const UserAddressScreen());
      return;
    }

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  cfg.deliveryAddressTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Get.to(() => const UserAddressScreen());
                  },
                  child: Text(cfg.manageLabel),
                ),
              ],
            ),
            const SizedBox(height: TSizes.sm),
            for (final address in addressController.addresses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(address.name),
                subtitle: Text(address.toString()),
                trailing: Icon(
                  checkoutController.activeAddress?.id == address.id
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: checkoutController.activeAddress?.id == address.id
                      ? AppColors.primary
                      : AppColors.hint,
                ),
                onTap: () {
                  checkoutController.selectAddress(address);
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
    final addressController = Get.isRegistered<AddressController>()
        ? AddressController.instance
        : Get.put(AddressController());
    final checkoutController = Get.isRegistered<CheckoutController>()
        ? CheckoutController.instance
        : Get.put(CheckoutController());

    return Obx(() {
      final _ = addressController.addresses.length;
      final selected = checkoutController.activeAddress;
      final cfg = AppConfigController.orRegister.config.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TSectionHeading(
            title: cfg.shippingAddressTitle,
            buttonTitle: selected == null ? cfg.addCtaLabel : cfg.changeLabel,
            onPressed: () => _selectOrAddAddress(context),
          ),
          if (selected == null)
            Text(
              cfg.tapAddAddressHint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.hint,
                  ),
            )
          else ...[
            Text(selected.name, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: TSizes.spaceBtwItems / 2),
            Row(
              children: [
                const Icon(Icons.phone, color: AppColors.hint, size: 16),
                const SizedBox(width: TSizes.spaceBtwItems),
                Text(
                  selected.phoneNumber,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: TSizes.spaceBtwItems / 2),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.hint,
                  size: 16,
                ),
                const SizedBox(width: TSizes.spaceBtwItems),
                Expanded(
                  child: Text(
                    selected.toString(),
                    style: Theme.of(context).textTheme.bodyMedium,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    });
  }
}
