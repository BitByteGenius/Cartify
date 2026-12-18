import 'dart:math' as math;

import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/phone_auth_repository.dart';
import 'package:cartify/features/authentication/controllers/phone_auth_controller.dart';
import 'package:cartify/features/authentication/screens/login/widgets/oji_kart_brand_logo.dart';
import 'package:cartify/features/authentication/screens/login/widgets/phone_auth_input_row.dart';
import 'package:cartify/features/authentication/screens/login/widgets/product_marquee_wall.dart';
import 'package:cartify/features/authentication/screens/otp/otp_verification_screen.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Unified Blinkit-inspired Phone Number Login / Sign Up screen for **OjiKart**.
///
/// Features:
/// - Edge-to-edge white surface with 4-row 60fps infinite product marquee
/// - Smooth bottom white gradient melting into centered OjiKart squircle logo
/// - Floating `"Skip login"` pill for instant guest browsing
/// - Keyboard-aware collapsing marquee so logo, input, and CTA never overflow
/// - Direct transition to [OtpVerificationScreen] on valid 10-digit Indian mobile
class OjiKartLoginScreen extends StatefulWidget {
  const OjiKartLoginScreen({
    super.key,
    this.isCheckoutGate = false,
    this.onSkipLogin,
    this.onVerifiedSuccess,
    this.authRepository,
  });

  final bool isCheckoutGate;
  final VoidCallback? onSkipLogin;
  final VoidCallback? onVerifiedSuccess;
  final AuthRepository? authRepository;

  @override
  State<OjiKartLoginScreen> createState() => _OjiKartLoginScreenState();
}

class _OjiKartLoginScreenState extends State<OjiKartLoginScreen> {
  late final PhoneAuthController _controller;
  late final bool _ownsController;
  late final FocusNode _phoneFocusNode;
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    if (widget.authRepository != null) {
      _controller = PhoneAuthController(repository: widget.authRepository);
      _ownsController = true;
    } else if (Get.isRegistered<PhoneAuthController>()) {
      _controller = PhoneAuthController.instance;
      _ownsController = false;
    } else {
      _controller = Get.put(PhoneAuthController());
      _ownsController = true;
    }

    if (!Get.isRegistered<AppConfigController>()) {
      Get.put(AppConfigController());
    }

