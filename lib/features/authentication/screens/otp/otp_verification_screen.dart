import 'dart:math' as math;

import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/authentication/controllers/phone_auth_controller.dart';
import 'package:cartify/features/authentication/screens/login/widgets/oji_kart_brand_logo.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Minimalist OjiKart OTP verification screen supporting 6-digit PIN boxes,
/// SMS one-time-code autofill, paste auto-fill, 30-second resend timer,
/// and damped error shake animation.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.controller,
    this.onVerifiedSuccess,
  });

  final String phoneNumber;
  final PhoneAuthController? controller;
  final VoidCallback? onVerifiedSuccess;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  late final PhoneAuthController _authController;
  late final bool _ownsController;
  late final TextEditingController _otpTextController;
  late final FocusNode _otpFocusNode;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _authController = widget.controller!;
      _ownsController = false;
    } else if (Get.isRegistered<PhoneAuthController>()) {
      _authController = PhoneAuthController.instance;
      _ownsController = false;
    } else {
      _authController = Get.put(PhoneAuthController());
      _ownsController = true;
    }

    if (_authController.phoneDigits.value != widget.phoneNumber) {
      _authController.phoneDigits.value = widget.phoneNumber;
    }

    _otpTextController = TextEditingController();
    _otpFocusNode = FocusNode();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _otpFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _otpTextController.dispose();
    _otpFocusNode.dispose();
    _shakeController.dispose();
    if (_ownsController && Get.isRegistered<PhoneAuthController>()) {
      Get.delete<PhoneAuthController>();
    }
    super.dispose();
  }

  Future<void> _submitOtp(String code) async {
    if (code.length != PhoneAuthController.otpLength) return;
    FocusScope.of(context).unfocus();

    final ok = await _authController.verifyOtp(code);
    if (!mounted) return;

    if (ok) {
      HapticFeedback.lightImpact();
      if (widget.onVerifiedSuccess != null) {
        widget.onVerifiedSuccess!();
      } else if (Get.key.currentState != null) {
        Get.offAll(() => const NavigationMenu());
      }
    } else {
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0.0);
      _otpFocusNode.requestFocus();
    }
  }

  Future<void> _handleResend() async {
    final sent = await _authController.resendOtp();
    if (!mounted) return;
    if (sent) {
      _otpTextController.clear();
      _authController.onOtpChanged('');
      _otpFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            key: const Key('otp_back_button'),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: Color(0xFF111827),
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Obx(
            () => Text(
              AppConfigController.orRegister.config.value.otpVerificationTitle,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          centerTitle: false,
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0.0, constraints.maxHeight - 36),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const OjiKartBrandLogo(size: 44, borderRadius: 12),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Obx(
                                  () => Text(
                                    AppConfigController
                                        .orRegister.config.value.otpSentMessage,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF4B5563),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Obx(
                                () => Text(
                                  '${AppConfigController.orRegister.config.value.countryCode} ${widget.phoneNumber}',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF111827),
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              TextButton(
                                key: const Key('otp_edit_phone_btn'),
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: const Color(0xFFF2F8F9),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: Obx(
                                  () => Text(
                                    AppConfigController
                                        .orRegister.config.value.editPhoneLabel,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),

                          // 6-digit PIN input with shake animation on invalid OTP
                          Obx(() {
                            final code = _authController.otpDigits.value;
                            final error = _authController.otpErrorText.value;
                            final isVerifying =
                                _authController.isVerifyingOtp.value;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedBuilder(
                                  animation: _shakeController,
                                  builder: (context, child) {
                                    final t = _shakeController.value;
                                    final dx = t == 0
                                        ? 0.0
                                        : math.sin(t * math.pi * 4) *
                                            (1 - t) *
                                            10.0;
                                    return Transform.translate(
                                      offset: Offset(dx, 0),
                                      child: child,
                                    );
                                  },
                                  child: _OtpPinBoxRow(
                                    controller: _otpTextController,
                                    focusNode: _otpFocusNode,
                                    code: code,
                                    hasError: error.isNotEmpty,
                                    enabled: !isVerifying,
                                    onChanged: (value) {
                                      _authController.onOtpChanged(value);
                                      if (value.length ==
                                          PhoneAuthController.otpLength) {
                                        _submitOtp(value);
                                      }
                                    },
                                  ),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: error.isNotEmpty
                                      ? Padding(
                                          key: const Key('otp_error_text'),
                                          padding:
                                              const EdgeInsets.only(top: 10),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.error_outline_rounded,
                                                size: 15,
                                                color: AppColors.error,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  error,
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            );
                          }),

                          const SizedBox(height: 20),

                          // 30-second countdown timer & Resend SMS CTA
                          Obx(() {
                            final remaining =
                                _authController.resendSecondsRemaining.value;
                            final canResend = _authController.canResendOtp;
                            final isSending =
                                _authController.isSendingOtp.value;
                            final hint = _authController.debugOtpHint.value;
                            final cfg =
                                AppConfigController.orRegister.config.value;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        remaining > 0
                                            ? '${cfg.resendSmsInPrefix} ${_authController.formattedTimer}'
                                            : cfg.didNotReceiveOtpText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      key: const Key('otp_resend_btn'),
                                      onPressed:
                                          canResend ? _handleResend : null,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        isSending
                                            ? cfg.sendingLabel
                                            : cfg.resendSmsLabel,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: canResend
                                              ? AppColors.primary
                                              : const Color(0xFF9CA3AF),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (hint != null && hint.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF2F8F9),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFFD5E9EC),
                                      ),
                                    ),
                                    child: Text(
                                      '${cfg.demoOtpPrefix} $hint',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          }),
                        ],
                      ),

                      // Verify & Continue CTA
                      Padding(
                        padding: const EdgeInsets.only(top: 28),
                        child: Obx(() {
                          final canSubmit = _authController.canSubmitOtp;
                          final isLoading =
                              _authController.isVerifyingOtp.value;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 52,
                            decoration: BoxDecoration(
                              color: canSubmit || isLoading
                                  ? AppColors.primary
                                  : const Color(0xFF9CA3AF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                key: const Key('otp_verify_button'),
                                borderRadius: BorderRadius.circular(14),
                                onTap: canSubmit
                                    ? () => _submitOtp(
                                          _authController.otpDigits.value,
                                        )
                                    : null,
                                child: Center(
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          AppConfigController
                                              .orRegister
                                              .config
                                              .value
                                              .verifyAndContinueLabel,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OtpPinBoxRow extends StatelessWidget {
  const _OtpPinBoxRow({
    required this.controller,
    required this.focusNode,
    required this.code,
    required this.hasError,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String code;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? () => focusNode.requestFocus() : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: List.generate(PhoneAuthController.otpLength, (index) {
              final char = index < code.length ? code[index] : '';
              final isActive = focusNode.hasFocus && index == code.length;
              final isFilled = char.isNotEmpty;

              final borderColor = hasError
                  ? AppColors.error
                  : (isActive || isFilled)
                      ? AppColors.primary
                      : const Color(0xFFE2E8F0);

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == PhoneAuthController.otpLength - 1 ? 0 : 8,
                  ),
                  child: AnimatedContainer(
                    key: Key('otp_pin_box_$index'),
                    duration: const Duration(milliseconds: 150),
                    height: 54,
                    decoration: BoxDecoration(
                      color: isFilled
                          ? const Color(0xFFF9FCFA)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: borderColor,
                        width: (isActive || isFilled || hasError) ? 1.5 : 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      char,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          // Overlay backing TextField for reliable SMS autofill, paste, and keyboard input
          Positioned.fill(
            child: Opacity(
              opacity: 0.01,
              child: TextField(
                key: const Key('otp_pin_hidden_input'),
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: PhoneAuthController.otpLength,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(
                    PhoneAuthController.otpLength,
                  ),
                ],
                onChanged: onChanged,
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  fillColor: Colors.transparent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
