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
  const SignupScreen({super.key, this.onExplore});

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);

    return AuthScaffold(
      showBackButton: true,
      onExplore: onExplore,
      header: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            TTexts.signupTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: TSizes.xs + 2),
          Container(
            width: 42,
            height: 2.5,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: TSizes.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              'Join Cartify to save delivery addresses and checkout faster.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.84),
                    height: 1.38,
                  ),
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

