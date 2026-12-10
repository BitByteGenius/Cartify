import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/screens/search/search.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/device/device_utility.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TSearchContainer extends StatelessWidget {
  const TSearchContainer({
    super.key,
    required this.text,
    this.icon = Iconsax.search_normal,
    this.showBackground = true,
    this.showBorder = true,
    this.padding = const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace),
    this.onTap,
  });

  final String text;
  final IconData? icon;
  final bool showBackground, showBorder;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    return GestureDetector(
      onTap: onTap ?? () => Get.to(() => const SearchScreen()),
      child: Padding(
        padding: padding,
        child: Container(
          width: TDeviceUtils.getScreenWidth(),
          padding: const EdgeInsets.all(TSizes.md),
          decoration: BoxDecoration(
            color: showBackground
                ? (dark ? AppColors.darkSurfaceVariant : AppColors.searchField)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: showBorder
                ? Border.all(
                    color: dark ? AppColors.darkBorder : AppColors.border,
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: dark ? AppColors.darkHint : AppColors.hint),
              const SizedBox(width: TSizes.spaceBtwItems),
              Expanded(
                child: Text(
                  text,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: dark ? AppColors.darkHint : AppColors.hint,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
