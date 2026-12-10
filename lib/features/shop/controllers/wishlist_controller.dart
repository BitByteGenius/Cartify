import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:get/get.dart';

class WishlistController extends GetxController {
  static WishlistController get instance => Get.find();

  final RxMap<String, bool> favorites = <String, bool>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadWishlist();
  }

  void _loadWishlist() {
    final savedIds = THiveStorage.getWishlist();
    for (final id in savedIds) {
      if (id.isNotEmpty) {
        favorites[id] = true;
      }
    }
  }

  bool isFavourite(String productId) => favorites[productId] ?? false;

  Future<void> toggleFavorite(String productId) async {
    if (productId.isEmpty) return;

    if (isFavourite(productId)) {
      favorites.remove(productId);
      await _persistWishlist();
      TLoaders.customToast(message: 'Removed from your wishlist.');
    } else {
      favorites[productId] = true;
      await _persistWishlist();
      TLoaders.customToast(message: 'Saved to your wishlist.');
    }
  }

  Future<void> _persistWishlist() async {
    final activeIds = favorites.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    await THiveStorage.saveWishlist(activeIds);
  }

  List<ProductModel> get favoriteProducts {
    final activeIds = favorites.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toSet();
    if (activeIds.isEmpty) return const [];

    if (!Get.isRegistered<ProductController>()) return const [];
    final productController = ProductController.instance;
    final pool = <String, ProductModel>{};
    for (final p in productController.featuredProducts) {
      if (p.id.isNotEmpty) pool[p.id] = p;
    }
    for (final p in productController.allProducts) {
      if (p.id.isNotEmpty) pool[p.id] = p;
    }
    return activeIds
        .map((id) => pool[id])
        .whereType<ProductModel>()
        .toList();
  }
}
