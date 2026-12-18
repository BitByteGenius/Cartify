import 'package:cartify/common/network/response_cache.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_category_catalog_payload.dart';
import 'package:cartify/data/services/category_product_api_service.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// Repository contract for Category Product Listing data.
/// Switch between [MockCategoryProductRepository] and [RemoteCategoryProductRepository]
/// cleanly via [CategoryProductRepositoryProvider.create] (backed by [AppEnv.useMockApi]).
abstract class CategoryProductRepository {
  Future<List<SubCategoryModel>> fetchSubCategories(
    String categoryId, {
    CancelToken? cancelToken,
  });

  Future<List<CategoryBrandModel>> fetchShopByBrands(
    String categoryId, {
    CancelToken? cancelToken,
  });

  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
    CancelToken? cancelToken,
  });

  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
    CancelToken? cancelToken,
  });
}

class CategoryProductRepositoryProvider {
  CategoryProductRepositoryProvider._();

  static bool? _useMockOverride;

  /// Driven centrally by [AppEnv.useMockApi] unless explicitly overridden in tests.
  static bool get useMock => _useMockOverride ?? AppEnv.useMockApi;
  static set useMock(bool value) => _useMockOverride = value;

  static CategoryProductRepository create({
    Duration mockLatency = const Duration(milliseconds: 120),
    CategoryProductApiService? apiService,
  }) {
    if (useMock) {
      return MockCategoryProductRepository(simulatedLatency: mockLatency);
    }
    return RemoteCategoryProductRepository(
      apiService: apiService ?? CategoryProductApiService(),
    );
  }
}

class RemoteCategoryProductRepository implements CategoryProductRepository {
  RemoteCategoryProductRepository({
    CategoryProductApiService? apiService,
    ApiResponseCache? cache,
  })  : _apiService = apiService ?? CategoryProductApiService(),
        _cache = cache ?? ApiResponseCache.instance;

  final CategoryProductApiService _apiService;
  final ApiResponseCache _cache;

