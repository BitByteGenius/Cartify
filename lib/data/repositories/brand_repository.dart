import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_brand_storefront_payload.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

BrandStorefrontModel _parseBrandStorefrontInIsolate(Map<String, dynamic> raw) {
  return BrandStorefrontModel.fromJson(raw);
}

List<BrandProductCardModel> _parseBrandProductsInIsolate(List<dynamic> rawList) {
  return rawList
      .whereType<Map>()
      .map(
        (e) => BrandProductCardModel.fromJson(Map<String, dynamic>.from(e)),
      )
      .toList(growable: false);
}

/// Abstract API/Mock repository contract for the Flagship Brand Storefront.
abstract class BrandRepository {
  BrandStorefrontModel? getCachedStorefrontSync(
    String brandId, {
    BrandModel? seedBrand,
  });

  Future<BrandStorefrontModel> fetchStorefront(
    String brandId, {
    BrandModel? seedBrand,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<BrandProductsPageResult> fetchBrandProducts({
    required String brandId,
    BrandModel? seedBrand,
    String aisleId = 'all',
    String sortKey = 'popular',
    FilterState? filters,
    Set<String> quickChipKeys = const {},
    String searchQuery = '',
    int page = 1,
    int limit = 10,
    CancelToken? cancelToken,
  });

  Future<bool> toggleFollowBrand(
    String brandId, {
    required bool follow,
    CancelToken? cancelToken,
  });
}

class BrandRepositoryProvider {
  BrandRepositoryProvider._();

  static BrandRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockBrandRepository();
    }
    return RemoteBrandRepository(apiClient ?? ApiClient.instance);
  }
}

class MockBrandRepository implements BrandRepository {
  MockBrandRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;
  final Map<String, BrandStorefrontModel> _storefrontCache = {};
  final Map<String, List<BrandProductCardModel>> _catalogCache = {};
  final Map<String, bool> _followState = {};

  String _cacheKey(String brandId, BrandModel? seedBrand) =>
      '${brandId}_${seedBrand?.name ?? ''}';

  List<BrandProductCardModel> _catalogFor(
    String brandId, {
    BrandModel? seedBrand,
  }) {
    final key = _cacheKey(brandId, seedBrand);
    return _catalogCache.putIfAbsent(key, () {
      final raw = buildMockBrandCatalogCardsJson(
        brandId: brandId,
        brandName: seedBrand?.name ?? '',
        brandLogo: seedBrand?.image ?? '',
      );
      return raw
          .map(BrandProductCardModel.fromJson)
          // Enforce strict brandId == activeBrandId isolation
          .where((item) => item.brandId == brandId || brandId.isEmpty)
          .toList(growable: false);
    });
  }

  @override
  BrandStorefrontModel? getCachedStorefrontSync(
    String brandId, {
    BrandModel? seedBrand,
  }) {
    if (simulatedLatency > Duration.zero) return null;
    final key = _cacheKey(brandId, seedBrand);
    final cached = _storefrontCache.putIfAbsent(
      key,
      () => BrandStorefrontModel.fromJson(
        buildMockBrandStorefrontJson(
          brandId: brandId,
          seedBrand: seedBrand,
        ),
      ),
    );
    final followed = _followState[brandId];
    if (followed != null) {
      return cached.copyWith(
        profile: BrandProfileModel(
          id: cached.profile.id,
          name: cached.profile.name,
          logoUrl: cached.profile.logoUrl,
          heroClusterImageUrl: cached.profile.heroClusterImageUrl,
          isVerified: cached.profile.isVerified,
          tagline: cached.profile.tagline,
          rating: cached.profile.rating,
          totalRatingsCount: cached.profile.totalRatingsCount,
          totalPicksCount: cached.profile.totalPicksCount,
          etaMinutes: cached.profile.etaMinutes,
          supportsFollow: cached.profile.supportsFollow,
          isFollowing: followed,
          originStory: cached.profile.originStory,
          trustBadges: cached.profile.trustBadges,
          ratingDistribution: cached.profile.ratingDistribution,
        ),
      );
    }
    return cached;
  }

