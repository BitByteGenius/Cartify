import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/screens/search/search.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TSearchContainer extends StatelessWidget {
  const TSearchContainer({
    super.key,
    required this.text,
    this.icon = Icons.search_rounded,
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
    final hintColor = dark ? AppColors.darkHint : AppColors.hint;
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        onTap: onTap ?? () => Get.to(() => const SearchScreen()),
        child: Padding(
          padding: padding,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(
              horizontal: TSizes.md,
              vertical: 12,
            ),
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
                Icon(icon, size: 20, color: hintColor),
                const SizedBox(width: TSizes.spaceBtwItems),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: hintColor,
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
