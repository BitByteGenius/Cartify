import 'package:cartify/common_widget/widgets/images/t_circular_image.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/common_widget/widgets/texts/t_brand_title_text_with_verified_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TBrandCard extends StatelessWidget {
  const TBrandCard({
    super.key,
    required this.showBorder,
    this.brand,
    this.onTap,
  });

  final bool showBorder;
  final BrandModel? brand;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final displayName =
        (brand?.name.isNotEmpty ?? false) ? brand!.name : 'OjiKart Fresh';
    final count = brand?.productsCount ?? 0;
    final image = brand?.image ?? '';

    return GestureDetector(
      onTap: onTap,
      child: TRoundedContainer(
        padding: const EdgeInsets.all(TSizes.sm),
        showBorder: showBorder,
        borderColor: dark ? AppColors.darkBorder : AppColors.border,
        backgroundColor: showBorder
            ? (dark ? AppColors.darkSurface : AppColors.surface)
            : Colors.transparent,
        child: Row(
          children: [
            Flexible(
              child: TCircularImage(
                isNetworkImage: image.startsWith('http'),
                image: image,
                backgroundColor: dark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
              ),
            ),
            const SizedBox(width: TSizes.spaceBtwItems / 2),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TBrandTitleWithVerifiedIcon(
                    title: displayName,
                    brandTextSize: TextSizes.large,
                  ),
                  Text(
                    count > 0 ? '$count Products' : 'Fresh Selection',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