  @override
  Future<BrandStorefrontModel> fetchStorefront(
    String brandId, {
    BrandModel? seedBrand,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiConstants.brandStorefront(brandId)),
        type: DioExceptionType.cancel,
      );
    }
    final key = _cacheKey(brandId, seedBrand);
    if (forceRefresh) {
      _storefrontCache.remove(key);
      _catalogCache.remove(key);
    }
    return _storefrontCache.putIfAbsent(
      key,
      () => BrandStorefrontModel.fromJson(
        buildMockBrandStorefrontJson(
          brandId: brandId,
          seedBrand: seedBrand,
        ),
      ),
    );
  }

  @override
  Future<BrandProductsPageResult> fetchBrandProducts({
    required String brandId,
    BrandModel? seedBrand,
    String aisleId = 'all',
    String sortKey = 'popular',
    FilterState? filters,
    Set<String> quickChipKeys = const {},
    String searchQuery = '',
    int page = 1,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) {
      return BrandProductsPageResult(
        products: const [],
        page: page,
        hasMore: false,
        totalCount: 0,
      );
    }

    final allItems = _catalogFor(brandId, seedBrand: seedBrand);
    final q = searchQuery.trim().toLowerCase();

    var filtered = allItems.where((card) {
      // Strict brand isolation check
      if (brandId.isNotEmpty && card.brandId != brandId) {
        return false;
      }
      if (aisleId.isNotEmpty && aisleId != 'all') {
        if (!card.aisleIds.contains(aisleId)) return false;
      }
      if (q.isNotEmpty) {
        final inTitle = card.product.title.toLowerCase().contains(q);
        final inUnit = card.unitLabel.toLowerCase().contains(q);
        final inTag = card.microTag.toLowerCase().contains(q);
        final inDesc = (card.product.description ?? '').toLowerCase().contains(q);
        if (!inTitle && !inUnit && !inTag && !inDesc) return false;
      }
      if (quickChipKeys.contains('discount_15') && card.discountPercent < 15) {
        return false;
      }
      if (quickChipKeys.contains('discount_19') && card.discountPercent < 19) {
        return false;
      }
      if (quickChipKeys.contains('organic')) {
        final isOrg = card.product.title.toLowerCase().contains('organic') ||
            card.microTag.toLowerCase().contains('organic');
        if (!isOrg) return false;
      }
      if (quickChipKeys.contains('under_99') && card.sellingPrice > 99.0) {
        return false;
      }
      if (quickChipKeys.contains('pack_size')) {
        final isLarge = card.hasMultipleVariants ||
            card.unitLabel.contains('kg') ||
            card.unitLabel.contains('1 L') ||
            card.unitLabel.toLowerCase().contains('pack');
        if (!isLarge) return false;
      }
      if (quickChipKeys.contains('bestsellers') && card.rating < 4.7) {
        return false;
      }

      if (filters != null && !filters.isDefault) {
        if (filters.quantities.isNotEmpty) {
          final unitLower = card.unitLabel.toLowerCase();
          final ok = filters.quantities.any((qty) {
            final qL = qty.toLowerCase();
            return unitLower.contains(qL) ||
                (qL.contains('500') && unitLower.contains('500')) ||
                (qL.contains('1 kg') && unitLower.contains('kg'));
          });
          if (!ok) return false;
        }
        if (filters.priceRanges.isNotEmpty) {
          final ok = filters.priceRanges.any((range) {
            if (range.contains('100') && card.sellingPrice <= 100) return true;
            if (range.contains('101') &&
                card.sellingPrice > 100 &&
                card.sellingPrice <= 250) {
              return true;
            }
            if (range.contains('251') &&
                card.sellingPrice > 250 &&
                card.sellingPrice <= 500) {
              return true;
            }
            if (range.contains('500+') && card.sellingPrice > 500) return true;
            return false;
          });
          if (!ok) return false;
        }
      }
      return true;
    }).toList();

    final effectiveSort = _resolveSortKey(sortKey, filters?.sortBy);
    switch (effectiveSort) {
      case 'price_asc':
        filtered.sort((a, b) => a.sellingPrice.compareTo(b.sellingPrice));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.sellingPrice.compareTo(a.sellingPrice));
        break;
      case 'discount_desc':
        filtered.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      case 'rating_desc':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'unit_price_asc':
        filtered.sort((a, b) {
          final ua = _extractUnitPrice(a);
          final ub = _extractUnitPrice(b);
          return ua.compareTo(ub);
        });
        break;
      default:
        filtered.sort(
          (a, b) => (b.product.isFeatured == true ? 1 : 0)
              .compareTo(a.product.isFeatured == true ? 1 : 0),
        );
    }

    final totalCount = filtered.length;
    final start = (page - 1) * limit;
    if (start >= totalCount) {
      return BrandProductsPageResult(
        products: const [],
        page: page,
        hasMore: false,
        totalCount: totalCount,
      );
    }
    final end = (start + limit) > totalCount ? totalCount : start + limit;
    return BrandProductsPageResult(
      products: filtered.sublist(start, end),
      page: page,
      hasMore: end < totalCount,
      totalCount: totalCount,
    );
  }

  String _resolveSortKey(String explicitKey, SortOption? sheetSort) {
    if (sheetSort == null || sheetSort == SortOption.relevance) {
      return explicitKey;
    }
    switch (sheetSort) {
      case SortOption.priceLowToHigh:
        return 'price_asc';
      case SortOption.priceHighToLow:
        return 'price_desc';
      case SortOption.discountHighToLow:
        return 'discount_desc';
      case SortOption.ratingHighToLow:
        return 'rating_desc';
      case SortOption.pricePer100gLowToHigh:
        return 'unit_price_asc';
      case SortOption.relevance:
        return explicitKey;
    }
  }

  double _extractUnitPrice(BrandProductCardModel card) {
    final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(card.unitComparisonLabel);
    if (m != null) {
      return double.tryParse(m.group(1) ?? '') ?? card.sellingPrice;
    }
    return card.sellingPrice;
  }

  @override
  Future<bool> toggleFollowBrand(
    String brandId, {
    required bool follow,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _followState[brandId] = follow;
    return follow;
  }
}

