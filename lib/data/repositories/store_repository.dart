import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/data/repositories/catalog_repository.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

List<ProductModel> _parseStoreProductsInIsolate(List<dynamic> rawList) {
  return rawList
      .whereType<Map>()
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);
}

/// Immutable showcase card payload pairing a brand with category-appropriate
/// 3-thumbnail preview image URLs.
class StoreBrandShowcaseItem {
  const StoreBrandShowcaseItem({
    required this.brand,
    required this.previewImages,
  });

  final BrandModel brand;
  final List<String> previewImages;
}

/// Paginated payload for a single Store category tab.
class StoreTabPageResult {
  const StoreTabPageResult({
    required this.showcases,
    required this.products,
    required this.page,
    required this.hasMore,
  });

  final List<StoreBrandShowcaseItem> showcases;
  final List<ProductModel> products;
  final int page;
  final bool hasMore;
}

/// Repository contract powering the Store screen (`Featured Brands`, category
/// brand showcases, and paginated `You Might Like` product feeds).
abstract class StoreRepository {
  Future<List<BrandModel>> fetchFeaturedBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<StoreTabPageResult> fetchCategoryTabPage({
    required String categoryId,
    List<CategoryModel> allCategories = const [],
    int page = 1,
    int limit = 6,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });
}

class StoreRepositoryProvider {
  StoreRepositoryProvider._();

  static StoreRepository create({
    ApiClient? apiClient,
    CatalogRepository? catalogRepository,
  }) {
    if (AppEnv.useMockApi) {
      return MockStoreRepository();
    }
    return RemoteStoreRepository(
      apiClient ?? ApiClient.instance,
      catalogRepository ?? RemoteCatalogRepository(apiClient ?? ApiClient.instance),
    );
  }
}

class MockStoreRepository implements StoreRepository {
  MockStoreRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static final List<BrandModel> _brands = mockBrandsJson
      .map((e) => BrandModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  static final List<ProductModel> _products = mockProductsJson
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  static final List<CategoryModel> _categories = mockCategoriesJson
      .map(
        (e) => CategoryModel.fromJson(
          Map<String, dynamic>.from(e),
          (e['id'] ?? '').toString(),
        ),
      )
      .toList(growable: false);

  @override
  Future<List<BrandModel>> fetchFeaturedBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) return const [];
    final featured = _brands.where((b) => b.isFeatured == true).toList();
    return (featured.isNotEmpty ? featured : _brands)
        .take(4)
        .toList(growable: false);
  }

  @override
  Future<StoreTabPageResult> fetchCategoryTabPage({
    required String categoryId,
    List<CategoryModel> allCategories = const [],
    int page = 1,
    int limit = 6,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) {
      return StoreTabPageResult(
        showcases: const [],
        products: const [],
        page: page,
        hasMore: false,
      );
    }

    final effectiveCategories =
        allCategories.isNotEmpty ? allCategories : _categories;
    final childIds = effectiveCategories
        .where((c) => c.parentId == categoryId)
        .map((c) => c.id)
        .toSet();

    final categoryMatches = _products.where((p) {
      final cat = p.categoryId ?? '';
      return cat == categoryId || childIds.contains(cat);
    }).toList();

    final pool = categoryMatches.isNotEmpty ? categoryMatches : _products;
    final start = (page - 1) * limit;
    final end = start >= pool.length
        ? pool.length
        : (start + limit > pool.length ? pool.length : start + limit);
    final pageProducts =
        start >= pool.length ? const <ProductModel>[] : pool.sublist(start, end);
    final hasMore = end < pool.length;

    // Build category-relevant brand showcases only on page 1.
    final showcases = page == 1
        ? _buildShowcasesForCategory(
            categoryId: categoryId,
            categoryProducts: categoryMatches,
          )
        : const <StoreBrandShowcaseItem>[];

    return StoreTabPageResult(
      showcases: showcases,
      products: pageProducts,
      page: page,
      hasMore: hasMore,
    );
  }

  List<StoreBrandShowcaseItem> _buildShowcasesForCategory({
    required String categoryId,
    required List<ProductModel> categoryProducts,
  }) {
    final matchingBrandIds = <String>{
      for (final p in categoryProducts)
        if ((p.brand?.id ?? '').isNotEmpty) p.brand!.id.toLowerCase(),
    };

    // Prioritize brands that carry items in this category so each tab renders
    // distinct, category-accurate brands & thumbnail previews.
    final prioritized = <BrandModel>[
      ..._brands.where(
        (b) => matchingBrandIds.contains(b.id.toLowerCase()),
      ),
      ..._brands.where(
        (b) => !matchingBrandIds.contains(b.id.toLowerCase()),
      ),
    ];

    final categoryThumbs = categoryProducts
        .map((p) => p.thumbnail)
        .where((u) => u.isNotEmpty)
        .toList();
    final globalThumbs = _products
        .map((p) => p.thumbnail)
        .where((u) => u.isNotEmpty)
        .toList();

    final selectedBrands = prioritized.take(2).toList(growable: false);
    return [
      for (final brand in selectedBrands)
        () {
          final brandCatThumbs = categoryProducts
              .where(
                (p) =>
                    (p.brand?.id.toLowerCase() ?? '') ==
                    brand.id.toLowerCase(),
              )
              .map((p) => p.thumbnail)
              .where((u) => u.isNotEmpty)
              .toList();
          final brandAllThumbs = _products
              .where(
                (p) =>
                    (p.brand?.id.toLowerCase() ?? '') ==
                    brand.id.toLowerCase(),
              )
              .map((p) => p.thumbnail)
              .where((u) => u.isNotEmpty)
              .toList();

          final combined = <String>{
            ...brandCatThumbs,
            ...categoryThumbs,
            ...brandAllThumbs,
            ...globalThumbs,
          }.take(3).toList(growable: false);

          return StoreBrandShowcaseItem(
            brand: brand,
            previewImages: combined,
          );
        }(),
    ];
  }
}

