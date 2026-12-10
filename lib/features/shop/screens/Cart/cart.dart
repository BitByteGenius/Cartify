import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/screens/Cart/widgets/cart_items.dart';
import 'package:cartify/features/shop/screens/checkout/checkout.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text('Cart', style: Theme.of(context).textTheme.headlineSmall),
      ),
      body: const Padding(
        padding: EdgeInsets.all(TSizes.defaultSpace),
        //-----Cart items----
        child: TCartItems(),
      ),

      //--- Checkout Button----
      bottomNavigationBar: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return const SizedBox.shrink();
        }
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: ElevatedButton(
              onPressed: () {
                AuthenticationRepo.instance.requireAuthForCheckout(
                  () => Get.to(() => const CheckoutScreen()),
                );
              },
              child: Text(
                'Checkout ₹${cartController.totalCartPrice.toStringAsFixed(0)}',
              ),
            ),
          ),
        );
      }),
    );
  }
}