class RemoteBrandRepository implements BrandRepository {
  RemoteBrandRepository(this._client);

  final ApiClient _client;

  @override
  BrandStorefrontModel? getCachedStorefrontSync(
    String brandId, {
    BrandModel? seedBrand,
  }) =>
      null;

  @override
  Future<BrandStorefrontModel> fetchStorefront(
    String brandId, {
    BrandModel? seedBrand,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<BrandStorefrontModel>(
      cacheKey: 'brand_storefront_${brandId}_v1',
      path: ApiConstants.brandStorefront(brandId),
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) async {
        final map = data is Map<String, dynamic>
            ? data
            : (data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{});
        final payload = map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;
        return compute(_parseBrandStorefrontInIsolate, payload);
      },
    );
  }

  @override
  Future<BrandProductsPageResult> fetchBrandProducts({
    required String brandId,
    BrandModel? seedBrand,
    String aisleId = 'all',
    String sortKey = 'popular',
    FilterState? filters,
    Set<String> quickChipKeys = const {},
    String searchQuery = '',
    int page = 1,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    final res = await _client.get(
      ApiConstants.brandProducts(brandId),
      queryParameters: {
        'aisleId': aisleId,
        'sort': sortKey,
        if (searchQuery.trim().isNotEmpty) 'q': searchQuery.trim(),
        if (quickChipKeys.isNotEmpty) 'chips': quickChipKeys.join(','),
        if (filters != null && !filters.isDefault)
          'filters': {
            'sortBy': filters.sortBy.name,
            if (filters.quantities.isNotEmpty)
              'quantities': filters.quantities.join(','),
            if (filters.priceRanges.isNotEmpty)
              'priceRanges': filters.priceRanges.join(','),
          },
        'page': page,
        'limit': limit,
      },
      cancelToken: cancelToken,
    );
    final raw = res.data;
    final map = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    final list = (map['products'] ?? map['data'] ?? const []) as List<dynamic>;
    final parsed = list.length >= 15
        ? await compute(_parseBrandProductsInIsolate, list)
        : _parseBrandProductsInIsolate(list);
    // Strict client-side brandId guard as second safety layer
    final isolated = parsed
        .where((item) => item.brandId.isEmpty || item.brandId == brandId)
        .toList(growable: false);
    final total = int.tryParse('${map['totalCount'] ?? isolated.length}') ??
        isolated.length;
    final hasMore = map['hasMore'] == true || isolated.length >= limit;
    return BrandProductsPageResult(
      products: isolated,
      page: page,
      hasMore: hasMore,
      totalCount: total,
    );
  }

  @override
  Future<bool> toggleFollowBrand(
    String brandId, {
    required bool follow,
    CancelToken? cancelToken,
  }) async {
    final res = await _client.post(
      ApiConstants.brandFollowToggle(brandId),
      data: {'follow': follow},
      cancelToken: cancelToken,
    );
    if (res.data is Map) {
      return (res.data as Map)['isFollowing'] == true;
    }
    return follow;
  }
}
