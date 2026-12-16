import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/dio_client.dart';
import 'package:dio/dio.dart';

/// Production REST API client for OjiKart phone-based authentication.
///
/// Endpoints:
/// - `POST /api/v1/auth/send-otp`
/// - `POST /api/v1/auth/verify-otp`
/// - `POST /api/v1/auth/refresh-token`
class AuthApiService {
  AuthApiService._();

  static final AuthApiService instance = AuthApiService._();

  final Dio _dio = DioClient.dio;

  /// Requests a one-time verification code for the given Indian mobile number.
  Future<Response<dynamic>> sendOtp({
    required String phoneNumber,
    String countryCode = '+91',
  }) {
    return _dio.post<dynamic>(
      ApiConstants.sendOtp,
      data: <String, dynamic>{
        'countryCode': countryCode,
        'phoneNumber': phoneNumber,
      },
    );
  }

  /// Verifies the submitted OTP and exchanges it for JWT access + refresh tokens.
  Future<Response<dynamic>> verifyOtp({
    required String phoneNumber,
    required String otp,
    String countryCode = '+91',
  }) {
    return _dio.post<dynamic>(
      ApiConstants.verifyOtp,
      data: <String, dynamic>{
        'countryCode': countryCode,
        'phoneNumber': phoneNumber,
        'otp': otp,
      },
    );
  }

  /// Exchanges a valid refresh token for a fresh access/refresh token pair.
  Future<Response<dynamic>> refreshToken({
    required String refreshToken,
  }) {
    return _dio.post<dynamic>(
      ApiConstants.refreshToken,
      data: <String, dynamic>{
        'refreshToken': refreshToken,
      },
    );
  }

  /// Fetches the authenticated user profile.
  Future<Response<dynamic>> getProfile() {
    return _dio.get<dynamic>(ApiConstants.userProfile);
  }

  /// Revokes the active session on the backend.
  Future<Response<dynamic>> logout() {
    return _dio.post<dynamic>(ApiConstants.logout, data: const <String, dynamic>{});
  }
}