    _phoneFocusNode = FocusNode()..addListener(_handleFocusChange);
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        final cfg = AppConfigController.instance.config.value;
        _showLegalSheet(
          title: cfg.termsTitle,
          body: cfg.termsBody,
        );
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        final cfg = AppConfigController.instance.config.value;
        _showLegalSheet(
          title: cfg.privacyTitle,
          body: cfg.privacyBody,
        );
      };
  }

  void _handleFocusChange() {
    if (!mounted) return;
    if (_hasFocus != _phoneFocusNode.hasFocus) {
      setState(() {
        _hasFocus = _phoneFocusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _phoneFocusNode.removeListener(_handleFocusChange);
    _phoneFocusNode.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    if (_ownsController) {
      if (Get.isRegistered<PhoneAuthController>() &&
          identical(PhoneAuthController.instance, _controller)) {
        Get.delete<PhoneAuthController>();
      } else {
        _controller.dispose();
      }
    }
    super.dispose();
  }

  void _handleSkipLogin() {
    HapticFeedback.selectionClick();
    if (widget.onSkipLogin != null) {
      widget.onSkipLogin!();
      return;
    }
    if (widget.isCheckoutGate && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    if (Get.isRegistered<AuthenticationRepo>()) {
      AuthenticationRepo.instance.continueAsGuest();
    }
  }

  Future<void> _handleContinue() async {
    if (!_controller.canSubmitPhone) return;
    FocusScope.of(context).unfocus();

    final otpResult = await _controller.requestOtp();
    if (!mounted || otpResult == null) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OtpVerificationScreen(
          phoneNumber: otpResult.phoneNumber,
          controller: _controller,
          onVerifiedSuccess: widget.onVerifiedSuccess,
        ),
      ),
    );
  }

  void _showLegalSheet({
    required String title,
    required String body,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF4B5563),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final screenWidth = media.size.width;
    final topSafe = media.padding.top;
    final bottomSafe = media.padding.bottom;
    final keyboardInset = media.viewInsets.bottom;

    final isKeyboardOpen = keyboardInset > 40 || _hasFocus;
    final isCompactScreen = screenHeight < 660;
    final isNarrowWidth = screenWidth < 370;

    final expandedMarqueeHeight = isCompactScreen
        ? (screenHeight * 0.36).clamp(170.0, 235.0)
        : (screenHeight * 0.50).clamp(260.0, 445.0);
    final collapsedMarqueeHeight =
        (topSafe + 64.0).clamp(76.0, 128.0);
    final marqueeHeight =
        isKeyboardOpen ? collapsedMarqueeHeight : expandedMarqueeHeight;
    final tileSize = isCompactScreen ? 74.0 : 88.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Column(
              children: [
                // A. Top Animated Product Marquee Wall (smoothly collapses on keyboard)
                AnimatedContainer(
                  key: const Key('login_marquee_container'),
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  height: marqueeHeight,
                  width: double.infinity,
                  child: ProductMarqueeWall(
                    tileSize: tileSize,
                    horizontalGap: isCompactScreen ? 10 : 12,
                    verticalGap: isCompactScreen ? 10 : 12,
                  ),
                ),

                // B-E. Brand Identity, Phone Input, Continue CTA & Legal Footer
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.only(bottom: keyboardInset),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(0.0, constraints.maxHeight),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  children: [
                                    // OjiKart App Logo centered over gradient transition
                                    OjiKartBrandLogo(
                                      size: isCompactScreen ? 60 : 68,
                                      borderRadius: 18,
                                    ),
                                    SizedBox(height: isCompactScreen ? 10 : 14),

                                    // Official Tagline Heading from AppConfig
                                    Obx(() {
                                      final cfg = AppConfigController
                                          .instance.config.value;
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            widget.isCheckoutGate
                                                ? cfg.checkoutGateTitle
                                                : cfg.appTagline,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize:
                                                  isNarrowWidth ? 21 : 23,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF111827),
                                              letterSpacing: -0.4,
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 7),
                                          Text(
                                            cfg.loginSubtitle,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF4B5563),
                                            ),
                                          ),
                                        ],
                                      );
                                    }),
                                    SizedBox(height: isCompactScreen ? 16 : 22),

                                    // C. Phone Number Input Row
                                    Obx(() {
                                      final digits =
                                          _controller.phoneDigits.value;
                                      final error =
                                          _controller.phoneErrorText.value;
                                      final isLoading =
                                          _controller.isSendingOtp.value;
                                      return PhoneAuthInputRow(
                                        controller: _controller.phoneController,
                                        focusNode: _phoneFocusNode,
                                        hasFocus: _hasFocus,
                                        hasDigits: digits.isNotEmpty,
                                        errorText: error,
                                        enabled: !isLoading,
                                        onChanged: _controller.onPhoneChanged,
                                        onClear: _controller.clearPhone,
                                        onSubmitted: _handleContinue,
                                      );
                                    }),
                                    const SizedBox(height: 16),

                                    // D. Primary "Continue" CTA Button
                                    Obx(() {
                                      final enabled =
                                          _controller.canSubmitPhone;
                                      final isLoading =
                                          _controller.isSendingOtp.value;
                                      return AnimatedContainer(
                                        key: const Key('continue_cta_container'),
                                        duration:
                                            const Duration(milliseconds: 220),
                                        curve: Curves.easeOut,
                                        width: double.infinity,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: (enabled || isLoading)
                                              ? AppColors.primary
                                              : const Color(0xFF9CA3AF),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          boxShadow: enabled
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.primary
                                                        .withValues(
                                                            alpha: 0.24),
                                                    blurRadius: 12,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            key: const Key('continue_cta_button'),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            onTap: enabled
                                                ? _handleContinue
                                                : null,
                                            child: Center(
                                              child: isLoading
                                                  ? const SizedBox(
                                                      width: 22,
                                                      height: 22,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : Text(
                                                      AppConfigController
                                                          .orRegister
                                                          .config
                                                          .value
                                                          .continueCtaLabel,
                                                      style: const TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),

                              // E. Legal Footer anchored cleanly above bottom safe area
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  16,
                                  24,
                                  math.max(16.0, bottomSafe + 14.0),
                                ),
                                child: Obx(() {
                                  final cfg = AppConfigController
                                      .orRegister.config.value;
                                  return Text.rich(
                                    TextSpan(
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF6B7280),
                                        height: 1.4,
                                      ),
                                      children: [
                                        TextSpan(text: '${cfg.byContinuingAgree} '),
                                        TextSpan(
                                          text: cfg.termsTitle,
                                          recognizer: _termsRecognizer,
                                          style: const TextStyle(
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: Color(0xFF6B7280),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const TextSpan(text: ' & '),
                                        TextSpan(
                                          text: cfg.privacyTitle,
                                          recognizer: _privacyRecognizer,
                                          style: const TextStyle(
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: Color(0xFF6B7280),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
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
              ],
            ),

            // Top-left back pill when opened as Checkout auth gate
            if (widget.isCheckoutGate)
              Positioned(
                top: topSafe + 12,
                left: 16,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('login_back_button'),
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ),
              ),

            // Top-right floating "Skip login" pill button
            Positioned(
              top: topSafe + 12,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: const Key('skip_login_pill_button'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: _handleSkipLogin,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      child: Obx(
                        () => Text(
                          AppConfigController
                              .orRegister.config.value.skipLoginLabel,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
