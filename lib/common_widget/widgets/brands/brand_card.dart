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
    this.compact = false,
  });

  final bool showBorder;
  final BrandModel? brand;
  final void Function()? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final displayName =
        (brand?.name.isNotEmpty ?? false) ? brand!.name : 'OjiKart Fresh';
    final count = brand?.productsCount ?? 0;
    final image = brand?.image ?? '';
    final subtitleText = count > 0 ? '$count Products' : 'Fresh Selection';
    final avatarSize = compact ? 40.0 : 52.0;

    return Semantics(
      button: onTap != null,
      label: '$displayName, $subtitleText',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: compact ? 74.0 : 56.0),
          child: TRoundedContainer(
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 8)
                : const EdgeInsets.all(TSizes.sm),
            showBorder: showBorder,
            borderColor: dark ? AppColors.darkBorder : AppColors.border,
            backgroundColor: showBorder
                ? (dark ? AppColors.darkSurface : AppColors.surface)
                : Colors.transparent,
            child: Row(
              children: [
                TCircularImage(
                  width: avatarSize,
                  height: avatarSize,
                  padding: compact ? 5.0 : TSizes.sm,
                  isNetworkImage: image.startsWith('http'),
                  image: image,
                  backgroundColor: dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TBrandTitleWithVerifiedIcon(
                        title: displayName,
                        maxLines: compact ? 2 : 1,
                        textAlign: TextAlign.start,
                        brandTextSize:
                            compact ? TextSizes.medium : TextSizes.large,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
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
