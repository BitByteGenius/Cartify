import 'package:cartify/common_widget/widgets/login_singup/form_divider.dart';
import 'package:cartify/common_widget/widgets/login_singup/social_buttons.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/authentication/screens/signup/widgets/signup_form.dart';
import 'package:cartify/features/authentication/screens/widgets/auth_scaffold.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/constants/text_string.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);

    return AuthScaffold(
      showBackButton: true,
      onSkip: onSkip,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: dark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.primaryLight.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              'NEW MEMBER',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: dark ? AppColors.darkHeading : AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
            ),
          ),
          const SizedBox(height: TSizes.sm + 2),
          Text(
            TTexts.signupTitle,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: TSizes.xs),
          Text(
            'Join Cartify to save delivery addresses and checkout faster.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: dark ? AppColors.darkBody : AppColors.body,
                ),
          ),
        ],
      ),
      footer: Column(
        children: [
          TFormDivider(dividerText: TTexts.orSignUpWith.capitalize!),
          const SizedBox(height: TSizes.spaceBtwItems),
          const TSocialButtons(),
          const SizedBox(height: TSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  TTexts.signIn,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: dark ? AppColors.primaryLight : AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
      child: const TSignupForm(),
    );
  }
}

