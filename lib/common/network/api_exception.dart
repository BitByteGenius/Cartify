import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  factory ApiException.fromDioError(DioException error) {
    String message = "Something went wrong. Please try again.";
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = "Connection timeout. Please check your internet connection.";
        break;
      case DioExceptionType.badResponse:
        final data = error.response?.data;
        if (data != null && data is Map) {
          message = data["message"] ?? data["error"] ?? message;
        }
        break;
      case DioExceptionType.cancel:
        message = "Request was cancelled.";
        break;
      case DioExceptionType.connectionError:
        message = "No internet connection.";
        break;
      default:
        message = "Unexpected error occurred.";
        break;
    }
    return ApiException(message: message, statusCode: error.response?.statusCode);
  }

  @override
  String toString() => message;
}
