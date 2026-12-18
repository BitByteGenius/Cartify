import 'package:cartify/data/repositories/catalog_repository.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// GetX facade delegating storefront product and brand operations to [CatalogRepository].
class ProductRepository extends GetxController {
  ProductRepository({CatalogRepository? repository})
      : _repository = repository ?? CatalogRepositoryProvider.create();

  static ProductRepository get instance => Get.find();

  final CatalogRepository _repository;

  /// Fetch limited featured products for the Home dashboard.
  Future<List<ProductModel>> getFeaturedProducts({
    int limit = 8,
    CancelToken? cancelToken,
  }) {
    return _repository.getFeaturedProducts(
      limit: limit,
      cancelToken: cancelToken,
    );
  }

  /// Fetch products with optional category, brand, search, sort, and sale filters.
  Future<List<ProductModel>> getAllProducts({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
    int page = 1,
    int limit = 50,
    CancelToken? cancelToken,
  }) {
    return _repository.getProducts(
      categoryId: categoryId,
      brandId: brandId,
      search: search,
      sort: sort,
      onSale: onSale,
      page: page,
      limit: limit,
      cancelToken: cancelToken,
    );
  }

  /// Fetch distinct brands from backend API or mock catalog payload.
  Future<List<BrandModel>> getBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _repository.getBrands(
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
  }
}
