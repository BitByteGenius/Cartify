import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_app_config_payload.dart';
import 'package:cartify/data/repositories/catalog_repository.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';

class SearchSuggestionsPayload {
  const SearchSuggestionsPayload({
    required this.rotatingHints,
    required this.popularQueries,
  });

  final List<String> rotatingHints;
  final List<String> popularQueries;

  factory SearchSuggestionsPayload.fromJson(Map<String, dynamic> json) {
    final hints = json['rotatingHints'] as List<dynamic>? ??
        json['rotatingSearchHints'] as List<dynamic>? ??
        const [];
    final popular = json['popularQueries'] as List<dynamic>? ??
        json['popularSearchQueries'] as List<dynamic>? ??
        const [];
    return SearchSuggestionsPayload(
      rotatingHints: hints.map((e) => e.toString()).toList(),
      popularQueries: popular.map((e) => e.toString()).toList(),
    );
  }
}

abstract class SearchRepository {
  Future<SearchSuggestionsPayload> fetchSuggestions();

  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    String? sort,
    int page = 1,
    int limit = 20,
    CancelToken? cancelToken,
  });
}

class SearchRepositoryProvider {
  SearchRepositoryProvider._();

  static SearchRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockSearchRepository();
    }
    return RemoteSearchRepository(apiClient: apiClient);
  }
}

class MockSearchRepository implements SearchRepository {
  MockSearchRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  @override
  Future<SearchSuggestionsPayload> fetchSuggestions() async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    return SearchSuggestionsPayload.fromJson(mockAppConfigJson);
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    String? sort,
    int page = 1,
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    if (cancelToken?.isCancelled == true) return const [];
    return MockCatalogRepository.querySync(
      search: query.trim().isEmpty ? null : query.trim(),
      categoryId: categoryId,
      sort: sort,
      page: page,
      limit: limit,
    );
  }
}

class RemoteSearchRepository implements SearchRepository {
  RemoteSearchRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  @override
  Future<SearchSuggestionsPayload> fetchSuggestions() {
    return _client.getCached<SearchSuggestionsPayload>(
      cacheKey: 'search_suggestions_v1',
      path: ApiConstants.searchSuggestions,
      parser: (raw) {
        if (raw is Map && raw['data'] is Map) {
          return SearchSuggestionsPayload.fromJson(
            Map<String, dynamic>.from(raw['data'] as Map),
          );
        }
        if (raw is Map) {
          return SearchSuggestionsPayload.fromJson(
            Map<String, dynamic>.from(raw),
          );
        }
        return const SearchSuggestionsPayload(
          rotatingHints: [],
          popularQueries: [],
        );
      },
    );
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    String? sort,
    int page = 1,
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      ApiConstants.searchCatalog,
      cancelToken: cancelToken,
      queryParameters: {
        'q': query.trim(),
        'page': page,
        'limit': limit,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
      },
    );
    final raw = response.data;
    final List<dynamic> list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map && raw['data'] is List) {
      list = raw['data'] as List<dynamic>;
    } else if (raw is Map && raw['products'] is List) {
      list = raw['products'] as List<dynamic>;
    } else {
      list = const [];
    }
    return list
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
