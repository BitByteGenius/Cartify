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

    print("REQUEST => ${options.method} ${options.uri}");
    print("HEADERS => ${options.headers}");
    print("BODY => ${options.data}");

    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    print("RESPONSE => ${response.statusCode}");
    print(response.data);

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    print("========== DIO ERROR ==========");
    print("TYPE: ${err.type}");
    print("MESSAGE: ${err.message}");
    print("ERROR: ${err.error}");
    print("STATUS: ${err.response?.statusCode}");
    print("DATA: ${err.response?.data}");
    print("===============================");

    handler.next(err);
  }
}