import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/succes_screen/success_screen.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/cart_repository.dart';
import 'package:cartify/data/repositories/coupon_repository.dart';
import 'package:cartify/data/repositories/order_repository.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/order_controller.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/features/shop/models/coupon_model.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:get/get.dart';

class PaymentMethodOption {
  const PaymentMethodOption({required this.name, required this.image});
  final String name;
  final String image;
}

class CheckoutController extends GetxController {
  static CheckoutController get instance => Get.find();

  List<PaymentMethodOption> get paymentOptions {
    final configured = AppConfigController.orRegister.config.value.paymentOptions;
    if (configured.isEmpty) {
      return const [PaymentMethodOption(name: '', image: TImage.googlePay)];
    }
    return configured
        .map((e) => PaymentMethodOption(name: e.name, image: e.image))
        .toList(growable: false);
  }

  final Rx<PaymentMethodOption> selectedPayment =
      const PaymentMethodOption(name: '', image: '').obs;
  final Rxn<CouponModel> appliedCoupon = Rxn<CouponModel>();
  final RxBool isApplyingCoupon = false.obs;
  final RxBool isProcessingOrder = false.obs;
  final Rxn<AddressModel> overrideAddress = Rxn<AddressModel>();

  @override
  void onInit() {
    super.onInit();
    _syncDefaultPayment(AppConfigController.orRegister.config.value);
    ever<AppConfigModel>(
      AppConfigController.orRegister.config,
      _syncDefaultPayment,
    );
  }

  void _syncDefaultPayment(AppConfigModel cfg) {
    if (selectedPayment.value.name.isEmpty && cfg.paymentOptions.isNotEmpty) {
      final first = cfg.paymentOptions.first;
      selectedPayment.value = PaymentMethodOption(
        name: first.name,
        image: first.image,
      );
    }
  }

