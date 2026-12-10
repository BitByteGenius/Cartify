import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/cart/coupon_widget.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/common_widget/widgets/succes_screen/success_screen.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/screens/Cart/widgets/cart_items.dart';
import 'package:cartify/features/shop/screens/checkout/widgets/billing_address_section.dart';
import 'package:cartify/features/shop/screens/checkout/widgets/billing_amount_section.dart';
import 'package:cartify/features/shop/screens/checkout/widgets/billing_payment_section.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final cartController = CartController.instance;

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text('Order Review', style: Theme.of(context).textTheme.headlineSmall),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              //-----Items in Cart-----
              const TCartItems(showAddRemoveButtons: false),
              const SizedBox(height: TSizes.spaceBtwSections),

              //---- Coupon TextFields---
              const TCouponCode(),
              const SizedBox(height: TSizes.spaceBtwSections),

              //------Billing Section--------
              TRoundedContainer(
                showBorder: true,
                borderColor: dark ? AppColors.darkBorder : AppColors.border,
                padding: const EdgeInsets.all(TSizes.md),
                backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
                child: const Column(
                  children: [
                    //---PRICING----
                    TBillingAmountSection(),
                    SizedBox(height: TSizes.spaceBtwItems),
                    //---Divider-----
                    Divider(),
                    SizedBox(height: TSizes.spaceBtwItems),
                    //----Payment Method----
                    TBillingPaymentSection(),
                    SizedBox(height: TSizes.spaceBtwItems),
                    //----Address----
                    TBillingAddressSection(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      //----Checkout Button---
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Obx(
            () => ElevatedButton(
              onPressed: () {
                AuthenticationRepo.instance.requireAuthForCheckout(() async {
                  await cartController.clearCart();
                  Get.to(
                    () => SuccessScreen(
                      image: TImage.successfulPaymentIcon,
                      title: 'Payment Success!',
                      subTitle: 'Your item will be shipped soon',
                      onPressed: () => Get.offAll(() => const NavigationMenu()),
                    ),
                  );
                });
              },
              child: Text(
                'Pay ₹${cartController.totalCartPrice.toStringAsFixed(0)}',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

