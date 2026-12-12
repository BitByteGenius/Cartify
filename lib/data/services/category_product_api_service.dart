import 'package:cartify/common/network/dio_client.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:dio/dio.dart';

/// REST API client for category product listings, sub-categories, and filter facets.
/// Mirrors the production backend routes:
/// - `GET /api/v1/categories/{id}/products`
/// - `GET /api/v1/categories/{id}/subcategories`
/// - `GET /api/v1/categories/{id}/filters`
class CategoryProductApiService {
  CategoryProductApiService({Dio? dio}) : _dio = dio ?? DioClient.dio;

  final Dio _dio;

  static String categoryProductsEndpoint(String categoryId) =>
      'v1/categories/$categoryId/products';

  static String categorySubCategoriesEndpoint(String categoryId) =>
      'v1/categories/$categoryId/subcategories';

  static String categoryFiltersEndpoint(String categoryId) =>
      'v1/categories/$categoryId/filters';

  Future<PaginatedCategoryProductsResponse> getCategoryProducts({
    required String categoryId,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
  }) async {
    final queryParameters = filters.toQueryParameters(
      subCategoryId: subCategoryId,
      page: page,
      limit: limit,
    );

    final response = await _dio.get<Map<String, dynamic>>(
      categoryProductsEndpoint(categoryId),
      queryParameters: queryParameters,
    );

    final payload = response.data ?? const <String, dynamic>{};
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : payload;
    final rawItems = data['products'] ?? data['items'] ?? const [];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (e) => CategoryProductItem.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList()
        : <CategoryProductItem>[];

    final totalCount = (data['totalCount'] as num?)?.toInt() ?? items.length;
    final currentPage = (data['page'] as num?)?.toInt() ?? page;
    final hasMore =
        data['hasMore'] as bool? ?? (currentPage * limit < totalCount);

    return PaginatedCategoryProductsResponse(
      items: items,
      page: currentPage,
      limit: limit,
      totalCount: totalCount,
      hasMore: hasMore,
    );
  }

  Future<List<SubCategoryModel>> getCategorySubCategories({
    required String categoryId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      categorySubCategoriesEndpoint(categoryId),
    );
    final payload = response.data ?? const <String, dynamic>{};
    final raw = payload['data'] ?? payload['subCategories'] ?? const [];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => SubCategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<CategoryFiltersMetadata> getCategoryFilters({
    required String categoryId,
    String? subCategoryId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      categoryFiltersEndpoint(categoryId),
      queryParameters: {
        if (subCategoryId != null && subCategoryId.isNotEmpty)
          'subCategoryId': subCategoryId,
      },
    );
    final payload = response.data ?? const <String, dynamic>{};
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : payload;
    return CategoryFiltersMetadata.fromJson(data);
  }
}
