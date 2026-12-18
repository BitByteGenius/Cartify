import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/images/t_circular_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/screens/profile/widgets/change_name.dart';
import 'package:cartify/features/personalization/screens/profile/widgets/profile_menu.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = UserController.orRegister;
    return Scaffold(
      appBar: TAppBar(showBackArrow: true, title: const Text('Profile')),
      //-----Body-----
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              children: [
                // Profile Picture
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Obx(() {
                        final networkImage = controller.user.value.profilePicture;
                        final image =
                            networkImage.isNotEmpty ? networkImage : TImage.user;
                        return controller.imageUploading.value
                            ? const TShimmerEffect(width: 80, height: 80)
                            : TCircularImage(
                                image: image,
                                width: 80,
                                height: 80,
                                isNetworkImage: networkImage.isNotEmpty,
                              );
                      }),
                      TextButton(
                        onPressed: controller.uploadUserProfilePicture,
                        child: const Text('Change Profile Picture'),
                      ),
                    ],
                  ),
                ),

                // Profile Information Section
                const SizedBox(height: TSizes.spaceBtwItems / 2),
                const Divider(),
                const SizedBox(height: TSizes.spaceBtwItems),
                const TSectionHeading(
                  title: 'Profile Information',
                  showActionButton: false,
                ),
                const SizedBox(height: TSizes.spaceBtwItems),

                Obx(() {
                  final u = controller.user.value;
                  final displayName =
                      u.fullName.trim().isNotEmpty ? u.fullName.trim() : '-';
                  final username = u.username.trim().isNotEmpty
                      ? u.displayUsername
                      : '-';
                  final userId = u.id.trim().isNotEmpty ? u.id : '-';
                  final email = u.email.trim().isNotEmpty ? u.email : '-';
                  final phone =
                      u.phoneNumber.trim().isNotEmpty ? u.phoneNumber : '-';

                  return Column(
                    children: [
                      TProfileMenu(
                        key: const Key('profile_name_row'),
                        title: 'Name',
                        value: displayName,
                        onPressed: () => Get.to(() => const ChangeName()),
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      TProfileMenu(
                        title: 'Username',
                        value: username,
                        onPressed: () {},
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      const Divider(),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      const TSectionHeading(
                        title: 'Personal Information',
                        showActionButton: false,
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      TProfileMenu(
                        title: 'User Id',
                        value: userId,
                        icon: Iconsax.copy,
                        onPressed: () {
                          if (u.id.isEmpty) return;
                          Clipboard.setData(ClipboardData(text: u.id));
                          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                            const SnackBar(
                              content: Text('User ID copied'),
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      TProfileMenu(
                        title: 'E-Mail',
                        value: email,
                        onPressed: () {},
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      TProfileMenu(
                        title: 'Phone Number',
                        value: phone,
                        onPressed: () {},
                      ),
                    ],
                  );
                }),

                const SizedBox(height: TSizes.spaceBtwItems),
                const Divider(),
                const SizedBox(height: TSizes.spaceBtwItems),

                Center(
                  child: TextButton(
                    onPressed: controller.deleteAccountWarningPopup,
                    child: const Text(
                      'Delete Account',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
