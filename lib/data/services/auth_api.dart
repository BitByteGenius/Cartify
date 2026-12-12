import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:cartify/common/network/dio_client.dart';
import 'package:cartify/common/network/api_constants.dart';

class AuthApi {
  AuthApi._();

  static final AuthApi instance = AuthApi._();

  final Dio _dio = DioClient.dio;
  final GetStorage _storage = GetStorage();

  /// ==========================
  /// LOGIN
  /// ==========================
  // Future<Response> login({
  //   required String email,
  //   required String password,
  // }) async {
  //   final response = await _dio.post(
  //     ApiConstants.login,
  //     data: {
  //       "email": email,
  //       "password": password,
  //     },
  //   );

  //   if (response.data["success"] == true) {
  //     _storage.write("TOKEN", response.data["token"]);
  //     _storage.write("USER", response.data["user"]);
  //   }

  //   return response;
  // }

  Future<Response> login({
  required String email,
  required String password,
}) async {
  final response = await _dio.post(
    ApiConstants.login,
    data: {
      "email": email,
      "password": password,
    },
  );

  if (response.data["success"] == true) {
    final data = response.data["data"];

    _storage.write("TOKEN", data["token"]);
    if (data["refreshToken"] != null &&
        data["refreshToken"].toString().isNotEmpty) {
      _storage.write("REFRESH_TOKEN", data["refreshToken"]);
    }
    _storage.write("USER", data["user"]);
  }

  return response;
}

    Future<Response> register({
  required String firstName,
  required String lastName,
  required String username,
  required String email,
  required String password,
  required String phoneNumber,
}) async {
  final response = await _dio.post(
    ApiConstants.register,
    data: {
      "firstName": firstName,
      "lastName": lastName,
      "username": username,
      "email": email,
      "password": password,
      "phoneNumber": phoneNumber,
    },
  );

  if (response.data["success"] == true) {
    final data = response.data["data"];

    _storage.write("TOKEN", data["token"]);
    if (data["refreshToken"] != null &&
        data["refreshToken"].toString().isNotEmpty) {
      _storage.write("REFRESH_TOKEN", data["refreshToken"]);
    }
    _storage.write("USER", data["user"]);
  }

  return response;
}

  /// ==========================
  /// VERIFY EMAIL
  /// ==========================
  Future<Response> verifyEmail({
    required String token,
  }) async {
    return await _dio.get(
      ApiConstants.verifyEmail,
      queryParameters: {
        "token": token,
      },
    );
  }

  /// ==========================
  /// RESEND VERIFICATION EMAIL
  /// ==========================
  Future<Response> resendVerification({
    required String email,
  }) async {
    return await _dio.post(
      ApiConstants.resendVerification,
      data: {
        "email": email,
      },
    );
  }

  /// ==========================
  /// FORGOT PASSWORD
  /// ==========================
  Future<Response> forgotPassword({
    required String email,
  }) async {
    return await _dio.post(
      ApiConstants.forgotPassword,
      data: {
        "email": email,
      },
    );
  }

  /// ==========================
  /// RESET PASSWORD
  /// ==========================
  Future<Response> resetPassword({
    required String token,
    required String password,
  }) async {
    return await _dio.patch(
      "${ApiConstants.resetPassword}/$token",
      data: {
        "password": password,
      },
    );
  }

  /// ==========================
  /// GET PROFILE
  /// ==========================
  Future<Response> getProfile() async {
    return await _dio.get(ApiConstants.userProfile);
  }

  /// ==========================
  /// VERIFICATION STATUS
  /// ==========================
  Future<Response> verificationStatus() async {
    return await _dio.get(ApiConstants.verificationStatus);
  }

  /// ==========================
  /// LOGOUT
  /// ==========================
  Future<void> logout() async {
    try {
      final currentToken = token;
      if (currentToken != null && currentToken.isNotEmpty) {
        await _dio.post(ApiConstants.logout, data: {});
      }
    } catch (_) {
      // Clear local session even if server revoke call fails
    } finally {
      await _storage.remove("TOKEN");
      await _storage.remove("REFRESH_TOKEN");
      await _storage.remove("USER");
    }
  }

  Future<void> logoutAll() async {
    try {
      final currentToken = token;
      if (currentToken != null && currentToken.isNotEmpty) {
        await _dio.post(ApiConstants.logoutAll, data: {});
      }
    } catch (_) {
      // Clear local session even if server revoke call fails
    } finally {
      await _storage.remove("TOKEN");
      await _storage.remove("REFRESH_TOKEN");
      await _storage.remove("USER");
    }
  }

  /// ==========================
  /// TOKEN
  /// ==========================
  String? get token => _storage.read("TOKEN");

  bool get isLoggedIn => token != null;

  /// ==========================
  /// CURRENT USER
  /// ==========================
  Map<String, dynamic>? get currentUser {
    final user = _storage.read("USER");

    if (user == null) return null;

    return Map<String, dynamic>.from(user);
  }
}