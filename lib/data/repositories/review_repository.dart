import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:dio/dio.dart';

/// Contract for fetching product ratings summary & customer reviews.
abstract class ProductReviewRepository {
  ProductReviewsSummary? getCachedSync(String productId);

  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });
}

class ProductReviewRepositoryProvider {
  ProductReviewRepositoryProvider._();

  static ProductReviewRepository create() {
    if (AppEnv.useMockApi) {
      return MockProductReviewRepository();
    }
    return RemoteProductReviewRepository(ApiClient.instance);
  }
}

class MockProductReviewRepository implements ProductReviewRepository {
  MockProductReviewRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static final ProductReviewsSummary _cached = ProductReviewsSummary.fromJson(
    mockReviewsPayloadJson,
  );

  @override
  ProductReviewsSummary? getCachedSync(String productId) => _cached;

  @override
  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return _cached;
  }
}

class RemoteProductReviewRepository implements ProductReviewRepository {
  RemoteProductReviewRepository(this._client);

  final ApiClient _client;
  final Map<String, ProductReviewsSummary> _memoryCache = {};

  @override
  ProductReviewsSummary? getCachedSync(String productId) =>
      _memoryCache[productId];

  @override
  Future<ProductReviewsSummary> fetchReviews(
    String productId, {
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final summary = await _client.getCached<ProductReviewsSummary>(
      cacheKey: 'product_reviews_${productId}_v1',
      path: ApiConstants.productReviews(productId),
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (responseData) {
        final raw = responseData is Map && responseData['data'] is Map
            ? Map<String, dynamic>.from(responseData['data'])
            : responseData is Map
                ? Map<String, dynamic>.from(responseData)
                : <String, dynamic>{};
        return ProductReviewsSummary.fromJson(raw);
      },
    );
    _memoryCache[productId] = summary;
    return summary;
  }
}
