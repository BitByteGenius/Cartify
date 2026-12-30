import 'package:dio/dio.dart';

/// Base typed exception for all API & network failures.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? details;

  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  bool get isUnprocessable => statusCode == 422;

  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(
          message: 'Connection timeout. Please check your internet connection.',
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection.');
      case DioExceptionType.cancel:
        return const RequestCancelledException(message: 'Request was cancelled.');
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final data = error.response?.data;
        var message = 'Something went wrong. Please try again.';
        String? code;
        Map<String, dynamic>? details;
        if (data is Map) {
          message = (data['message'] ?? data['error'] ?? message).toString();
          code = data['code']?.toString();
          if (data['details'] is Map) {
            details = Map<String, dynamic>.from(data['details'] as Map);
          } else if (data['data'] is Map) {
            details = Map<String, dynamic>.from(data['data'] as Map);
          }
        }
        if (status == 401 || status == 403) {
          return AuthException(
            message: message,
            statusCode: status,
            code: code,
            details: details,
          );
        }
        if (status == 422) {
          return UnprocessableEntityException(
            message: message,
            statusCode: status,
            code: code,
            details: details,
          );
        }
        return ServerException(
          message: message,
          statusCode: status,
          code: code,
          details: details,
        );
      default:
        return ApiException(
          message: 'Unexpected error occurred.',
          statusCode: error.response?.statusCode,
        );
    }
  }

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException({required super.message, super.statusCode});
}

class TimeoutException extends ApiException {
  const TimeoutException({required super.message, super.statusCode});
}

class ServerException extends ApiException {
  const ServerException({
    required super.message,
    super.statusCode,
    super.code,
    super.details,
  });
}

class AuthException extends ApiException {
  const AuthException({
    required super.message,
    super.statusCode,
    super.code,
    super.details,
  });
}

class UnprocessableEntityException extends ApiException {
  const UnprocessableEntityException({
    required super.message,
    super.statusCode = 422,
    super.code,
    super.details,
  });
}

class RequestCancelledException extends ApiException {
  const RequestCancelledException({required super.message});
}
