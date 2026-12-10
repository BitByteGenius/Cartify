import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/succes_screen/success_screen.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/coupon_repository.dart';
import 'package:cartify/data/repositories/order_repository.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/order_controller.dart';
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

  static const List<PaymentMethodOption> paymentOptions = [
    PaymentMethodOption(name: 'Google Pay', image: TImage.googlePay),
    PaymentMethodOption(name: 'Paytm UPI', image: TImage.paytm),
    PaymentMethodOption(name: 'Visa / Card', image: TImage.visa),
    PaymentMethodOption(name: 'Cash on Delivery', image: TImage.creditCard),
  ];

  final Rx<PaymentMethodOption> selectedPayment = paymentOptions.first.obs;
  final Rxn<CouponModel> appliedCoupon = Rxn<CouponModel>();
  final RxBool isApplyingCoupon = false.obs;
  final RxBool isProcessingOrder = false.obs;
  final Rxn<AddressModel> overrideAddress = Rxn<AddressModel>();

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
    if (subtotal <= 0 || subtotal >= 499) return 0.0;
    return 40.0;
  }

  double orderTotal(double subtotal) {
    final discount = discountAmount(subtotal);
    final shipping = shippingFee(subtotal);
    return (subtotal - discount + shipping).clamp(0.0, double.infinity);
  }

  Future<void> applyCoupon(String rawCode, double subtotal) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      TLoaders.warningSnackBar(
        title: 'Enter Promo Code',
        message: 'Try FRESH10, GROCERY50, or CARTIFY100.',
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
              'Add ₹${(coupon.minAmount - subtotal).toStringAsFixed(0)} more to unlock ${coupon.code}.',
        );
        return;
      }

      appliedCoupon.value = coupon;
      TLoaders.successSnackBar(
        title: 'Coupon Applied',
        message:
            'Saved ₹${coupon.discountAmount.toStringAsFixed(0)} with ${coupon.code}!',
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
    final cartController = CartController.instance;
    if (cartController.cartItems.isEmpty) {
      TLoaders.warningSnackBar(
        title: 'Empty Cart',
        message: 'Add grocery items before placing an order.',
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
          paymentMethod: selectedPayment.value.name,
          address: activeAddress,
          items: CartItemModel(
            cartId: 'cart_${DateTime.now().millisecondsSinceEpoch}',
            items: cartController.cartItems.toList(),
          ),
        );

        final orderRepo = Get.isRegistered<OrderRepository>()
            ? OrderRepository.instance
            : Get.put(OrderRepository());

        await orderRepo.saveOrder(order);
        await cartController.clearCart();
        appliedCoupon.value = null;

        if (Get.isRegistered<OrderController>()) {
          OrderController.instance.fetchOrders();
        }

        Get.off(
          () => SuccessScreen(
            image: TImage.successfulPaymentIcon,
            title: 'Order Placed!',
            subTitle:
                'Fresh groceries are being packed and will arrive soon.',
            onPressed: () => Get.offAll(() => const NavigationMenu()),
          ),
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
