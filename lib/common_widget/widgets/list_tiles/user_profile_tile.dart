import 'package:cartify/common_widget/widgets/images/t_circular_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TUserProfileTile extends StatelessWidget {
  const TUserProfileTile({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    final authRepo = AuthenticationRepo.instance;
    final theme = Theme.of(context);

    return Obx(() {
      final _ = authRepo.isGuest.value;
      final isLoggedIn = authRepo.isLoggedIn;
      final networkImage = controller.user.value.profilePicture;
      final image = isLoggedIn && networkImage.isNotEmpty
          ? networkImage
          : TImage.user;
      final name = isLoggedIn && controller.user.value.fullName.trim().isNotEmpty
          ? controller.user.value.fullName.trim()
          : isLoggedIn
              ? 'OjiKart Member'
              : 'Guest Shopper';
      final subtitle = isLoggedIn
          ? (controller.user.value.phoneNumber.isNotEmpty
              ? controller.user.value.phoneNumber
              : controller.user.value.email.isNotEmpty
                  ? controller.user.value.email
                  : 'Verified account')
          : 'Sign in with phone to manage orders & addresses';

      return ListTile(
        onTap: isLoggedIn
            ? onPressed
            : () => Get.to(() => const OjiKartLoginScreen()),
        leading: controller.imageUploading.value
            ? const TShimmerEffect(width: 50, height: 50)
            : TCircularImage(
                image: image,
                width: 50,
                height: 50,
                padding: 0,
                isNetworkImage: isLoggedIn && networkImage.isNotEmpty,
              ),
        title: Text(
          name,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.onPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.onPrimary.withValues(alpha: 0.88),
          ),
        ),
        trailing: IconButton(
          onPressed: isLoggedIn
              ? onPressed
              : () => Get.to(() => const OjiKartLoginScreen()),
          icon: Icon(
            isLoggedIn ? Iconsax.edit : Iconsax.login,
            color: AppColors.onPrimary,
          ),
        ),
      );
    });
  }
}
