import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/authentication/controllers/login/login_controller.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TSocialButtons extends StatelessWidget {
  const TSocialButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    final dark = THelperFunction.isDarkMode(context);
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;
    final bgColor = dark ? AppColors.darkSurface : AppColors.surface;
    final labelColor = dark ? AppColors.darkHeading : AppColors.heading;

    return Row(
      children: [
        Expanded(
          child: _SocialButtonCard(
            label: 'Google',
            assetPath: TImage.google,
            bgColor: bgColor,
            borderColor: borderColor,
            labelColor: labelColor,
            onPressed: () => controller.signInWithGoogle(),
          ),
        ),
        const SizedBox(width: TSizes.sm + 4),
        Expanded(
          child: _SocialButtonCard(
            label: 'Facebook',
            assetPath: TImage.facebook,
            bgColor: bgColor,
            borderColor: borderColor,
            labelColor: labelColor,
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _SocialButtonCard extends StatelessWidget {
  const _SocialButtonCard({
    required this.label,
    required this.assetPath,
    required this.bgColor,
    required this.borderColor,
    required this.labelColor,
    required this.onPressed,
  });

  final String label;
  final String assetPath;
  final Color bgColor;
  final Color borderColor;
  final Color labelColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: labelColor,
        side: BorderSide(color: borderColor),
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Image(
            width: TSizes.iconMd - 2,
            height: TSizes.iconMd - 2,
            image: AssetImage(assetPath),
          ),
          const SizedBox(width: TSizes.sm),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
