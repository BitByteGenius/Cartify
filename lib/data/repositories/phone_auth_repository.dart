import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/data/services/auth_api_service.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:dio/dio.dart';

/// Result returned when an OTP is dispatched to a mobile number.
class SendOtpResult {
  const SendOtpResult({
    required this.phoneNumber,
    this.countryCode = '+91',
    this.resendCooldownSeconds = 30,
    this.isNewUser = false,
    this.requestId,
    this.debugOtpHint,
  });

  final String phoneNumber;
  final String countryCode;
  final int resendCooldownSeconds;
  final bool isNewUser;
  final String? requestId;
  final String? debugOtpHint;
}

/// Authenticated session payload returned on successful OTP verification or token refresh.
class AuthSessionResult {
  const AuthSessionResult({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.isNewUser = false,
  });

  final String accessToken;
  final String refreshToken;
  final UserModel user;
  final bool isNewUser;
}

/// Domain contract for OjiKart unified phone authentication (Login & Sign Up).
abstract class AuthRepository {
  Future<SendOtpResult> sendOtp({required String phoneNumber});

  Future<AuthSessionResult> verifyOtp({
    required String phoneNumber,
    required String otp,
  });

  Future<AuthSessionResult?> refreshAuthToken({required String refreshToken});

  Future<void> logout();
}

/// Instant-testable local mock repository accepting any valid 10-digit Indian
/// mobile number (`6-9XXXXXXXXX`) and [validTestOtp] (default `123456`).
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    this.validTestOtp = '123456',
    this.simulatedLatency = const Duration(milliseconds: 350),
  });

  final String validTestOtp;
  final Duration simulatedLatency;

  static final RegExp _indianMobileRegex = RegExp(r'^[6-9]\d{9}$');
  final Set<String> _knownPhones = <String>{};

  Future<void> _delay() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }

  @override
  Future<SendOtpResult> sendOtp({required String phoneNumber}) async {
    final normalized = phoneNumber.trim();
    if (!_indianMobileRegex.hasMatch(normalized)) {
      throw const FormatException(
        'Enter a valid 10-digit Indian mobile number',
      );
    }

    await _delay();
    final isNew = !_knownPhones.contains(normalized);
    return SendOtpResult(
      phoneNumber: normalized,
      resendCooldownSeconds: 30,
      isNewUser: isNew,
      requestId: 'mock_req_${DateTime.now().millisecondsSinceEpoch}',
      debugOtpHint: validTestOtp,
    );
  }

  @override
  Future<AuthSessionResult> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final normalizedPhone = phoneNumber.trim();
    final normalizedOtp = otp.trim();

    if (!_indianMobileRegex.hasMatch(normalizedPhone)) {
      throw const FormatException(
        'Enter a valid 10-digit Indian mobile number',
      );
    }

    await _delay();

    if (normalizedOtp != validTestOtp) {
      throw FormatException(
        'Invalid OTP. Please enter $validTestOtp to verify.',
      );
    }

    final isNew = _knownPhones.add(normalizedPhone);
    final suffix = normalizedPhone.substring(6);
    final user = UserModel(
      id: 'ojikart_usr_$normalizedPhone',
      firstName: isNew ? 'OjiKart' : 'Valued',
      lastName: isNew ? 'Shopper' : 'Member',
      email: '',
      username: 'ojikart_$suffix',
      phoneNumber: '+91$normalizedPhone',
      profilePicture: '',
    );

    return AuthSessionResult(
      accessToken: 'ojk_mock_access_${normalizedPhone}_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'ojk_mock_refresh_$normalizedPhone',
      user: user,
      isNewUser: isNew,
    );
  }

  @override
  Future<AuthSessionResult?> refreshAuthToken({
    required String refreshToken,
  }) async {
    await _delay();
    if (refreshToken.isEmpty) return null;
    final phone = refreshToken.replaceFirst('ojk_mock_refresh_', '');
    if (!_indianMobileRegex.hasMatch(phone)) return null;

    return AuthSessionResult(
      accessToken: 'ojk_mock_access_${phone}_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: refreshToken,
      user: UserModel(
        id: 'ojikart_usr_$phone',
        firstName: 'OjiKart',
        lastName: 'Shopper',
        email: '',
        username: 'ojikart_${phone.substring(6)}',
        phoneNumber: '+91$phone',
        profilePicture: '',
      ),
    );
  }

  @override
  Future<void> logout() async {
    await _delay();
  }
}

/// Production REST implementation wired to [AuthApiService].
///
/// Swap into `AuthenticationRepo` in one line when connecting to live backend OTP.
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({AuthApiService? apiService})
      : _api = apiService ?? AuthApiService.instance;

  final AuthApiService _api;

  Map<String, dynamic> _extractPayload(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is Map) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      return raw;
    }
    if (raw is Map) {
      final mapped = Map<String, dynamic>.from(raw);
      if (mapped['data'] is Map) {
        return Map<String, dynamic>.from(mapped['data'] as Map);
      }
      return mapped;
    }
    return const <String, dynamic>{};
  }

  @override
  Future<SendOtpResult> sendOtp({required String phoneNumber}) async {
    try {
      final response = await _api.sendOtp(phoneNumber: phoneNumber.trim());
      final payload = _extractPayload(response.data);
      return SendOtpResult(
        phoneNumber: phoneNumber.trim(),
        resendCooldownSeconds:
            (payload['resendCooldownSeconds'] as num?)?.toInt() ?? 30,
        isNewUser: payload['isNewUser'] == true,
        requestId: payload['requestId']?.toString(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  @override
  Future<AuthSessionResult> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      final response = await _api.verifyOtp(
        phoneNumber: phoneNumber.trim(),
        otp: otp.trim(),
      );
      final payload = _extractPayload(response.data);
      final userMap = payload['user'] is Map
          ? Map<String, dynamic>.from(payload['user'] as Map)
          : <String, dynamic>{'phoneNumber': '+91${phoneNumber.trim()}'};

      final token = (payload['token'] ?? payload['accessToken'] ?? '').toString();
      if (token.isEmpty) {
        throw const FormatException('Authentication token missing in response.');
      }

      return AuthSessionResult(
        accessToken: token,
        refreshToken: (payload['refreshToken'] ?? '').toString(),
        user: UserModel.fromJson(userMap),
        isNewUser: payload['isNewUser'] == true,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  @override
  Future<AuthSessionResult?> refreshAuthToken({
    required String refreshToken,
  }) async {
    try {
      final response = await _api.refreshToken(refreshToken: refreshToken);
      final payload = _extractPayload(response.data);
      final token = (payload['token'] ?? payload['accessToken'] ?? '').toString();
      if (token.isEmpty) return null;

      final userMap = payload['user'] is Map
          ? Map<String, dynamic>.from(payload['user'] as Map)
          : const <String, dynamic>{};

      return AuthSessionResult(
        accessToken: token,
        refreshToken:
            (payload['refreshToken'] ?? refreshToken).toString(),
        user: UserModel.fromJson(userMap),
      );
    } on DioException catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // Local session cleanup still proceeds when server revoke fails.
    }
  }
}
