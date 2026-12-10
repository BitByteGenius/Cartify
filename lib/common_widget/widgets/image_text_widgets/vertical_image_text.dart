import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TVerticaImageText extends StatelessWidget {
  const TVerticaImageText({
    super.key,
    required this.image,
    required this.title,
    this.textColor = AppColors.onPrimary,
    this.backgroundColor,
    this.onTap,
  });

  final String image, title;
  final Color textColor;
  final Color? backgroundColor;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final isNetwork = image.startsWith('http');

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: TSizes.spaceBtwItems),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              padding: EdgeInsets.all(isNetwork ? 2 : TSizes.sm),
              decoration: BoxDecoration(
                color: backgroundColor ??
                    (dark ? AppColors.darkSurface : AppColors.surface),
                borderRadius: BorderRadius.circular(100),
              ),
              child: ClipOval(
                child: isNetwork
                    ? CachedNetworkImage(
                        imageUrl: image,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const TShimmerEffect(
                          width: 52,
                          height: 52,
                          radius: 100,
                        ),
                        errorWidget: (_, _, _) => Icon(
                          Iconsax.category,
                          color: dark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                      )
                    : Center(
                        child: Image(
                          image: AssetImage(image),
                          fit: BoxFit.cover,
                          color: dark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwItems / 2),
            SizedBox(
              width: 64,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium!
                    .apply(color: textColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
