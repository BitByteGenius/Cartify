import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_product_detail_payload.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

ProductDetailModel _parseProductDetailInIsolate(Map<String, dynamic> raw) {
  return ProductDetailModel.fromJson(raw);
}

/// Unified backend/mock repository contract for Next-Gen Product Details Page.
abstract class ProductDetailRepository {
  ProductDetailModel? getCachedDetailSync(
    String productId, {
    ProductModel? seedProduct,
  });

  Future<ProductDetailModel> fetchProductDetail(
    String productId, {
    String? storeId,
    String? variantId,
    ProductModel? seedProduct,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<List<ProductModel>> fetchRecommendations(
    String productId, {
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  });

  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    String filter = 'all',
    int? rating,
    String sort = 'helpful',
    int page = 1,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<ProductReviewModel> submitReview({
    required String productId,
    required double rating,
    required String comment,
    List<String> mediaPaths = const [],
    String boughtVariantLabel = '',
    CancelToken? cancelToken,
  });

  Future<int> toggleHelpfulVote(
    String reviewId, {
    required bool currentlyHelpful,
    CancelToken? cancelToken,
  });

  Future<bool> toggleWishlist({
    required String productId,
    required bool targetWishlisted,
    CancelToken? cancelToken,
  });

  Future<void> requestNotifyMe({
    required String productId,
    required String variantId,
    CancelToken? cancelToken,
  });
}

class ProductDetailRepositoryProvider {
  ProductDetailRepositoryProvider._();

  static ProductDetailRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockProductDetailRepository();
    }
    return RemoteProductDetailRepository(apiClient ?? ApiClient.instance);
  }
}

class MockProductDetailRepository implements ProductDetailRepository {
  MockProductDetailRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  final Map<String, ProductDetailModel> _memoryDetails = {};
  final Map<String, ProductReviewsSummary> _reviewsStore = {};
  final Set<String> _notifyRequests = {};

  static final List<ProductModel> _allCatalog = mockProductsJson
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  @override
  ProductDetailModel? getCachedDetailSync(
    String productId, {
    ProductModel? seedProduct,
  }) {
    if (simulatedLatency > Duration.zero) return null;
    final key = '${productId}_${seedProduct?.title ?? ''}';
    return _memoryDetails.putIfAbsent(
      key,
      () => ProductDetailModel.fromJson(
        buildMockProductDetailJson(
          productId: productId,
          seedProduct: seedProduct,
        ),
      ),
    );
  }

  @override
  Future<ProductDetailModel> fetchProductDetail(
    String productId, {
    String? storeId,
    String? variantId,
    ProductModel? seedProduct,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) {
      throw DioException.requestCancelled(
        requestOptions: RequestOptions(path: ApiConstants.productDetails(productId)),
        reason: 'cancelled',
      );
    }
    final key = '${productId}_${seedProduct?.title ?? ''}';
    if (!forceRefresh && _memoryDetails.containsKey(key)) {
      return _memoryDetails[key]!;
    }
    final model = ProductDetailModel.fromJson(
      buildMockProductDetailJson(
        productId: productId,
        seedProduct: seedProduct,
      ),
    );
    _memoryDetails[key] = model;
    return model;
  }

  @override
  Future<List<ProductModel>> fetchRecommendations(
    String productId, {
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final others = _allCatalog.where((p) => p.id != productId).toList();
    if (type == 'people_also_bought') {
      return others.reversed.take(limit).toList(growable: false);
    }
    return others.take(limit).toList(growable: false);
  }

  @override
  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    String filter = 'all',
    int? rating,
    String sort = 'helpful',
    int page = 1,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final base = _reviewsStore.putIfAbsent(
      productId,
      () => ProductReviewsSummary.fromJson(mockPdpReviewsPayloadJson),
    );

    var items = List<ProductReviewModel>.from(base.reviews);
    if (filter == 'with_photos') {
      items = items.where((r) => r.mediaUrls.isNotEmpty).toList();
    } else if (filter == 'verified') {
      items = items.where((r) => r.verifiedBuyer).toList();
    }
    if (rating != null) {
      items = items.where((r) => r.rating.round() == rating).toList();
    }
    if (sort == 'helpful') {
      items.sort((a, b) => b.helpfulCount.compareTo(a.helpfulCount));
    }
    return base.copyWith(reviews: items);
  }

