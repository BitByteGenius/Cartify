import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/response_cache.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_home_feed_payload.dart';
import 'package:cartify/features/shop/models/home_feed_model.dart';
import 'package:flutter/foundation.dart';

HomeFeedModel _parseHomeFeedInIsolate(Map<String, dynamic> payload) {
  return HomeFeedModel.fromJson(payload);
}

abstract class HomeFeedRepository {
  /// Returns an already-available payload (mock or fresh cache) without awaiting,
  /// or `null` when a network fetch is required (triggering the Loading skeleton).
  HomeFeedModel? getCachedSync() => null;

  Future<HomeFeedModel> fetchHomeFeed({bool forceRefresh = false});
}

class HomeFeedRepositoryProvider {
  HomeFeedRepositoryProvider._();

  static HomeFeedRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockHomeFeedRepository();
    }
    return RemoteHomeFeedRepository(apiClient: apiClient);
  }
}

class MockHomeFeedRepository implements HomeFeedRepository {
  MockHomeFeedRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  @override
  HomeFeedModel? getCachedSync() =>
      simulatedLatency == Duration.zero ? HomeFeedModel.fromJson(mockHomeFeedJson) : null;

  @override
  Future<HomeFeedModel> fetchHomeFeed({bool forceRefresh = false}) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return HomeFeedModel.fromJson(mockHomeFeedJson);
  }
}

class RemoteHomeFeedRepository implements HomeFeedRepository {
  RemoteHomeFeedRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  @override
  HomeFeedModel? getCachedSync() {
    // Let remote cold start display loading shimmer until response arrives or cache warms.
    return null;
  }

  @override
  Future<HomeFeedModel> fetchHomeFeed({bool forceRefresh = false}) {
    return ApiResponseCache.instance.getOrFetch<HomeFeedModel>(
      key: 'home_feed_v1',
      ttl: AppEnv.defaultCacheTtl,
      forceRefresh: forceRefresh,
      fetcher: () async {
        final response = await _client.get(ApiConstants.homeFeed);
        final raw = response.data;
        final Map<String, dynamic> payload;
        if (raw is Map && raw['data'] is Map) {
          payload = Map<String, dynamic>.from(raw['data'] as Map);
        } else if (raw is Map) {
          payload = Map<String, dynamic>.from(raw);
        } else {
          payload = const <String, dynamic>{};
        }
        return parseAsync(payload);
      },
    );
  }

  /// Isolate-backed parsing helper for large HomeFeed JSON payloads.
  static Future<HomeFeedModel> parseAsync(Map<String, dynamic> payload) {
    if (kIsWeb) {
      return Future.value(HomeFeedModel.fromJson(payload));
    }
    return compute(_parseHomeFeedInIsolate, payload);
  }
}
