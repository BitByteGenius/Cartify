import 'package:dio/dio.dart';

/// Base typed exception for all API & network failures.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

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
        if (data is Map) {
          message = (data['message'] ?? data['error'] ?? message).toString();
        }
        if (status == 401 || status == 403) {
          return AuthException(message: message, statusCode: status);
        }
        return ServerException(message: message, statusCode: status);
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
  const ServerException({required super.message, super.statusCode});
}

class AuthException extends ApiException {
  const AuthException({required super.message, super.statusCode});
}

class RequestCancelledException extends ApiException {
  const RequestCancelledException({required super.message});
}
