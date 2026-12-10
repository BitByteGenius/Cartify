import 'package:cartify/common_widget/widgets/icons/t_circular_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TProductQualityWithAddRemoveButton extends StatelessWidget {
  const TProductQualityWithAddRemoveButton({
    super.key,
    this.quantity = 1,
    this.onAdd,
    this.onRemove,
  });

  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TCircularIcon(
          icon: Iconsax.minus,
          width: 32,
          height: 32,
          size: TSizes.md,
          color: dark ? AppColors.darkHeading : AppColors.heading,
          backgroundColor:
              dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
          onPressed: onRemove,
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        Text(quantity.toString(), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(width: TSizes.spaceBtwItems),
        TCircularIcon(
          icon: Iconsax.add,
          width: 32,
          height: 32,
          size: TSizes.md,
          color: AppColors.onPrimary,
          backgroundColor: AppColors.primary,
          onPressed: onAdd,
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
      ],
    );
  }
}
