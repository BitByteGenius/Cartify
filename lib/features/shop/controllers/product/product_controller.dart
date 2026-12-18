import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/product_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:get/get.dart';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();

  final isLoading = false.obs;
  final allProductsLoading = false.obs;
  final brandsLoading = false.obs;
  final hasError = false.obs;
  final allProductsError = ''.obs;
  final brandsError = ''.obs;

  final productRepository = Get.put(ProductRepository());
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;
  final RxList<ProductModel> allProducts = <ProductModel>[].obs;
  final RxList<BrandModel> brands = <BrandModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFeaturedProducts();
    fetchAllProducts();
    fetchBrands();
  }

  Future<void> fetchFeaturedProducts() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      final products = await productRepository.getFeaturedProducts(limit: 8);
      featuredProducts.assignAll(products);
    } catch (e) {
      hasError.value = true;
      TLoaders.warningSnackBar(title: 'Oh Snap', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAllProducts() async {
    try {
      allProductsLoading.value = true;
      allProductsError.value = '';
      final products = await productRepository.getAllProducts(limit: 50);
      allProducts.assignAll(products);
    } catch (e) {
      allProductsError.value = e.toString();
      TLoaders.warningSnackBar(title: 'Oh Snap', message: e.toString());
    } finally {
      allProductsLoading.value = false;
    }
  }

  Future<void> fetchBrands({bool forceRefresh = false}) async {
    try {
      brandsLoading.value = true;
      brandsError.value = '';
      final result = await productRepository.getBrands(
        forceRefresh: forceRefresh,
      );
      brands.assignAll(result);
    } catch (e) {
      brandsError.value = e.toString();
      TLoaders.warningSnackBar(title: 'Oh Snap', message: e.toString());
    } finally {
      brandsLoading.value = false;
    }
  }

  List<ProductModel> get catalogPool =>
      allProducts.isNotEmpty ? allProducts : featuredProducts;

  List<ProductModel> getProductsForCategory(
    String categoryId, {
    List<CategoryModel> allCategories = const [],
  }) {
    final childIds = allCategories
        .where((c) => c.parentId == categoryId)
        .map((c) => c.id)
        .toSet();
    final matched = catalogPool.where((p) {
      final cat = p.categoryId ?? '';
      return cat == categoryId || childIds.contains(cat);
    }).toList();
    return matched.isNotEmpty ? matched : catalogPool.take(4).toList();
  }

  List<ProductModel> getProductsForBrand(String brandId) {
    final normalized = brandId.toLowerCase();
    return catalogPool
        .where(
          (p) =>
              (p.brand?.id.toLowerCase() ?? '') == normalized ||
              (p.brand?.name.toLowerCase() ?? '') == normalized,
        )
        .toList();
  }

  List<String> getBrandPreviewImages(BrandModel brand) {
    final matched = getProductsForBrand(brand.id)
        .map((p) => p.thumbnail)
        .where((url) => url.isNotEmpty)
        .toList();
    if (matched.isNotEmpty) return matched.take(3).toList();
    return catalogPool
        .map((p) => p.thumbnail)
        .where((url) => url.isNotEmpty)
        .take(3)
        .toList();
  }

  List<ProductModel> sortProductsList(
    String sortOption,
    List<ProductModel> source,
  ) {
    final sorted = List<ProductModel>.from(source);
    switch (sortOption) {
      case 'Name':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Higher Price':
        sorted.sort((a, b) => effectivePrice(b).compareTo(effectivePrice(a)));
        break;
      case 'Lower Price':
        sorted.sort((a, b) => effectivePrice(a).compareTo(effectivePrice(b)));
        break;
      case 'Sale':
        sorted.sort(
          (a, b) => ((b.salePrice ?? 0) > 0 ? 1 : 0)
              .compareTo((a.salePrice ?? 0) > 0 ? 1 : 0),
        );
        break;
      case 'Popularity':
      case 'Newest':
        sorted.sort(
          (a, b) => (b.isFeatured == true ? 1 : 0)
              .compareTo(a.isFeatured == true ? 1 : 0),
        );
        break;
    }
    return sorted;
  }

  double effectivePrice(ProductModel product) =>
      (product.salePrice ?? 0) > 0 ? product.salePrice! : product.price;

  String _formatAmount(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  /// Display price or range (without leading currency symbol; added by TProductPriceText).
  String getProductPrice(ProductModel product) {
    double smallestPrice = double.infinity;
    double largestPrice = 0.0;

    final variations = product.productVariations ?? [];
    if (product.productType == ProductType.single.toString() ||
        product.productType == ProductType.single.name ||
        variations.isEmpty) {
      final value = (product.salePrice ?? 0) > 0
          ? product.salePrice!
          : product.price;
      return _formatAmount(value);
    }

    for (final variation in variations) {
      final priceToConsider =
          variation.salePrice > 0.0 ? variation.salePrice : variation.price;
      if (priceToConsider < smallestPrice) smallestPrice = priceToConsider;
      if (priceToConsider > largestPrice) largestPrice = priceToConsider;
    }

    if (smallestPrice == largestPrice || smallestPrice == double.infinity) {
      return _formatAmount(largestPrice);
    }
    final currency = AppConfigController.orRegister.config.value.currencySymbol;
    return '${_formatAmount(smallestPrice)} - $currency${_formatAmount(largestPrice)}';
  }

  String? calculateSalePercentage(double originalPrice, double? salePrice) {
    if (salePrice == null || salePrice <= 0.0 || originalPrice <= 0.0) {
      return null;
    }
    final percentage = ((originalPrice - salePrice) / originalPrice) * 100;
    return percentage.toStringAsFixed(0);
  }

  String getProductStockStatus(int stock) {
    final cfg = AppConfigController.orRegister.config.value;
    return stock > 0 ? cfg.inStockLabel : cfg.outOfStockLabel;
  }
}
