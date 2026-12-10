import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/constants/text_string.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TLoginHeader extends StatelessWidget {
  const TLoginHeader({super.key, this.isCheckoutGate = false});

  final bool isCheckoutGate;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCompact = screenHeight < 640;
    final logoSize = isCompact ? 58.0 : 74.0;

    final title = isCheckoutGate ? 'Sign in to Checkout' : TTexts.loginTitle;
    final subTitle = isCheckoutGate
        ? 'Sign in or create an account to complete your order safely.'
        : TTexts.loginSubTitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: logoSize + 18,
          height: logoSize + 18,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: dark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: dark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Image(
            height: logoSize,
            width: logoSize,
            fit: BoxFit.contain,
            image: AssetImage(dark ? TImage.darkAppLogo : TImage.lightAppLogo),
          ),
        ),
        SizedBox(height: isCompact ? TSizes.sm + 4 : TSizes.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: TSizes.xs + 2),
        Container(
          width: 40,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: TSizes.sm),
        Text(
          subTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: dark ? AppColors.darkBody : AppColors.body,
              ),
        ),
      ],
    );
  }
}
