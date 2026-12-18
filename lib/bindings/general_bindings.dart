import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/address_repository.dart';
import 'package:cartify/data/repositories/user_repo.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/checkout_controller.dart';
import 'package:cartify/features/shop/controllers/home_feed_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:get/get.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    // Global Theme, Config, Network, Cart, Wishlist & Checkout
    ThemeController.orRegister;
    Get.put(AppConfigController());
    Get.put(NetworkManager());
    Get.put(CartController());
    Get.put(WishlistController());
    Get.lazyPut<UserRepo>(() => UserRepo(), fenix: true);
    Get.lazyPut<UserController>(() => UserController(), fenix: true);
    Get.lazyPut<AccountHubController>(() => AccountHubController(), fenix: true);
    Get.lazyPut<VendorOnboardingController>(
      () => VendorOnboardingController(),
      fenix: true,
    );
    Get.lazyPut<HomeFeedController>(() => HomeFeedController(), fenix: true);
    Get.lazyPut<CheckoutController>(() => CheckoutController(), fenix: true);

    // Address Module
    Get.lazyPut<AddressRepository>(() => AddressRepository(), fenix: true);
    Get.lazyPut<AddressController>(() => AddressController(), fenix: true);
  }
}
