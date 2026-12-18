import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

List<ProductModel> _parseProductsInIsolate(List<dynamic> rawList) {
  return rawList
      .whereType<Map>()
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();
}

/// Unified storefront catalog repository contract for products, categories,
/// brands, and promotional banners.
abstract class CatalogRepository {
  Future<List<ProductModel>> getFeaturedProducts({
    int limit = 8,
    CancelToken? cancelToken,
  });

  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
    int page = 1,
    int limit = 50,
    CancelToken? cancelToken,
  });

  Future<List<BrandModel>> getBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<List<CategoryModel>> getCategories({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<List<BannerModel>> getBanners({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });
}

class CatalogRepositoryProvider {
  CatalogRepositoryProvider._();

  static CatalogRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockCatalogRepository();
    }
    return RemoteCatalogRepository(apiClient ?? ApiClient.instance);
  }
}

class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static final List<BrandModel> _brands = mockBrandsJson
      .map((e) => BrandModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  static final List<BannerModel> _banners = mockBannersJson
      .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
      .where((b) => b.active)
      .toList(growable: false);

  static final List<CategoryModel> _categories = mockCategoriesJson
      .map(
        (e) => CategoryModel.fromJson(
          Map<String, dynamic>.from(e),
          (e['id'] ?? '').toString(),
        ),
      )
      .toList(growable: false);

  static final List<ProductModel> _products = mockProductsJson
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  /// Synchronous query helper shared with [MockSearchRepository].
  static List<ProductModel> querySync({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
    int page = 1,
    int limit = 50,
  }) {
    var list = _products.where((p) {
      if (categoryId != null && categoryId.isNotEmpty) {
        if (p.categoryId != categoryId) return false;
      }
      if (brandId != null && brandId.isNotEmpty) {
        if ((p.brand?.id ?? '') != brandId) return false;
      }
      if (onSale == true) {
        if ((p.salePrice ?? 0) <= 0 || (p.salePrice ?? p.price) >= p.price) {
          return false;
        }
      }
      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        final inTitle = p.title.toLowerCase().contains(q);
        final inDesc = (p.description ?? '').toLowerCase().contains(q);
        final inBrand = (p.brand?.name ?? '').toLowerCase().contains(q);
        if (!inTitle && !inDesc && !inBrand) return false;
      }
      return true;
    }).toList();

    double effPrice(ProductModel p) =>
        (p.salePrice != null && p.salePrice! > 0) ? p.salePrice! : p.price;

    switch (sort) {
      case 'Lower Price':
      case 'price_asc':
        list.sort((a, b) => effPrice(a).compareTo(effPrice(b)));
        break;
      case 'Higher Price':
      case 'price_desc':
        list.sort((a, b) => effPrice(b).compareTo(effPrice(a)));
        break;
      case 'Sale':
      case 'discount':
        list.sort((a, b) {
          final da = a.price > 0 ? (a.price - effPrice(a)) / a.price : 0.0;
          final db = b.price > 0 ? (b.price - effPrice(b)) / b.price : 0.0;
          return db.compareTo(da);
        });
        break;
      case 'Name':
      case 'title_asc':
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    final start = (page - 1) * limit;
    if (start >= list.length) return const [];
    final end = (start + limit) > list.length ? list.length : start + limit;
    return list.sublist(start, end);
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts({
    int limit = 8,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return _products
        .where((p) => p.isFeatured == true)
        .take(limit)
        .toList(growable: false);
  }

  @override
  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
    int page = 1,
    int limit = 50,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) return const [];
    return querySync(
      categoryId: categoryId,
      brandId: brandId,
      search: search,
      sort: sort,
      onSale: onSale,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<List<BrandModel>> getBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return _brands;
  }

  @override
  Future<List<CategoryModel>> getCategories({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return _categories;
  }

  @override
  Future<List<BannerModel>> getBanners({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return _banners;
  }
}

class RemoteCatalogRepository implements CatalogRepository {
  RemoteCatalogRepository(this._client);

  final ApiClient _client;

  List<dynamic> _extractList(dynamic responseData, String fallbackKey) {
    if (responseData is List) return responseData;
    if (responseData is Map && responseData['data'] is List) {
      return responseData['data'] as List<dynamic>;
    }
    if (responseData is Map && responseData[fallbackKey] is List) {
      return responseData[fallbackKey] as List<dynamic>;
    }
    return const [];
  }

  Future<List<ProductModel>> _parseProducts(dynamic responseData) async {
    final list = _extractList(responseData, 'products');
    if (list.length >= 15) {
      return compute(_parseProductsInIsolate, list);
    }
    return _parseProductsInIsolate(list);
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts({
    int limit = 8,
    CancelToken? cancelToken,
  }) async {
    return _client.getCached<List<ProductModel>>(
      cacheKey: 'featured_products_${limit}_v1',
      path: ApiConstants.products,
      queryParameters: {'featured': true, 'limit': limit},
      cancelToken: cancelToken,
      parser: (data) => _parseProductsInIsolate(_extractList(data, 'products')),
    );
  }

  @override
  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
    int page = 1,
    int limit = 50,
    CancelToken? cancelToken,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'limit': limit};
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

    try {
      final response = await _client.get(
        ApiConstants.products,
        queryParameters: queryParams,
        cancelToken: cancelToken,
      );
      final products = await _parseProducts(response.data);
      if (products.isNotEmpty &&
          categoryId == null &&
          brandId == null &&
          search == null) {
        await THiveStorage.saveCachedProducts(
          products.map((p) => p.toJson()).toList(),
        );
      }
      return products;
    } catch (_) {
      final cached = THiveStorage.getCachedProducts();
      if (cached.isNotEmpty && categoryId == null && brandId == null) {
        return cached.map(ProductModel.fromJson).toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<BrandModel>> getBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<List<BrandModel>>(
      cacheKey: 'brands_v1',
      path: ApiConstants.brands,
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) => _extractList(data, 'brands')
          .whereType<Map>()
          .map((e) => BrandModel.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.name.isNotEmpty)
          .toList(),
    );
  }

  @override
  Future<List<CategoryModel>> getCategories({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<List<CategoryModel>>(
      cacheKey: 'categories_active_v1',
      path: ApiConstants.categories,
      queryParameters: {'active': true},
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) => _extractList(data, 'categories')
          .whereType<Map>()
          .map(
            (doc) => CategoryModel.fromJson(
              Map<String, dynamic>.from(doc),
              (doc['id'] ?? doc['_id'] ?? '').toString(),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<List<BannerModel>> getBanners({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<List<BannerModel>>(
      cacheKey: 'banners_active_v1',
      path: ApiConstants.banners,
      queryParameters: {'active': true},
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) => _extractList(data, 'banners')
          .whereType<Map>()
          .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.active)
          .toList(),
    );
  }
}
