import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:get/get.dart';

class ProductRepository extends GetxController {
  static ProductRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  List<dynamic> _extractList(dynamic responseData, String fallbackKey) {
    if (responseData is List) return responseData;
    if (responseData is Map && responseData['data'] is List) {
      return responseData['data'];
    }
    if (responseData is Map && responseData[fallbackKey] is List) {
      return responseData[fallbackKey];
    }
    return const [];
  }

  /// Fetch limited featured products for the Home dashboard.
  Future<List<ProductModel>> getFeaturedProducts({int limit = 8}) async {
    try {
      final response = await _networkService.get(
        ApiConstants.products,
        queryParameters: {'featured': true, 'limit': limit},
      );
      final list = _extractList(response.data, 'products');
      final products = list
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (products.isNotEmpty) return products;
      if (GroceryDummyData.enabled) {
        return GroceryDummyData.getFeaturedProducts(limit: limit);
      }
      return [];
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'Featured products API unavailable, using GroceryDummyData: $e',
        );
        return GroceryDummyData.getFeaturedProducts(limit: limit);
      }
      throw 'Something went wrong while fetching featured products: $e';
    }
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
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams['categoryId'] = categoryId;
      }
      if (brandId != null && brandId.isNotEmpty) {
        queryParams['brandId'] = brandId;
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (sort != null && sort.isNotEmpty) {
        queryParams['sort'] = sort;
      }
      if (onSale == true) {
        queryParams['onSale'] = 'true';
      }

      final response = await _networkService.get(
        ApiConstants.products,
        queryParameters: queryParams,
      );
      final list = _extractList(response.data, 'products');
      final products = list
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (products.isNotEmpty) {
        if (categoryId == null && brandId == null && search == null) {
          await THiveStorage.saveCachedProducts(
            products.map((p) => p.toJson()).toList(),
          );
        }
        return products;
      }

      if (GroceryDummyData.enabled) {
        return GroceryDummyData.queryProducts(
          categoryId: categoryId,
          brandId: brandId,
          search: search,
          sort: sort,
          onSale: onSale,
        );
      }
      return [];
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'Products API unavailable, using GroceryDummyData: $e',
        );
        return GroceryDummyData.queryProducts(
          categoryId: categoryId,
          brandId: brandId,
          search: search,
          sort: sort,
          onSale: onSale,
        );
      }

      final cached = THiveStorage.getCachedProducts();
      if (cached.isNotEmpty) {
        return cached.map(ProductModel.fromJson).toList();
      }
      throw 'Something went wrong while fetching products: $e';
    }
  }

  /// Fetch distinct brands from backend API, falling back to [GroceryDummyData].
  Future<List<BrandModel>> getBrands() async {
    try {
      final response = await _networkService.get(ApiConstants.brands);
      final list = _extractList(response.data, 'brands');
      final brands = list
          .map((e) => BrandModel.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.name.isNotEmpty)
          .toList();

      if (brands.isNotEmpty) return brands;
      if (GroceryDummyData.enabled) return GroceryDummyData.brands;
      return [];
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'Brands API unavailable, using GroceryDummyData: $e',
        );
        return GroceryDummyData.brands;
      }
      throw 'Something went wrong while fetching brands: $e';
    }
  }
}