class RemoteStoreRepository implements StoreRepository {
  RemoteStoreRepository(this._client, this._catalogRepository);

  final ApiClient _client;
  final CatalogRepository _catalogRepository;

  @override
  Future<List<BrandModel>> fetchFeaturedBrands({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final brands = await _catalogRepository.getBrands(
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
    final featured = brands.where((b) => b.isFeatured == true).toList();
    return (featured.isNotEmpty ? featured : brands)
        .take(4)
        .toList(growable: false);
  }

  @override
  Future<StoreTabPageResult> fetchCategoryTabPage({
    required String categoryId,
    List<CategoryModel> allCategories = const [],
    int page = 1,
    int limit = 6,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final brandsFuture = page == 1
        ? _catalogRepository.getBrands(
            forceRefresh: forceRefresh,
            cancelToken: cancelToken,
          )
        : Future.value(const <BrandModel>[]);
    final productsFuture = _client.getCached<List<ProductModel>>(
      cacheKey: 'store_tab_${categoryId}_p${page}_l$limit',
      path: ApiConstants.products,
      queryParameters: {
        'categoryId': categoryId,
        'page': page,
        'limit': limit,
      },
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) async {
        final rawList = data is List
            ? data
            : (data is Map && data['data'] is List)
                ? data['data'] as List<dynamic>
                : (data is Map && data['products'] is List)
                    ? data['products'] as List<dynamic>
                    : const <dynamic>[];
        if (rawList.length >= 15) {
          return compute(_parseStoreProductsInIsolate, rawList);
        }
        return _parseStoreProductsInIsolate(rawList);
      },
    );

    final results = await Future.wait([brandsFuture, productsFuture]);
    final brands = results[0] as List<BrandModel>;
    final products = results[1] as List<ProductModel>;

    final showcases = page == 1
        ? brands.take(2).map((brand) {
            final brandImages = products
                .where(
                  (p) =>
                      (p.brand?.id.toLowerCase() ?? '') ==
                      brand.id.toLowerCase(),
                )
                .map((p) => p.thumbnail)
                .where((u) => u.isNotEmpty)
                .toList();
            final fallbackImages = products
                .map((p) => p.thumbnail)
                .where((u) => u.isNotEmpty)
                .toList();
            final preview = <String>{
              ...brandImages,
              ...fallbackImages,
            }.take(3).toList(growable: false);
            return StoreBrandShowcaseItem(brand: brand, previewImages: preview);
          }).toList(growable: false)
        : const <StoreBrandShowcaseItem>[];

    return StoreTabPageResult(
      showcases: showcases,
      products: products,
      page: page,
      hasMore: products.length >= limit,
    );
  }
}
