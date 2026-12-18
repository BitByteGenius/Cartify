import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_wishlist_payload.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

List<WishlistItemModel> _parseWishlistItemsInIsolate(List<dynamic> raw) {
  return raw
      .whereType<Map>()
      .map((e) => WishlistItemModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);
}

List<WishlistCollectionModel> _parseCollectionsInIsolate(List<dynamic> raw) {
  return raw
      .whereType<Map>()
      .map(
        (e) => WishlistCollectionModel.fromJson(Map<String, dynamic>.from(e)),
      )
      .toList(growable: false);
}

/// Abstract repository for the API-driven Wishlist & Smart Shopping Lists Hub.
/// Switching between Mock and live REST APIs requires toggling only `AppEnv.useMockApi`.
abstract class WishlistRepository {
  Future<WishlistFeedResponse> fetchHubFeed({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<WishlistPageResult> fetchItemsPage({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    CancelToken? cancelToken,
  });

  Future<List<WishlistCollectionModel>> fetchCollections({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<bool> toggleWishlist(
    String productId, {
    required bool save,
    WishlistItemModel? seedItem,
    CancelToken? cancelToken,
  });

  Future<WishlistCollectionModel> createCollection({
    required String name,
    required String iconKey,
    required Color accentColor,
    CancelToken? cancelToken,
  });

  Future<WishlistCollectionModel> renameCollection({
    required String collectionId,
    required String name,
    String? iconKey,
    Color? accentColor,
    CancelToken? cancelToken,
  });

  Future<void> deleteCollection(
    String collectionId, {
    CancelToken? cancelToken,
  });

  Future<void> moveItemsToCollections({
    required List<String> productIds,
    required List<String> targetCollectionIds,
    CancelToken? cancelToken,
  });

  Future<int> bulkAddToCart({
    required List<String> productIds,
    CancelToken? cancelToken,
  });

  Future<void> notifyBackInStock(
    String productId, {
    CancelToken? cancelToken,
  });

  Future<List<WishlistItemModel>> fetchSuggestions({
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  });

  Future<List<WishlistItemModel>> fetchSwapAlternatives(
    WishlistItemModel oosItem, {
    CancelToken? cancelToken,
  });
}

class WishlistRepositoryProvider {
  WishlistRepositoryProvider._();

  static WishlistRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockWishlistRepository();
    }
    return RemoteWishlistRepository(apiClient ?? ApiClient.instance);
  }
}

/// Rich, stateful mock implementation backing offline dev, QA & widget tests.
class MockWishlistRepository implements WishlistRepository {
  MockWishlistRepository() {
    _collections = mockWishlistCollectionsJson
        .map((e) => WishlistCollectionModel.fromJson(e))
        .toList();
    _items = mockWishlistItemsJson
        .map((e) => WishlistItemModel.fromJson(e))
        .toList();
    _buyAgain = mockWishlistBuyAgainJson
        .map((e) => WishlistItemModel.fromJson(e))
        .toList();
    _paired = mockWishlistPairedJson
        .map((e) => WishlistItemModel.fromJson(e))
        .toList();
    _recomputeCollectionCounts();
  }

  late final List<WishlistCollectionModel> _collections;
  late final List<WishlistItemModel> _items;
  late final List<WishlistItemModel> _buyAgain;
  late final List<WishlistItemModel> _paired;
  final Set<String> _notifiedIds = <String>{};

  void _recomputeCollectionCounts() {
    for (var i = 0; i < _collections.length; i++) {
      final col = _collections[i];
      final matched = col.id == 'all'
          ? _items
          : _items.where((it) => it.collectionIds.contains(col.id)).toList();
      final previews = matched
          .map((e) => e.activeImage)
          .where((u) => u.isNotEmpty)
          .take(3)
          .toList(growable: false);
      _collections[i] = col.copyWith(
        itemCount: matched.length,
        previewImages: previews,
      );
    }
  }

  List<WishlistItemModel> _filterAndSort({
    required String collectionId,
    required Set<String> filterKeys,
    required String sortKey,
    required String categoryId,
    required String query,
  }) {
    var result = _items.where((item) {
      if (collectionId.isNotEmpty &&
          collectionId != 'all' &&
          !item.collectionIds.contains(collectionId)) {
        return false;
      }
      if (filterKeys.contains('in_stock') && item.isOutOfStock) {
        return false;
      }
      if (filterKeys.contains('price_dropped') && !item.hasPriceDrop) {
        return false;
      }
      if (filterKeys.contains('offers') &&
          item.selectedVariant.discountPercent <= 0 &&
          !item.hasPriceDrop) {
        return false;
      }
      if (categoryId.isNotEmpty && item.categoryId != categoryId) {
        return false;
      }
      if (query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final matches = item.title.toLowerCase().contains(q) ||
            item.brandName.toLowerCase().contains(q) ||
            item.categoryLabel.toLowerCase().contains(q) ||
            item.optionalNote.toLowerCase().contains(q);
        if (!matches) return false;
      }
      return true;
    }).toList();

    switch (sortKey) {
      case 'price_asc':
        result.sort(
          (a, b) => a.selectedVariant.price.compareTo(b.selectedVariant.price),
        );
        break;
      case 'price_desc':
        result.sort(
          (a, b) => b.selectedVariant.price.compareTo(a.selectedVariant.price),
        );
        break;
      case 'price_drop_desc':
        result.sort(
          (a, b) => b.priceDropAmount.compareTo(a.priceDropAmount),
        );
        break;
      case 'discount_desc':
        result.sort(
          (a, b) => b.selectedVariant.discountPercent
              .compareTo(a.selectedVariant.discountPercent),
        );
        break;
      case 'most_bought':
        result.sort(
          (a, b) => b.popularityScore.compareTo(a.popularityScore),
        );
        break;
      case 'recent':
      default:
        result.sort((a, b) => b.savedAt.compareTo(a.savedAt));
        break;
    }
    return result;
  }

  @override
  Future<WishlistFeedResponse> fetchHubFeed({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final page = await fetchItemsPage(
      collectionId: collectionId,
      filterKeys: filterKeys,
      sortKey: sortKey,
      categoryId: categoryId,
      query: query,
      cursor: cursor,
      limit: limit,
      cancelToken: cancelToken,
    );

    return WishlistFeedResponse(
      collections: List<WishlistCollectionModel>.unmodifiable(_collections),
      items: page.items,
      summary: page.summary,
      uiLabels: WishlistUiLabels.fromJson(mockWishlistUiLabelsJson),
      sortOptions: mockWishlistSortOptionsJson
          .map(WishlistSortOption.fromJson)
          .toList(growable: false),
      buyAgain: List<WishlistItemModel>.unmodifiable(_buyAgain),
      pairedWithSaved: List<WishlistItemModel>.unmodifiable(_paired),
      nextCursor: page.nextCursor,
      hasMore: page.hasMore,
    );
  }

  @override
  Future<WishlistPageResult> fetchItemsPage({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    final filtered = _filterAndSort(
      collectionId: collectionId,
      filterKeys: filterKeys,
      sortKey: sortKey,
      categoryId: categoryId,
      query: query,
    );

    final start = int.tryParse(cursor) ?? 0;
    final safeStart = start.clamp(0, filtered.length);
    final end = (safeStart + limit).clamp(safeStart, filtered.length);
    final slice = filtered.sublist(safeStart, end);
    final hasMore = end < filtered.length;

    return WishlistPageResult(
      items: slice,
      summary: WishlistSummaryModel.fromItems(filtered),
      nextCursor: hasMore ? '$end' : '',
      hasMore: hasMore,
    );
  }

  @override
  Future<List<WishlistCollectionModel>> fetchCollections({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    _recomputeCollectionCounts();
    return List<WishlistCollectionModel>.unmodifiable(_collections);
  }

  @override
  Future<bool> toggleWishlist(
    String productId, {
    required bool save,
    WishlistItemModel? seedItem,
    CancelToken? cancelToken,
  }) async {
    final idx = _items.indexWhere((e) => e.productId == productId);
    if (!save) {
      if (idx >= 0) _items.removeAt(idx);
      _recomputeCollectionCounts();
      return false;
    }

    if (idx >= 0) {
      return true;
    }

    if (seedItem != null) {
      _items.insert(0, seedItem);
    } else {
      final candidate = [..._buyAgain, ..._paired]
          .where((e) => e.productId == productId)
          .firstOrNull;
      if (candidate != null) {
        _items.insert(0, candidate);
      }
    }
    _recomputeCollectionCounts();
    return true;
  }

  @override
  Future<WishlistCollectionModel> createCollection({
    required String name,
    required String iconKey,
    required Color accentColor,
    CancelToken? cancelToken,
  }) async {
    final col = WishlistCollectionModel(
      id: 'col_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      iconKey: iconKey,
      accentColor: accentColor,
      itemCount: 0,
      isSystem: false,
    );
    _collections.add(col);
    return col;
  }

  @override
  Future<WishlistCollectionModel> renameCollection({
    required String collectionId,
    required String name,
    String? iconKey,
    Color? accentColor,
    CancelToken? cancelToken,
  }) async {
    final idx = _collections.indexWhere((c) => c.id == collectionId);
    if (idx < 0) {
      throw StateError('Collection $collectionId not found');
    }
    final updated = _collections[idx].copyWith(
      name: name.trim(),
      iconKey: iconKey,
      accentColor: accentColor,
    );
    _collections[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteCollection(
    String collectionId, {
    CancelToken? cancelToken,
  }) async {
    _collections.removeWhere((c) => c.id == collectionId && !c.isSystem);
    for (var i = 0; i < _items.length; i++) {
      final cols =
          _items[i].collectionIds.where((id) => id != collectionId).toList();
      if (!cols.contains('all')) cols.insert(0, 'all');
      _items[i] = _items[i].copyWith(collectionIds: cols);
    }
    _recomputeCollectionCounts();
  }

  @override
  Future<void> moveItemsToCollections({
    required List<String> productIds,
    required List<String> targetCollectionIds,
    CancelToken? cancelToken,
  }) async {
    final idSet = productIds.toSet();
    final nextCols = <String>{'all', ...targetCollectionIds}.toList();
    for (var i = 0; i < _items.length; i++) {
      if (idSet.contains(_items[i].productId)) {
        _items[i] = _items[i].copyWith(collectionIds: nextCols);
      }
    }
    _recomputeCollectionCounts();
  }

  @override
  Future<int> bulkAddToCart({
    required List<String> productIds,
    CancelToken? cancelToken,
  }) async {
    final idSet = productIds.toSet();
    return _items
        .where((e) => idSet.contains(e.productId) && e.isInStock)
        .length;
  }

  @override
  Future<void> notifyBackInStock(
    String productId, {
    CancelToken? cancelToken,
  }) async {
    _notifiedIds.add(productId);
  }

  @override
  Future<List<WishlistItemModel>> fetchSuggestions({
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    final src = type == 'paired_with_saved' ? _paired : _buyAgain;
    return src.take(limit).toList(growable: false);
  }

  @override
  Future<List<WishlistItemModel>> fetchSwapAlternatives(
    WishlistItemModel oosItem, {
    CancelToken? cancelToken,
  }) async {
    final allSuggestions = [..._paired, ..._buyAgain];
    final sameCategory = allSuggestions
        .where((e) => e.categoryId == oosItem.categoryId && e.isInStock)
        .toList();
    if (sameCategory.isNotEmpty) return sameCategory;
    return allSuggestions.where((e) => e.isInStock).take(3).toList();
  }
}

/// Live REST API repository wired to [ApiClient] endpoints.
class RemoteWishlistRepository implements WishlistRepository {
  RemoteWishlistRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<WishlistFeedResponse> fetchHubFeed({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final results = await Future.wait([
      fetchCollections(forceRefresh: forceRefresh, cancelToken: cancelToken),
      fetchItemsPage(
        collectionId: collectionId,
        filterKeys: filterKeys,
        sortKey: sortKey,
        categoryId: categoryId,
        query: query,
        cursor: cursor,
        limit: limit,
        cancelToken: cancelToken,
      ),
      fetchSuggestions(type: 'buy_again', cancelToken: cancelToken),
      fetchSuggestions(type: 'paired_with_saved', cancelToken: cancelToken),
    ]);

    return WishlistFeedResponse(
      collections: results[0] as List<WishlistCollectionModel>,
      items: (results[1] as WishlistPageResult).items,
      summary: (results[1] as WishlistPageResult).summary,
      uiLabels: WishlistUiLabels.fromJson(mockWishlistUiLabelsJson),
      sortOptions: mockWishlistSortOptionsJson
          .map(WishlistSortOption.fromJson)
          .toList(growable: false),
      buyAgain: results[2] as List<WishlistItemModel>,
      pairedWithSaved: results[3] as List<WishlistItemModel>,
      nextCursor: (results[1] as WishlistPageResult).nextCursor,
      hasMore: (results[1] as WishlistPageResult).hasMore,
    );
  }

  @override
  Future<WishlistPageResult> fetchItemsPage({
    String collectionId = 'all',
    Set<String> filterKeys = const {},
    String sortKey = 'recent',
    String categoryId = '',
    String query = '',
    String cursor = '',
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.wishlistItems,
      queryParameters: {
        'collectionId': collectionId,
        if (filterKeys.isNotEmpty) 'filter': filterKeys.join(','),
        'sort': sortKey,
        if (categoryId.isNotEmpty) 'categoryId': categoryId,
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit,
      },
      cancelToken: cancelToken,
    );

    final data = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    final rawItems = (data['items'] as List<dynamic>? ?? const []);
    final items = rawItems.length > 24
        ? await compute(_parseWishlistItemsInIsolate, rawItems)
        : _parseWishlistItemsInIsolate(rawItems);
    final summaryJson = data['summary'];
    final summary = summaryJson is Map
        ? WishlistSummaryModel.fromJson(Map<String, dynamic>.from(summaryJson))
        : WishlistSummaryModel.fromItems(items);

    return WishlistPageResult(
      items: items,
      summary: summary,
      nextCursor: '${data['nextCursor'] ?? ''}',
      hasMore: data['hasMore'] == true,
    );
  }

  @override
  Future<List<WishlistCollectionModel>> fetchCollections({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    return _apiClient.getCached<List<WishlistCollectionModel>>(
      cacheKey: 'wishlist:collections',
      path: ApiConstants.wishlistCollections,
      ttl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (raw) {
        final list = raw is Map
            ? (raw['collections'] as List<dynamic>? ?? const [])
            : (raw as List<dynamic>? ?? const []);
        return _parseCollectionsInIsolate(list);
      },
    );
  }

  @override
  Future<bool> toggleWishlist(
    String productId, {
    required bool save,
    WishlistItemModel? seedItem,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.wishlistToggle,
      data: {'productId': productId, 'save': save},
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return map['saved'] as bool? ?? save;
  }

  @override
  Future<WishlistCollectionModel> createCollection({
    required String name,
    required String iconKey,
    required Color accentColor,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.wishlistCollections,
      data: {
        'name': name,
        'iconKey': iconKey,
        'accentHex': promoColorToHex(accentColor),
      },
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return WishlistCollectionModel.fromJson(map);
  }

  @override
  Future<WishlistCollectionModel> renameCollection({
    required String collectionId,
    required String name,
    String? iconKey,
    Color? accentColor,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.patch(
      ApiConstants.wishlistCollectionById(collectionId),
      data: {
        'name': name,
        'iconKey': ?iconKey,
        if (accentColor != null) 'accentHex': promoColorToHex(accentColor),
      },
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return WishlistCollectionModel.fromJson(map);
  }

  @override
  Future<void> deleteCollection(
    String collectionId, {
    CancelToken? cancelToken,
  }) async {
    await _apiClient.delete(
      ApiConstants.wishlistCollectionById(collectionId),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<void> moveItemsToCollections({
    required List<String> productIds,
    required List<String> targetCollectionIds,
    CancelToken? cancelToken,
  }) async {
    await _apiClient.post(
      ApiConstants.wishlistItemsMove,
      data: {
        'productIds': productIds,
        'collectionIds': targetCollectionIds,
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<int> bulkAddToCart({
    required List<String> productIds,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.wishlistBulkAddToCart,
      data: {'productIds': productIds},
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return int.tryParse('${map['addedCount'] ?? productIds.length}') ??
        productIds.length;
  }

  @override
  Future<void> notifyBackInStock(
    String productId, {
    CancelToken? cancelToken,
  }) async {
    await _apiClient.post(
      ApiConstants.productNotifyMe(productId),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<List<WishlistItemModel>> fetchSuggestions({
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    return _apiClient.getCached<List<WishlistItemModel>>(
      cacheKey: 'wishlist:suggestions:$type:$limit',
      path: ApiConstants.wishlistSuggestions,
      ttl: const Duration(minutes: 3),
      queryParameters: {'type': type, 'limit': limit},
      cancelToken: cancelToken,
      parser: (raw) {
        final list = raw is Map
            ? (raw['items'] as List<dynamic>? ?? const [])
            : (raw as List<dynamic>? ?? const []);
        return _parseWishlistItemsInIsolate(list);
      },
    );
  }

  @override
  Future<List<WishlistItemModel>> fetchSwapAlternatives(
    WishlistItemModel oosItem, {
    CancelToken? cancelToken,
  }) async {
    return fetchSuggestions(
      type: 'paired_with_saved',
      limit: 6,
      cancelToken: cancelToken,
    );
  }
}
