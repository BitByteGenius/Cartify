import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/address_repository.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:get/get.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    // Network, Cart, Wishlist & Checkout
    Get.put(NetworkManager());
    Get.put(CartController());
    Get.put(WishlistController());
    Get.lazyPut<CheckoutController>(() => CheckoutController(), fenix: true);

    // Address Module
    Get.lazyPut<AddressRepository>(() => AddressRepository(), fenix: true);
    Get.lazyPut<AddressController>(() => AddressController(), fenix: true);
  }
}
