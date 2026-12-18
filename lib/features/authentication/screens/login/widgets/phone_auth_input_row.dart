import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/authentication/screens/login/widgets/oji_kart_brand_logo.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Blinkit-inspired two-tile phone input row:
/// - Left: `52dp x 52dp` country flag box (`12dp` radius) with Indian tricolor
/// - Right: `Expanded` `52dp` mobile field with `+91` prefix, SMS autofill, and clear `x`
class PhoneAuthInputRow extends StatelessWidget {
  const PhoneAuthInputRow({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hasFocus,
    required this.hasDigits,
    required this.onChanged,
    required this.onClear,
    this.onSubmitted,
    this.errorText,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasFocus;
  final bool hasDigits;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onSubmitted;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final borderColor = hasError
        ? AppColors.error
        : hasFocus
            ? AppColors.primary
            : const Color(0xFFE2E8F0);
    final borderWidth = (hasFocus || hasError) ? 1.5 : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Country Flag Box
            Container(
              key: const Key('phone_flag_box'),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1.0,
                ),
              ),
              alignment: Alignment.center,
              child: const IndianFlagIcon(width: 28, height: 19),
            ),
            const SizedBox(width: 10),

            // 2. Expanded Mobile Number Input Field
            Expanded(
              child: AnimatedContainer(
                key: const Key('phone_input_container'),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: borderWidth,
                  ),
                ),
                child: Obx(() {
                  final cfg = AppConfigController.orRegister.config.value;
                  return Row(
                    children: [
                      Text(
                        cfg.countryCode,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          key: const Key('phone_number_text_field'),
                          controller: controller,
                          focusNode: focusNode,
                          enabled: enabled,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [
                            AutofillHints.telephoneNumberNational,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          onChanged: onChanged,
                          onSubmitted: (_) => onSubmitted?.call(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                            letterSpacing: 0.4,
                          ),
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            filled: false,
                            fillColor: Colors.transparent,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: cfg.enterMobileHint,
                            hintStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF8A94A6),
                              letterSpacing: 0.0,
                            ),
                          ),
                        ),
                      ),
                      if (hasDigits && enabled)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('phone_clear_button'),
                            onTap: onClear,
                            borderRadius: BorderRadius.circular(16),
                            child: const SizedBox(
                              width: 30,
                              height: 30,
                              child: Center(
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: hasError
              ? Padding(
                  key: const Key('phone_error_text'),
                  padding: const EdgeInsets.only(top: 6, left: 64),
                  child: Text(
                    errorText!,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.error,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