  @override
  Future<List<SubCategoryModel>> fetchSubCategories(
    String categoryId, {
    CancelToken? cancelToken,
  }) {
    return _cache.getOrFetch<List<SubCategoryModel>>(
      key: 'cat_sub_$categoryId',
      ttl: AppEnv.defaultCacheTtl,
      fetcher: () => _apiService.getCategorySubCategories(
        categoryId: categoryId,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<List<CategoryBrandModel>> fetchShopByBrands(
    String categoryId, {
    CancelToken? cancelToken,
  }) async {
    final meta = await fetchFiltersMetadata(
      categoryId,
      cancelToken: cancelToken,
    );
    return meta.brands
        .map(
          (b) => CategoryBrandModel(
            id: b.value,
            name: b.label,
            shortTag: b.label,
          ),
        )
        .toList();
  }

  @override
  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
    CancelToken? cancelToken,
  }) {
    final key = 'cat_filters_${categoryId}_${subCategoryId ?? ''}';
    return _cache.getOrFetch<CategoryFiltersMetadata>(
      key: key,
      ttl: AppEnv.defaultCacheTtl,
      fetcher: () => _apiService.getCategoryFilters(
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
    CancelToken? cancelToken,
  }) {
    return _apiService.getCategoryProducts(
      categoryId: categoryId,
      subCategoryId: subCategoryId,
      filters: filters,
      page: page,
      limit: limit,
      cancelToken: cancelToken,
    );
  }
}

class MockCategoryProductRepository implements CategoryProductRepository {
  MockCategoryProductRepository({
    this.simulatedLatency = const Duration(milliseconds: 120),
  });

  final Duration simulatedLatency;

  static String normalizeCategoryKey(String categoryId, [String? categoryName]) {
    final combined = '$categoryId ${categoryName ?? ''}'.toLowerCase();
    if (combined.contains('chicken') ||
        combined.contains('meat') ||
        combined.contains('fish')) {
      return 'chicken_meat_fish';
    }
    if (combined.contains('vegetable') || combined.contains('fruit')) {
      return 'vegetables_fruits';
    }
    if (combined.contains('dairy') ||
        combined.contains('bread') ||
        combined.contains('egg')) {
      return 'dairy_bread';
    }
    if (combined.contains('chips') ||
        combined.contains('namkeen') ||
        combined.contains('snack') ||
        combined.contains('chocolate')) {
      return 'snacks_chips';
    }
    if (combined.contains('drink') ||
        combined.contains('juice') ||
        combined.contains('tea') ||
        combined.contains('coffee')) {
      return 'drinks_juices';
    }
    if (combined.contains('beauty') ||
        combined.contains('skin') ||
        combined.contains('hair') ||
        combined.contains('bath') ||
        combined.contains('pharma')) {
      return 'beauty_personal_care';
    }
    return combined
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  IconData _resolveSubCategoryIcon(String key) {
    switch (key) {
      case 'set_meal':
        return Icons.set_meal_outlined;
      case 'kebab_dining':
        return Icons.kebab_dining_outlined;
      case 'water':
        return Icons.water_outlined;
      case 'fastfood':
        return Icons.fastfood_outlined;
      case 'egg':
        return Icons.egg_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Future<List<SubCategoryModel>> fetchSubCategories(
    String categoryId, {
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) return const [];

    final key = normalizeCategoryKey(categoryId);
    final rawList = mockSubCategoriesByCategoryJson[key] ??
        mockSubCategoriesByCategoryJson['default'] ??
        const [];
    return rawList.map((raw) {
      final iconKey = (raw['fallbackIconKey'] ?? '').toString();
      return SubCategoryModel(
        id: (raw['id'] ?? '').toString(),
        categoryId: (raw['categoryId'] ?? categoryId).toString(),
        name: (raw['name'] ?? '').toString(),
        imageUrl: (raw['imageUrl'] ?? '').toString(),
        fallbackIcon: _resolveSubCategoryIcon(iconKey),
      );
    }).toList();
  }

  @override
  Future<List<CategoryBrandModel>> fetchShopByBrands(
    String categoryId, {
    CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) return const [];
    final key = normalizeCategoryKey(categoryId);
    final rawBrands = mockBrandsByCategoryJson[key];
    if (rawBrands != null) {
      return rawBrands
          .map(
            (b) => CategoryBrandModel(
              id: (b['id'] ?? '').toString(),
              name: (b['name'] ?? '').toString(),
              shortTag: (b['shortTag'] ?? '').toString(),
              backgroundColor: parsePromoColor(
                b['backgroundColor'],
                const Color(0xFFFFFFFF),
              ),
              accentColor: parsePromoColor(
                b['accentColor'],
                const Color(0xFF1F2937),
              ),
            ),
          )
          .toList();
    }

    final products = _buildCatalogForCategory(categoryId, categoryId);
    final seen = <String>{};
    const palette = [
      (Color(0xFFFFFFFF), Color(0xFF1E3A8A)),
      (Color(0xFF0C831F), Color(0xFFFFFFFF)),
      (Color(0xFF111827), Color(0xFFFFFFFF)),
      (Color(0xFFFFFFFF), Color(0xFFB45309)),
    ];
    final brands = <CategoryBrandModel>[];
    for (final p in products) {
      if (seen.add(p.brandName)) {
        final pair = palette[brands.length % palette.length];
        brands.add(
          CategoryBrandModel(
            id: p.brandName,
            name: p.brandName,
            shortTag: p.brandName.toUpperCase(),
            backgroundColor: pair.$1,
            accentColor: pair.$2,
          ),
        );
      }
    }
    return brands;
  }

  @override
  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
    CancelToken? cancelToken,
  }) async {
    if (cancelToken?.isCancelled == true) {
      return const CategoryFiltersMetadata(
        availableTabs: FilterCategoryTab.values,
        quantities: [],
        brands: [],
        priceRanges: [],
        cutTypes: [],
        boneContents: [],
        skinContents: [],
        pricePer100gRanges: [],
        types: [],
      );
    }

    final allProducts = _buildCatalogForCategory(categoryId, categoryId);
    final scoped = (subCategoryId == null ||
            subCategoryId.isEmpty ||
            subCategoryId == 'all')
        ? allProducts
        : allProducts
            .where((p) => p.subCategoryId == subCategoryId)
            .toList();
    final source = scoped.isNotEmpty ? scoped : allProducts;

    List<FilterFacetOption> buildFacet(
      String Function(CategoryProductItem) pick,
    ) {
      final counts = <String, int>{};
      for (final item in source) {
        final val = pick(item);
        counts[val] = (counts[val] ?? 0) + 1;
      }
      return counts.entries
          .map(
            (e) => FilterFacetOption(value: e.key, label: e.key, count: e.value),
          )
          .toList();
    }

    return CategoryFiltersMetadata(
      availableTabs: FilterCategoryTab.values,
      quantities: buildFacet((p) => p.quantityBucket),
      brands: buildFacet((p) => p.brandName),
      priceRanges: mockPriceRangesJson
          .map((e) => FilterFacetOption.fromJson(e))
          .toList(),
      cutTypes: buildFacet((p) => p.cutType),
      boneContents: buildFacet((p) => p.boneContent),
      skinContents: buildFacet((p) => p.skinContent),
      pricePer100gRanges: mockPricePer100gRangesJson
          .map((e) => FilterFacetOption.fromJson(e))
          .toList(),
      types: buildFacet((p) => p.productType),
    );
  }

  @override
  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) {
      return PaginatedCategoryProductsResponse(
        items: const [],
        page: page,
        limit: limit,
        totalCount: 0,
        hasMore: false,
      );
    }

    var results = _buildCatalogForCategory(
      categoryId,
      categoryName ?? categoryId,
    );

    if (subCategoryId != null &&
        subCategoryId.isNotEmpty &&
        subCategoryId != 'all') {
      results = results.where((p) => p.subCategoryId == subCategoryId).toList();
    }

    if (filters.quantities.isNotEmpty) {
      results = results
          .where((p) => filters.quantities.contains(p.quantityBucket))
          .toList();
    }
    if (filters.brands.isNotEmpty) {
      results =
          results.where((p) => filters.brands.contains(p.brandName)).toList();
    }
    if (filters.priceRanges.isNotEmpty) {
      results = results.where((p) {
        for (final bucket in filters.priceRanges) {
          if (bucket == 'under_100' && p.offerPrice < 100) return true;
          if (bucket == '100_200' &&
              p.offerPrice >= 100 &&
              p.offerPrice <= 200) {
            return true;
          }
          if (bucket == '200_350' &&
              p.offerPrice > 200 &&
              p.offerPrice <= 350) {
            return true;
          }
          if (bucket == 'above_350' && p.offerPrice > 350) return true;
        }
        return false;
      }).toList();
    }
    if (filters.cutTypes.isNotEmpty) {
      results =
          results.where((p) => filters.cutTypes.contains(p.cutType)).toList();
    }
    if (filters.boneContents.isNotEmpty) {
      results = results
          .where((p) => filters.boneContents.contains(p.boneContent))
          .toList();
    }
    if (filters.skinContents.isNotEmpty) {
      results = results
          .where((p) => filters.skinContents.contains(p.skinContent))
          .toList();
    }
    if (filters.pricePer100gRanges.isNotEmpty) {
      results = results.where((p) {
        for (final bucket in filters.pricePer100gRanges) {
          if (bucket == 'under_30' && p.pricePer100g < 30) return true;
          if (bucket == '30_50' && p.pricePer100g >= 30 && p.pricePer100g <= 50) {
            return true;
          }
          if (bucket == 'above_50' && p.pricePer100g > 50) return true;
        }
        return false;
      }).toList();
    }
    if (filters.types.isNotEmpty) {
      results =
          results.where((p) => filters.types.contains(p.productType)).toList();
    }

    switch (filters.sortBy) {
      case SortOption.relevance:
        break;
      case SortOption.priceLowToHigh:
        results.sort((a, b) => a.offerPrice.compareTo(b.offerPrice));
        break;
      case SortOption.priceHighToLow:
        results.sort((a, b) => b.offerPrice.compareTo(a.offerPrice));
        break;
      case SortOption.ratingHighToLow:
        results.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.discountHighToLow:
        results.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      case SortOption.pricePer100gLowToHigh:
        results.sort((a, b) => a.pricePer100g.compareTo(b.pricePer100g));
        break;
    }

    final totalCount = results.length;
    final start = (page - 1) * limit;
    if (start >= totalCount) {
      return PaginatedCategoryProductsResponse(
        items: const [],
        page: page,
        limit: limit,
        totalCount: totalCount,
        hasMore: false,
      );
    }

    final end = (start + limit).clamp(0, totalCount);
    final pagedItems = results.sublist(start, end);

    return PaginatedCategoryProductsResponse(
      items: pagedItems,
      page: page,
      limit: limit,
      totalCount: totalCount,
      hasMore: end < totalCount,
    );
  }

  List<CategoryProductItem> _buildCatalogForCategory(
    String categoryId,
    String categoryName,
  ) {
    final key = normalizeCategoryKey(categoryId, categoryName);
    final jsonList = mockCategoryProductsJson[key];
    if (jsonList != null) {
      return jsonList.map((e) => CategoryProductItem.fromJson(e)).toList();
    }
    return _buildGenericCatalog(categoryId, categoryName);
  }

  List<CategoryProductItem> _buildGenericCatalog(
    String categoryId,
    String categoryName,
  ) {
    final cleanName = categoryName.replaceAll('\n', ' ').trim();
    return List.generate(8, (i) {
      final mrp = 120.0 + (i * 35);
      final price = (mrp * 0.86).roundToDouble();
      final weight = mockGenericBucketsJson[i % mockGenericBucketsJson.length];
      final per100 = double.parse((price / 4.5).toStringAsFixed(1));
      return CategoryProductItem(
        id: '${categoryId}_item_$i',
        categoryId: categoryId,
        subCategoryId:
            i < 4 ? 'bestsellers' : (i % 2 == 0 ? 'combos' : 'organic'),
        title: '$cleanName Signature Pack #${i + 1}',
        brandName: mockGenericBrandsJson[i % mockGenericBrandsJson.length],
        weightLabel: weight,
        piecesLabel: i.isOdd ? '${4 + i} units' : null,
        mrp: mrp,
        offerPrice: price,
        unitPriceLabel: '₹$per100/100 g',
        pricePer100g: per100,
        isVeg: true,
        nutritionTags: [
          NutritionTag(label: '${120 + i * 10} kcal / 100g'),
          NutritionTag(label: '${6 + i}g Protein / 100g'),
        ],
        rating: 4.5 + (i % 4) * 0.1,
        reviewCount: 2400 + i * 870,
        deliveryMinutes: 14 + (i % 4),
        lowStockLeft: i == 1 ? 3 : null,
        cutType: i.isEven ? 'Classic Pack' : 'Family Pack',
        boneContent: 'Not Applicable',
        skinContent: 'Sealed Pack',
        productType: i.isEven ? 'Premium' : 'Organic',
        quantityBucket: weight,
        variants: i == 1
            ? [
                VariantOption(
                  id: 'std',
                  label: weight,
                  weightLabel: weight,
                  mrp: mrp,
                  price: price,
                  unitPriceLabel: '₹$per100/100 g',
                ),
                VariantOption(
                  id: 'xl',
                  label: '1 kg Value',
                  weightLabel: '1 kg',
                  mrp: mrp * 1.8,
                  price: price * 1.7,
                  unitPriceLabel: '₹${(per100 * 0.9).toStringAsFixed(1)}/100 g',
                ),
              ]
            : const [],
        images: [
          mockGenericCatalogImagesJson[i % mockGenericCatalogImagesJson.length],
          mockGenericCatalogImagesJson[
              (i + 1) % mockGenericCatalogImagesJson.length],
        ],
      );
    });
  }
}
