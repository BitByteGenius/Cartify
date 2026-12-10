import 'package:cartify/utils/logging/logger.dart';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';


class DioInterceptors extends Interceptor {
  final GetStorage _storage = GetStorage();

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
    TLoggerHelper.debug("HEADERS => ${options.headers}");
    TLoggerHelper.debug("BODY => ${options.data}");

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    TLoggerHelper.debug("RESPONSE => ${response.statusCode}");
    TLoggerHelper.debug("${response.data}");

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    TLoggerHelper.error(
      "DIO ERROR [${err.type}] ${err.response?.statusCode}: ${err.message} | ${err.response?.data}",
      err.error,
    );

    handler.next(err);
  }
}