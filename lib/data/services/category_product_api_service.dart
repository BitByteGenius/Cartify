import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

PaginatedCategoryProductsResponse _parseCategoryProductsInIsolate(
  Map<String, dynamic> args,
) {
  final rawItems = args['rawItems'] as List<dynamic>;
  final items = rawItems
      .whereType<Map>()
      .map(
        (e) => CategoryProductItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
      .toList();
  final totalCount = (args['totalCount'] as num?)?.toInt() ?? items.length;
  final currentPage = (args['currentPage'] as num?)?.toInt() ?? 1;
  final limit = (args['limit'] as num?)?.toInt() ?? 12;
  final hasMore = args['hasMore'] as bool? ?? (currentPage * limit < totalCount);

  return PaginatedCategoryProductsResponse(
    items: items,
    page: currentPage,
    limit: limit,
    totalCount: totalCount,
    hasMore: hasMore,
  );
}

/// REST API client for category product listings, sub-categories, and filter facets.
/// Mirrors the production backend routes:
/// - `GET /api/v1/categories/{id}/products`
/// - `GET /api/v1/categories/{id}/subcategories`
/// - `GET /api/v1/categories/{id}/filters`
class CategoryProductApiService {
  CategoryProductApiService({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  Future<PaginatedCategoryProductsResponse> getCategoryProducts({
    required String categoryId,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
    CancelToken? cancelToken,
  }) async {
    final queryParameters = filters.toQueryParameters(
      subCategoryId: subCategoryId,
      page: page,
      limit: limit,
    );

    final response = await _client.get(
      ApiConstants.categoryProducts(categoryId),
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );

    final raw = response.data;
    final payload = raw is Map ? Map<String, dynamic>.from(raw) : const <String, dynamic>{};
    final data = payload['data'] is Map
        ? Map<String, dynamic>.from(payload['data'] as Map)
        : payload;
    final rawItems = data['products'] ?? data['items'];
    final itemsList = rawItems is List<dynamic> ? rawItems : const <dynamic>[];

    final isolateArgs = <String, dynamic>{
      'rawItems': itemsList,
      'totalCount': data['totalCount'],
      'currentPage': data['page'] ?? page,
      'limit': limit,
      'hasMore': data['hasMore'],
    };

    if (kIsWeb || itemsList.length < 15) {
      return _parseCategoryProductsInIsolate(isolateArgs);
    }
    return compute(_parseCategoryProductsInIsolate, isolateArgs);
  }

  Future<List<SubCategoryModel>> getCategorySubCategories({
    required String categoryId,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      ApiConstants.categorySubCategories(categoryId),
      cancelToken: cancelToken,
    );
    final rawBody = response.data;
    final payload =
        rawBody is Map ? Map<String, dynamic>.from(rawBody) : const <String, dynamic>{};
    final raw = payload['data'] ?? payload['subCategories'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => SubCategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<CategoryFiltersMetadata> getCategoryFilters({
    required String categoryId,
    String? subCategoryId,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      ApiConstants.categoryFilters(categoryId),
      queryParameters: {
        if (subCategoryId != null && subCategoryId.isNotEmpty)
          'subCategoryId': subCategoryId,
      },
      cancelToken: cancelToken,
    );
    final rawBody = response.data;
    final payload =
        rawBody is Map ? Map<String, dynamic>.from(rawBody) : const <String, dynamic>{};
    final data = payload['data'] is Map
        ? Map<String, dynamic>.from(payload['data'] as Map)
        : payload;
    return CategoryFiltersMetadata.fromJson(data);
  }
}
