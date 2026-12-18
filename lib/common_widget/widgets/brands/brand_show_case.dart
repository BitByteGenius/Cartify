import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TBrandShowcase extends StatelessWidget {
  const TBrandShowcase({
    super.key,
    required this.images,
    this.brand,
    this.onTap,
  });

  final List<String> images;
  final BrandModel? brand;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final previewImages = images.take(3).toList(growable: false);
    final screenW = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final tileLogicalSize =
        ((screenW - TSizes.defaultSpace * 2 - TSizes.md * 2 - TSizes.sm * 2) / 3)
            .clamp(72.0, 140.0);
    final cachePx = (tileLogicalSize * dpr).round().clamp(140, 420);

    return RepaintBoundary(
      child: Semantics(
        button: brand != null || onTap != null,
        label: brand?.name ?? 'Brand showcase',
        child: GestureDetector(
          onTap: onTap ??
              (brand == null
                  ? null
                  : () => Get.to(() => BrandProducts(brand: brand))),
          child: TRoundedContainer(
            showBorder: true,
            padding: const EdgeInsets.all(TSizes.md),
            borderColor: dark ? AppColors.darkBorder : AppColors.border,
            backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
            margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TBrandCard(showBorder: false, brand: brand),
                if (previewImages.isNotEmpty) ...[
                  const SizedBox(height: TSizes.spaceBtwItems),
                  _BrandThumbStrip(
                    images: previewImages,
                    cachePx: cachePx,
                    surfaceColor: dark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.surfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandThumbStrip extends StatelessWidget {
  const _BrandThumbStrip({
    required this.images,
    required this.cachePx,
    required this.surfaceColor,
  });

  final List<String> images;
  final int cachePx;
  final Color surfaceColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < images.length; i++) ...[
          if (i > 0) const SizedBox(width: TSizes.sm),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: TRoundedImage(
                imageUrl: images[i],
                isNetworkImage: images[i].startsWith('http'),
                fit: BoxFit.cover,
                borderRadius: 12,
                backgroundColor: surfaceColor,
                memCacheWidth: cachePx,
                memCacheHeight: cachePx,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
