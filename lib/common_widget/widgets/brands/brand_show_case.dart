import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TBrandShowcase extends StatelessWidget {
  const TBrandShowcase({super.key, required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    return TRoundedContainer(
      showBorder: true,
      padding: const EdgeInsets.all(TSizes.md),
      borderColor: dark ? AppColors.darkBorder : AppColors.border,
      backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
      margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
      child: Column(
        children: [
          const TBrandCard(showBorder: false),
          const SizedBox(height: TSizes.spaceBtwItems),
          Row(
            children: List.generate(
              3,
              (index) => Expanded(
                child: TRoundedContainer(
                  height: 100,
                  radius: 12,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : TSizes.md),
                  backgroundColor: dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  child: Image(
                    fit: BoxFit.contain,
                    image: AssetImage(images[index]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
