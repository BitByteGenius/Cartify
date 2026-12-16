import 'package:cartify/utils/logging/logger.dart';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:cartify/common/network/api_constants.dart';


class DioInterceptors extends Interceptor {
  final GetStorage _storage = GetStorage();
  Future<String?>? _refreshInFlight;

  Future<String?> _attemptTokenRefresh(String baseUrl) async {
    if (_refreshInFlight != null) {
      return _refreshInFlight;
    }

    final completer = Completer<String?>();
    _refreshInFlight = completer.future;

    () async {
      try {
        final refreshToken = _storage.read("REFRESH_TOKEN")?.toString();
        if (refreshToken == null || refreshToken.isEmpty) {
          completer.complete(null);
          return;
        }

        final refreshDio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 25),
            headers: const {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
          ),
        );

        final response = await refreshDio.post(
          ApiConstants.refreshToken,
          data: {"refreshToken": refreshToken},
        );

        final body = response.data;
        if (body is Map && body["data"] is Map) {
          final data = Map<String, dynamic>.from(body["data"] as Map);
          final newToken = (data["token"] ?? "").toString();
          final newRefresh = (data["refreshToken"] ?? "").toString();
          if (newToken.isNotEmpty) {
            await _storage.write("TOKEN", newToken);
            if (newRefresh.isNotEmpty) {
              await _storage.write("REFRESH_TOKEN", newRefresh);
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
    if (safe.containsKey("Authorization")) {
      safe["Authorization"] = "Bearer [REDACTED]";
    }
    return safe;
  }

  dynamic _redactBody(dynamic data) {
    if (data is Map) {
      final safe = Map<String, dynamic>.from(data);
      for (final key in [
        "password",
        "currentPassword",
        "newPassword",
        "refreshToken",
        "token",
        "otp",
      ]) {
        if (safe.containsKey(key)) {
          safe[key] = "[REDACTED]";
        }
      }
      return safe;
    }
    return data;
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final token = _storage.read("TOKEN");

    if (token != null && token.toString().isNotEmpty) {
      options.headers["Authorization"] = "Bearer $token";
    }

    TLoggerHelper.debug("REQUEST => ${options.method} ${options.uri}");
    TLoggerHelper.debug("HEADERS => ${_redactHeaders(options.headers)}");
    TLoggerHelper.debug("BODY => ${_redactBody(options.data)}");

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    TLoggerHelper.debug("RESPONSE => ${response.statusCode}");

    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    TLoggerHelper.error(
      "DIO ERROR [${err.type}] ${err.response?.statusCode}: ${err.message}",
      err.error,
    );

    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra["_authRetried"] == true;
    final isAuthMutation = path.contains(ApiConstants.sendOtp) ||
        path.contains(ApiConstants.verifyOtp) ||
        path.contains(ApiConstants.refreshToken) ||
        path.contains(ApiConstants.login) ||
        path.contains(ApiConstants.register) ||
        path.contains(ApiConstants.refresh) ||
        path.contains(ApiConstants.forgotPassword) ||
        path.contains("reset-password");

    if (statusCode == 401 && !isAuthMutation && !alreadyRetried) {
      if (err.requestOptions.data is! FormData) {
        final newToken =
            await _attemptTokenRefresh(err.requestOptions.baseUrl);
        if (newToken != null && newToken.isNotEmpty) {
          try {
            final opts = err.requestOptions;
            opts.headers["Authorization"] = "Bearer $newToken";
            opts.extra["_authRetried"] = true;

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
            // Fall through to local token cleanup
          }
        } else {
          await _storage.remove("TOKEN");
          await _storage.remove("REFRESH_TOKEN");
        }
      }
    }

    handler.next(err);
  }
}