  AddressModel? get activeAddress {
    if (overrideAddress.value != null) return overrideAddress.value;
    if (!Get.isRegistered<AddressController>()) return null;
    final addresses = AddressController.instance.addresses;
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (a) => a.selectedAddress,
      orElse: () => addresses.first,
    );
  }

  void selectPaymentMethod(PaymentMethodOption option) {
    selectedPayment.value = option;
  }

  void selectAddress(AddressModel address) {
    overrideAddress.value = address;
  }

  double discountAmount(double subtotal) {
    final coupon = appliedCoupon.value;
    if (coupon == null) return 0.0;
    if (subtotal < coupon.minAmount) return 0.0;
    return coupon.discountAmount.clamp(0.0, subtotal);
  }

  double shippingFee(double subtotal) {
    final cfg = AppConfigController.orRegister.config.value;
    if (subtotal <= 0 || subtotal >= cfg.freeDeliveryThreshold) return 0.0;
    return cfg.standardDeliveryFee;
  }

  double orderTotal(double subtotal) {
    final discount = discountAmount(subtotal);
    final shipping = shippingFee(subtotal);
    return (subtotal - discount + shipping).clamp(0.0, double.infinity);
  }

  Future<void> applyCoupon(String rawCode, double subtotal) async {
    final cfg = AppConfigController.orRegister.config.value;
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      TLoaders.warningSnackBar(
        title: cfg.enterPromoTitle,
        message: cfg.enterPromoMessage,
      );
      return;
    }

    try {
      isApplyingCoupon.value = true;
      final repo = Get.isRegistered<CouponRepository>()
          ? CouponRepository.instance
          : Get.put(CouponRepository());

      final coupon = await repo.getCoupon(code);
      if (coupon == null) {
        TLoaders.warningSnackBar(
          title: 'Invalid Coupon',
          message: 'Promo code "$code" was not found or has expired.',
        );
        return;
      }

      if (subtotal < coupon.minAmount) {
        TLoaders.warningSnackBar(
          title: 'Minimum Order Not Met',
          message:
              'Add ${cfg.formatPrice(coupon.minAmount - subtotal)} more to unlock ${coupon.code}.',
        );
        return;
      }

      appliedCoupon.value = coupon;
      TLoaders.successSnackBar(
        title: 'Coupon Applied',
        message:
            'Saved ${cfg.formatPrice(coupon.discountAmount)} with ${coupon.code}!',
      );
    } catch (e) {
      TLoaders.errorSnackBar(
        title: 'Coupon Error',
        message: e.toString(),
      );
    } finally {
      isApplyingCoupon.value = false;
    }
  }

  void removeCoupon() {
    appliedCoupon.value = null;
  }

  Future<void> processOrder() async {
    final cfg = AppConfigController.orRegister.config.value;
    final cartController = CartController.instance;
    if (cartController.cartItems.isEmpty) {
      TLoaders.warningSnackBar(
        title: cfg.emptyCartTitle,
        message: cfg.emptyCartSubtitle,
      );
      return;
    }

    AuthenticationRepo.instance.requireAuthForCheckout(() async {
      try {
        isProcessingOrder.value = true;
        final subtotal = cartController.totalCartPrice;
        final total = orderTotal(subtotal);

        final userId = Get.isRegistered<UserController>()
            ? UserController.instance.user.value.id
            : '';

        final order = OrderModel(
          id: 'CRT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          userId: userId,
          status: 'processing',
          totalAmount: total,
          orderDate: DateTime.now(),
          deliveryDate: DateTime.now().add(const Duration(days: 1)),
          paymentMethod: selectedPayment.value.name.isEmpty
              ? (paymentOptions.isNotEmpty ? paymentOptions.first.name : '')
              : selectedPayment.value.name,
          address: activeAddress,
          items: CartItemModel(
            cartId: 'cart_${DateTime.now().millisecondsSinceEpoch}',
            items: cartController.cartItems.toList(),
          ),
        );

        // Authoritative backend cart validation before placing order
        final addr = activeAddress;
        final cartRepo = CartRepositoryProvider.create();
        final validation = await cartRepo.validateCart(
          addressId: addr?.id,
          lat: addr?.locationLat ??
              (Get.isRegistered<LocationController>()
                  ? LocationController.instance.latitude.value
                  : null),
          lng: addr?.locationLng ??
              (Get.isRegistered<LocationController>()
                  ? LocationController.instance.longitude.value
                  : null),
        );
        if (validation['valid'] == false) {
          final srvMsg = (validation['message'] ?? '').toString();
          TLoaders.warningSnackBar(
            title: 'Order Cannot Be Placed',
            message: srvMsg.isNotEmpty
                ? srvMsg
                : 'Some items are not serviceable at your selected location.',
          );
          return;
        }

        final idempotencyKey =
            'ord_${userId}_${DateTime.now().microsecondsSinceEpoch}';

        final orderRepo = Get.isRegistered<OrderRepository>()
            ? OrderRepository.instance
            : Get.put(OrderRepository());

        await orderRepo.saveOrder(order, idempotencyKey: idempotencyKey);
        await cartController.clearCart();
        appliedCoupon.value = null;

        if (Get.isRegistered<OrderController>()) {
          OrderController.instance.fetchOrders();
        }

        Get.off(
          () => SuccessScreen(
            image: TImage.successfulPaymentIcon,
            title: cfg.orderPlacedTitle,
            subTitle: cfg.orderPlacedSubtitle,
            onPressed: () => Get.offAll(() => const NavigationMenu()),
          ),
        );
      } on UnprocessableEntityException catch (e) {
        TLoaders.errorSnackBar(
          title: e.code ?? 'Checkout Blocked',
          message: e.message,
        );
      } catch (e) {
        TLoaders.errorSnackBar(
          title: 'Checkout Failed',
          message: e.toString(),
        );
      } finally {
        isProcessingOrder.value = false;
      }
    });
  }
}
