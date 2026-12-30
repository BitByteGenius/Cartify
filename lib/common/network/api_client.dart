import 'dart:async';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/common/network/dio_client.dart';
import 'package:cartify/common/network/response_cache.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:dio/dio.dart';

/// Unified production HTTP client supporting typed error mapping,
/// [CancelToken] request cancellation, and optional TTL response caching.
class ApiClient {
  ApiClient({Dio? dio, ApiResponseCache? cache})
      : _dio = dio ?? DioClient.dio,
        _cache = cache ?? ApiResponseCache.instance;

  static final ApiClient instance = ApiClient();

  final Dio _dio;
  final ApiResponseCache _cache;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  /// Cached GET helper with TTL & stale-while-revalidate support.
  Future<T> getCached<T>({
    required String cacheKey,
    required String path,
    required FutureOr<T> Function(dynamic data) parser,
    Map<String, dynamic>? queryParameters,
    Duration ttl = AppEnv.defaultCacheTtl,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _cache.getOrFetch<T>(
      key: cacheKey,
      ttl: ttl,
      forceRefresh: forceRefresh,
      fetcher: () async {
        final response = await get(
          path,
          queryParameters: queryParameters,
          cancelToken: cancelToken,
        );
        return await parser(response.data);
      },
    );
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        options: headers != null ? Options(headers: headers) : null,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put(path, data: data, cancelToken: cancelToken);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Response<dynamic>> patch(
    String path, {
    dynamic data,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch(path, data: data, cancelToken: cancelToken);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }

  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete(path, data: data, cancelToken: cancelToken);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    } catch (e) {
      throw ApiException(message: e.toString());
    }
  }
}
