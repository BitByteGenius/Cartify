import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/cart_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:get/get.dart';

/// Manages guest and authenticated shopping cart state persisted via [CartRepository].
class CartController extends GetxController {
  CartController({CartRepository? repository})
      : _repository = repository ?? CartRepositoryProvider.create();

  static CartController get instance => Get.find();

  final CartRepository _repository;

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final RxInt productQuantityInCart = 1.obs;

  @override
  void onInit() {
    super.onInit();
    loadCartItems();
  }

  void loadCartItems() {
    final stored = THiveStorage.getCart();
    cartItems.assignAll(stored.map(CartItemModel.fromJson).toList());
  }

  int get totalCartItems =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);

  int quantityForProduct(String productId) {
    var total = 0;
    for (final item in cartItems) {
      if (item.productId == productId) {
        total += item.quantity;
      }
    }
    return total;
  }

  int quantityForVariant(String productId, String variationId) {
    var total = 0;
    for (final item in cartItems) {
      if (item.productId == productId &&
          (item.variationId ?? '') == variationId) {
        total += item.quantity;
      }
    }
    return total;
  }

  void incrementProductQuantity(ProductModel product) {
    addToCart(product, quantity: 1, showToast: false);
  }

  void decrementProductQuantity(String productId) {
    final index = cartItems.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      updateItemQuantity(index, -1);
    }
  }

  void decrementVariantQuantity(String productId, String variationId) {
    final index = cartItems.indexWhere(
      (item) =>
          item.productId == productId &&
          (item.variationId ?? '') == variationId,
    );
    if (index >= 0) {
      updateItemQuantity(index, -1);
    }
  }

  double get totalCartPrice =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  void incrementDraftQuantity() => productQuantityInCart.value++;

  void decrementDraftQuantity() {
    if (productQuantityInCart.value > 1) {
      productQuantityInCart.value--;
    }
  }

  void resetDraftQuantity() {
    productQuantityInCart.value = 1;
  }

  double _resolveProductPrice(ProductModel product) {
    final isSingle = product.productType == ProductType.single.toString() ||
        product.productType == ProductType.single.name ||
        (product.productVariations ?? []).isEmpty;

    if (isSingle) {
      return (product.salePrice ?? 0) > 0 ? product.salePrice! : product.price;
    }

    final firstVar = product.productVariations!.first;
    return firstVar.salePrice > 0 ? firstVar.salePrice : firstVar.price;
  }

  void addToCart(
    ProductModel product, {
    int? quantity,
    String variationId = '',
    Map<String, dynamic>? selectedVariation,
    String? image,
    double? overridePrice,
    bool showToast = true,
  }) {
    // Authoritative serviceability gate when LocationController has a backend verdict
    if (Get.isRegistered<LocationController>()) {
      final loc = LocationController.instance;
      final verdict = loc.serviceability.value;
      if (verdict != null && !verdict.canAddToCart) {
        if (showToast && verdict.message.isNotEmpty) {
          TLoaders.warningSnackBar(
            title: 'Delivery Unavailable',
            message: verdict.message,
          );
        }
        return;
      }
    }

    final qty = quantity ?? productQuantityInCart.value;
    if (qty < 1) return;

    final price = overridePrice ?? _resolveProductPrice(product);
    final index = cartItems.indexWhere(
      (item) =>
          item.productId == product.id &&
          (item.variationId ?? '') == variationId,
    );

    if (index >= 0) {
      final existing = cartItems[index];
      cartItems[index] = CartItemModel(
        productId: existing.productId,
        variationId: existing.variationId,
        title: existing.title,
        image: existing.image,
        brandName: existing.brandName,
        price: existing.price,
        quantity: existing.quantity + qty,
        selectedVariation: existing.selectedVariation,
      );
    } else {
      cartItems.add(
        CartItemModel(
          productId: product.id,
          variationId: variationId,
          title: product.title,
          image: image ?? product.thumbnail,
          brandName: product.brand?.name ?? '',
          price: price,
          quantity: qty,
          selectedVariation: selectedVariation,
        ),
      );
    }

    _persistCart();
    if (showToast) {
      final cfg = AppConfigController.orRegister.config.value;
      TLoaders.customToast(message: '${product.title} ${cfg.addedLabel}');
    }
  }

  void updateItemQuantity(int index, int delta) {
    if (index < 0 || index >= cartItems.length) return;
    final current = cartItems[index];
    final nextQty = current.quantity + delta;

    if (nextQty <= 0) {
      cartItems.removeAt(index);
    } else {
      cartItems[index] = CartItemModel(
        productId: current.productId,
        variationId: current.variationId,
        title: current.title,
        image: current.image,
        brandName: current.brandName,
        price: current.price,
        quantity: nextQty,
        selectedVariation: current.selectedVariation,
      );
    }

    _persistCart();
  }

  Future<void> clearCart() async {
    cartItems.clear();
    await THiveStorage.clearCart();
    await _repository.syncCart(const []);
  }

  void _persistCart() {
    _repository.syncCart(cartItems.toList(growable: false));
  }
}
