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
  });

  final List<String> images;
  final BrandModel? brand;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final previewImages = images.take(3).toList();

    return GestureDetector(
      onTap: brand == null ? null : () => Get.to(() => BrandProducts(brand: brand)),
      child: TRoundedContainer(
        showBorder: true,
        padding: const EdgeInsets.all(TSizes.md),
        borderColor: dark ? AppColors.darkBorder : AppColors.border,
        backgroundColor: dark ? AppColors.darkSurface : AppColors.surface,
        margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
        child: Column(
          children: [
            TBrandCard(showBorder: false, brand: brand),
            if (previewImages.isNotEmpty) ...[
              const SizedBox(height: TSizes.spaceBtwItems),
              Row(
                children: List.generate(
                  previewImages.length,
                  (index) => Expanded(
                    child: TRoundedContainer(
                      height: 96,
                      radius: 12,
                      margin: EdgeInsets.only(
                        right: index == previewImages.length - 1 ? 0 : TSizes.sm,
                      ),
                      backgroundColor: dark
                          ? AppColors.darkSurfaceVariant
                          : AppColors.surfaceVariant,
                      child: TRoundedImage(
                        imageUrl: previewImages[index],
                        isNetworkImage: previewImages[index].startsWith('http'),
                        fit: BoxFit.cover,
                        borderRadius: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