  @override
  Future<ProductReviewModel> submitReview({
    required String productId,
    required double rating,
    required String comment,
    List<String> mediaPaths = const [],
    String boughtVariantLabel = '',
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final base = _reviewsStore.putIfAbsent(
      productId,
      () => ProductReviewsSummary.fromJson(mockPdpReviewsPayloadJson),
    );
    final created = ProductReviewModel(
      id: 'pdp_rev_${DateTime.now().microsecondsSinceEpoch}',
      userName: 'OjiKart Shopper',
      avatarUrl: '',
      rating: rating,
      dateLabel: 'Just now',
      comment: comment.trim(),
      verifiedBuyer: true,
      boughtVariantLabel: boughtVariantLabel,
      mediaUrls: mediaPaths,
      helpfulCount: 0,
      isHelpfulByMe: false,
    );
    _reviewsStore[productId] = base.copyWith(
      totalRatings: base.resolvedTotalRatings + 1,
      totalReviewsCount: base.totalReviewsCount + 1,
      reviews: [created, ...base.reviews],
    );
    return created;
  }

  @override
  Future<int> toggleHelpfulVote(
    String reviewId, {
    required bool currentlyHelpful,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    var updatedCount = 0;
    for (final entry in _reviewsStore.entries) {
      final updatedReviews = entry.value.reviews.map((r) {
        if (r.id != reviewId) return r;
        final nextHelpful = !currentlyHelpful;
        updatedCount = (r.helpfulCount + (nextHelpful ? 1 : -1)).clamp(0, 99999);
        return r.copyWith(
          isHelpfulByMe: nextHelpful,
          helpfulCount: updatedCount,
        );
      }).toList();
      _reviewsStore[entry.key] = entry.value.copyWith(reviews: updatedReviews);
    }
    return updatedCount;
  }

  @override
  Future<bool> toggleWishlist({
    required String productId,
    required bool targetWishlisted,
    CancelToken? cancelToken,
  }) async {
    return targetWishlisted;
  }

  @override
  Future<void> requestNotifyMe({
    required String productId,
    required String variantId,
    CancelToken? cancelToken,
  }) async {
    _notifyRequests.add('${productId}_$variantId');
  }
}

class RemoteProductDetailRepository implements ProductDetailRepository {
  RemoteProductDetailRepository(this._client);

  final ApiClient _client;
  final Map<String, ProductDetailModel> _memoryDetails = {};

  @override
  ProductDetailModel? getCachedDetailSync(
    String productId, {
    ProductModel? seedProduct,
  }) {
    return _memoryDetails[productId];
  }

  @override
  Future<ProductDetailModel> fetchProductDetail(
    String productId, {
    String? storeId,
    String? variantId,
    ProductModel? seedProduct,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final model = await _client.getCached<ProductDetailModel>(
      cacheKey: 'pdp_detail_${productId}_${storeId ?? ''}_${variantId ?? ''}',
      path: ApiConstants.productDetails(productId),
      queryParameters: {
        if (storeId != null && storeId.isNotEmpty) 'storeId': storeId,
        if (variantId != null && variantId.isNotEmpty) 'variantId': variantId,
      },
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) {
        final raw = data is Map && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map
                ? Map<String, dynamic>.from(data)
                : <String, dynamic>{};
        return ProductDetailModel.fromJson(raw);
      },
    );
    _memoryDetails[productId] = model;
    return model;
  }

  @override
  Future<List<ProductModel>> fetchRecommendations(
    String productId, {
    required String type,
    int limit = 10,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<List<ProductModel>>(
      cacheKey: 'pdp_recs_${productId}_${type}_$limit',
      path: ApiConstants.productRecommendations(productId),
      queryParameters: {'type': type, 'limit': limit},
      cancelToken: cancelToken,
      parser: (raw) {
        final list = raw is List
            ? raw
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List
                : (raw is Map && raw['products'] is List
                    ? raw['products'] as List
                    : const []));
        return list
            .whereType<Map>()
            .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      },
    );
  }

  @override
  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    String filter = 'all',
    int? rating,
    String sort = 'helpful',
    int page = 1,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _client.getCached<ProductReviewsSummary>(
      cacheKey: 'pdp_rev_${productId}_${filter}_${rating ?? ''}_${sort}_$page',
      path: ApiConstants.productReviews(productId),
      queryParameters: {
        'filter': filter,
        if (rating != null) 'rating': rating,
        'sort': sort,
        'page': page,
      },
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (data) {
        final raw = data is Map && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map
                ? Map<String, dynamic>.from(data)
                : <String, dynamic>{};
        return ProductReviewsSummary.fromJson(raw);
      },
    );
  }

  @override
  Future<ProductReviewModel> submitReview({
    required String productId,
    required double rating,
    required String comment,
    List<String> mediaPaths = const [],
    String boughtVariantLabel = '',
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.productReviews(productId),
      data: {
        'rating': rating,
        'comment': comment.trim(),
        'mediaUrls': mediaPaths,
        'boughtVariantLabel': boughtVariantLabel,
      },
      cancelToken: cancelToken,
    );
    final raw = response.data is Map && response.data['data'] is Map
        ? Map<String, dynamic>.from(response.data['data'] as Map)
        : response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : <String, dynamic>{};
    return ProductReviewModel.fromJson(raw);
  }

  @override
  Future<int> toggleHelpfulVote(
    String reviewId, {
    required bool currentlyHelpful,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.reviewHelpful(reviewId),
      data: {'helpful': !currentlyHelpful},
      cancelToken: cancelToken,
    );
    final raw = response.data;
    if (raw is Map && raw['helpfulCount'] != null) {
      return int.tryParse('${raw['helpfulCount']}') ?? 0;
    }
    return 0;
  }

  @override
  Future<bool> toggleWishlist({
    required String productId,
    required bool targetWishlisted,
    CancelToken? cancelToken,
  }) async {
    await _client.post(
      ApiConstants.wishlistToggle,
      data: {'productId': productId, 'wishlisted': targetWishlisted},
      cancelToken: cancelToken,
    );
    return targetWishlisted;
  }

  @override
  Future<void> requestNotifyMe({
    required String productId,
    required String variantId,
    CancelToken? cancelToken,
  }) async {
    await _client.post(
      ApiConstants.productNotifyMe(productId),
      data: {'variantId': variantId},
      cancelToken: cancelToken,
    );
  }
}

/// Isolate parse helper available for large remote payloads.
Future<ProductDetailModel> parseProductDetailAsync(Map<String, dynamic> raw) {
  return compute(_parseProductDetailInIsolate, raw);
}
