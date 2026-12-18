import 'dart:async';

import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/phone_auth_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Unified state controller for OjiKart Phone Number Login / Sign Up + OTP verification.
class PhoneAuthController extends GetxController {
  PhoneAuthController({AuthRepository? repository})
      : _fallbackRepository = repository;

  static PhoneAuthController get instance => Get.find();

  static final RegExp indianMobileRegex = RegExp(r'^[6-9]\d{9}$');
  static const int otpLength = 6;
  static const int defaultResendSeconds = 30;

  final AuthRepository? _fallbackRepository;
  final TextEditingController phoneController = TextEditingController();

  final RxString phoneDigits = ''.obs;
  final RxString phoneErrorText = ''.obs;
  final RxBool isSendingOtp = false.obs;

  final RxString otpDigits = ''.obs;
  final RxString otpErrorText = ''.obs;
  final RxBool isVerifyingOtp = false.obs;
  final RxBool isNewUserFlow = false.obs;
  final RxnString debugOtpHint = RxnString();

  final RxInt resendSecondsRemaining = defaultResendSeconds.obs;

  Timer? _resendTimer;

  bool get isPhoneValid => indianMobileRegex.hasMatch(phoneDigits.value);

  bool get canSubmitPhone => isPhoneValid && !isSendingOtp.value;

  bool get canSubmitOtp =>
      otpDigits.value.length == otpLength && !isVerifyingOtp.value;

  bool get canResendOtp =>
      resendSecondsRemaining.value == 0 && !isSendingOtp.value;

  String get formattedTimer {
    final seconds = resendSecondsRemaining.value.clamp(0, 59);
    return '00:${seconds.toString().padLeft(2, '0')}';
  }

  void onPhoneChanged(String raw) {
    final sanitized = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final clamped =
        sanitized.length > 10 ? sanitized.substring(0, 10) : sanitized;
    phoneDigits.value = clamped;

    if (clamped.length == 10 && !indianMobileRegex.hasMatch(clamped)) {
      phoneErrorText.value =
          AppConfigController.orRegister.config.value.invalidMobileMessage;
    } else if (phoneErrorText.value.isNotEmpty) {
      phoneErrorText.value = '';
    }
  }

  void clearPhone() {
    phoneController.clear();
    phoneDigits.value = '';
    phoneErrorText.value = '';
  }

  void onOtpChanged(String raw) {
    final sanitized = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final clamped = sanitized.length > otpLength
        ? sanitized.substring(0, otpLength)
        : sanitized;
    otpDigits.value = clamped;
    if (otpErrorText.value.isNotEmpty) {
      otpErrorText.value = '';
    }
  }

  void resetOtpState() {
    otpDigits.value = '';
    otpErrorText.value = '';
    isVerifyingOtp.value = false;
  }

  Future<SendOtpResult?> requestOtp() async {
    if (!isPhoneValid) {
      phoneErrorText.value =
          AppConfigController.orRegister.config.value.invalidMobileMessage;
      return null;
    }
    if (isSendingOtp.value) return null;

    try {
      isSendingOtp.value = true;
      phoneErrorText.value = '';

      final result = await _sendOtpInternal(phoneDigits.value);
      isNewUserFlow.value = result.isNewUser;
      debugOtpHint.value = result.debugOtpHint;
      resetOtpState();
      _startResendTimer(seconds: result.resendCooldownSeconds);
      return result;
    } catch (e) {
      phoneErrorText.value = _cleanErrorMessage(e);
      return null;
    } finally {
      isSendingOtp.value = false;
    }
  }

  Future<bool> resendOtp() async {
    if (!canResendOtp) return false;
    try {
      isSendingOtp.value = true;
      otpErrorText.value = '';
      final result = await _sendOtpInternal(phoneDigits.value);
      debugOtpHint.value = result.debugOtpHint;
      _startResendTimer(seconds: result.resendCooldownSeconds);
      return true;
    } catch (e) {
      otpErrorText.value = _cleanErrorMessage(e);
      return false;
    } finally {
      isSendingOtp.value = false;
    }
  }

  Future<bool> verifyOtp([String? overrideCode]) async {
    final code = (overrideCode ?? otpDigits.value).trim();
    if (code.length != otpLength || isVerifyingOtp.value) {
      return false;
    }

    try {
      isVerifyingOtp.value = true;
      otpErrorText.value = '';

      if (_fallbackRepository != null) {
        await _fallbackRepository.verifyOtp(
          phoneNumber: phoneDigits.value,
          otp: code,
        );
      } else if (Get.isRegistered<AuthenticationRepo>()) {
        await AuthenticationRepo.instance.verifyPhoneOtpAndSignIn(
          phoneNumber: phoneDigits.value,
          otp: code,
        );
      } else {
        await MockAuthRepository().verifyOtp(
          phoneNumber: phoneDigits.value,
          otp: code,
        );
      }

      _resendTimer?.cancel();
      return true;
    } catch (e) {
      otpErrorText.value = _cleanErrorMessage(e);
      return false;
    } finally {
      isVerifyingOtp.value = false;
    }
  }

  Future<SendOtpResult> _sendOtpInternal(String phone) {
    if (_fallbackRepository != null) {
      return _fallbackRepository.sendOtp(phoneNumber: phone);
    }
    if (Get.isRegistered<AuthenticationRepo>()) {
      return AuthenticationRepo.instance.sendPhoneOtp(phoneNumber: phone);
    }
    return MockAuthRepository().sendOtp(phoneNumber: phone);
  }

  void _startResendTimer({int seconds = defaultResendSeconds}) {
    _resendTimer?.cancel();
    resendSecondsRemaining.value = seconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSecondsRemaining.value <= 1) {
        resendSecondsRemaining.value = 0;
        timer.cancel();
      } else {
        resendSecondsRemaining.value -= 1;
      }
    });
  }

  String _cleanErrorMessage(Object error) {
    final raw = error.toString();
    if (raw.startsWith('FormatException: ')) {
      return raw.substring('FormatException: '.length);
    }
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length);
    }
    return raw;
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    phoneController.dispose();
    super.onClose();
  }
}
