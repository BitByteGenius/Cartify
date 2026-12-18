import 'dart:async';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

class DioInterceptors extends Interceptor {
  GetStorage? get _storageOrNull {
    try {
      return GetStorage();
    } catch (_) {
      return null;
    }
  }

  Future<String?>? _refreshInFlight;

  Future<String?> _attemptTokenRefresh(String baseUrl) async {
    if (_refreshInFlight != null) {
      return _refreshInFlight;
    }

    final completer = Completer<String?>();
    _refreshInFlight = completer.future;

    () async {
      try {
        final refreshToken = _storageOrNull?.read('REFRESH_TOKEN')?.toString();
        if (refreshToken == null || refreshToken.isEmpty) {
          completer.complete(null);
          return;
        }

        final refreshDio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

        final response = await refreshDio.post(
          ApiConstants.refreshToken,
          data: {'refreshToken': refreshToken},
        );

        final body = response.data;
        if (body is Map && body['data'] is Map) {
          final data = Map<String, dynamic>.from(body['data'] as Map);
          final newToken = (data['token'] ?? '').toString();
          final newRefresh = (data['refreshToken'] ?? '').toString();
          if (newToken.isNotEmpty) {
            await _storageOrNull?.write('TOKEN', newToken);
            if (newRefresh.isNotEmpty) {
              await _storageOrNull?.write('REFRESH_TOKEN', newRefresh);
            }
            completer.complete(newToken);
            return;
          }
        }
        completer.complete(null);
      } catch (_) {
        completer.complete(null);
      } finally {
        _refreshInFlight = null;
      }
    }();

    return completer.future;
  }

  Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final safe = Map<String, dynamic>.from(headers);
    if (safe.containsKey('Authorization')) {
      safe['Authorization'] = 'Bearer [REDACTED]';
    }
    return safe;
  }

  dynamic _redactBody(dynamic data) {
    if (data is Map) {
      final safe = <String, dynamic>{};
      const sensitiveKeys = <String>{
        'password',
        'currentpassword',
        'newpassword',
        'refreshtoken',
        'token',
        'otp',
        'pan',
        'pannumber',
        'gstin',
        'gstnumber',
        'fssai',
        'fssainumber',
        'accountnumber',
        'confirmaccountnumber',
        'bankaccount',
        'ifsc',
        'ifsccode',
      };
      data.forEach((key, value) {
        final k = key.toString().toLowerCase();
        if (sensitiveKeys.contains(k)) {
          safe[key.toString()] = '[REDACTED]';
        } else if (value is Map || value is List) {
          safe[key.toString()] = _redactBody(value);
        } else {
          safe[key.toString()] = value;
        }
      });
      return safe;
    }
    if (data is List) {
      return data.map(_redactBody).toList(growable: false);
    }
    return data;
  }

  bool _isTransientGetError(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    if (err.type == DioExceptionType.cancel) return false;
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    final status = err.response?.statusCode ?? 0;
    return status >= 500 && status < 600;
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final token = _storageOrNull?.read('TOKEN');

    if (token != null && token.toString().isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    if (kDebugMode) {
      TLoggerHelper.debug('REQUEST => ${options.method} ${options.uri}');
      TLoggerHelper.debug('HEADERS => ${_redactHeaders(options.headers)}');
      TLoggerHelper.debug('BODY => ${_redactBody(options.data)}');
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      TLoggerHelper.debug('RESPONSE => ${response.statusCode}');
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      TLoggerHelper.error(
        'DIO ERROR [${err.type}] ${err.response?.statusCode}: ${err.message}',
        err.error,
      );
    }

    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra['_authRetried'] == true;
    final isAuthMutation = path.contains(ApiConstants.sendOtp) ||
        path.contains(ApiConstants.verifyOtp) ||
        path.contains(ApiConstants.refreshToken) ||
        path.contains(ApiConstants.login) ||
        path.contains(ApiConstants.register) ||
        path.contains(ApiConstants.refresh) ||
        path.contains(ApiConstants.forgotPassword) ||
        path.contains('reset-password');

    // 1. Token refresh on 401
    if (statusCode == 401 && !isAuthMutation && !alreadyRetried) {
      if (err.requestOptions.data is! FormData) {
        final newToken =
            await _attemptTokenRefresh(err.requestOptions.baseUrl);
        if (newToken != null && newToken.isNotEmpty) {
          try {
            final opts = err.requestOptions;
            opts.headers['Authorization'] = 'Bearer $newToken';
            opts.extra['_authRetried'] = true;

            final retryDio = Dio(
              BaseOptions(
                baseUrl: opts.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
              ),
            );
            final retryResponse = await retryDio.fetch(opts);
            handler.resolve(retryResponse);
            return;
          } on DioException catch (retryErr) {
            handler.next(retryErr);
            return;
          } catch (_) {
            // Fall through
          }
        } else {
          await _storageOrNull?.remove('TOKEN');
          await _storageOrNull?.remove('REFRESH_TOKEN');
        }
      }
    }

    // 2. Exponential backoff retry for idempotent GET requests
    final retryAttempt = (err.requestOptions.extra['_retryCount'] as int?) ?? 0;
    if (_isTransientGetError(err) && retryAttempt < AppEnv.maxGetRetries) {
      final nextAttempt = retryAttempt + 1;
      final backoffMs = 250 * (1 << retryAttempt);
      await Future<void>.delayed(Duration(milliseconds: backoffMs));
      if (err.requestOptions.cancelToken?.isCancelled == true) {
        handler.next(err);
        return;
      }

      try {
        final opts = err.requestOptions;
        opts.extra['_retryCount'] = nextAttempt;
        final retryDio = Dio(
          BaseOptions(
            baseUrl: opts.baseUrl,
            connectTimeout: opts.connectTimeout,
            receiveTimeout: opts.receiveTimeout,
          ),
        );
        final retryResponse = await retryDio.fetch(opts);
        handler.resolve(retryResponse);
        return;
      } on DioException catch (retryErr) {
        handler.next(retryErr);
        return;
      } catch (_) {
        // Fall through to original error
      }
    }

    handler.next(err);
  }
}
