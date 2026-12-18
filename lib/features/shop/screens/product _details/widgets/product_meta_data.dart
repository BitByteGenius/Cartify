import 'package:cartify/common_widget/widgets/image_text_widgets/product_price_text.dart';
import 'package:cartify/common_widget/widgets/images/t_circular_image.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/common_widget/widgets/texts/product_title_text.dart';
import 'package:cartify/common_widget/widgets/texts/t_brand_title_text_with_verified_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TProductMetaData extends StatelessWidget {
  const TProductMetaData({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final controller = ProductController.instance;
    final cfg = AppConfigController.orRegister.config.value;
    final salePercentage = controller.calculateSalePercentage(
       product.price,
       product.salePrice,
     );
    final darkMode = THelperFunction.isDarkMode(context);
    final isSingleProduct =
        product.productType == ProductType.single.name ||
        product.productType == ProductType.single.toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Price & Sale Price
        Row(
          children: [
            /// -- Sale Tag
            if (salePercentage != null)
              TRoundedContainer(
                backgroundColor: AppColors.discountBadgeBackground,
                radius: 8,
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.sm,
                  vertical: TSizes.xs,
                ),
                child: Text(
                  '$salePercentage%',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge!.apply(
                        color: AppColors.discountBadgeText,
                      ),
                ),
              ),
            if (salePercentage != null)
              const SizedBox(width: TSizes.spaceBtwItems),

            //---Price---
            if (isSingleProduct && (product.salePrice ?? 0) > 0)
              Text(
                cfg.formatPrice(product.price),
                style: Theme.of(context).textTheme.titleSmall!.apply(
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (isSingleProduct && (product.salePrice ?? 0) > 0)
              const SizedBox(width: TSizes.spaceBtwItems),
            TProductPriceText(price: controller.getProductPrice(product), isLarge: true),
          ],
        ),
        // Tittle
         TProductTitleText(title: product.title),
        const SizedBox(height: TSizes.spaceBtwItems / 1.5),

        //--- Stock Status----
        Row(
          children: [
            TProductTitleText(title: cfg.statusLabel),
            const SizedBox(width: TSizes.spaceBtwItems),
            Text(controller.getProductStockStatus(product.stock), style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: TSizes.spaceBtwItems / 1.5),

        /// Brand
        Row(
          children: [
            TCircularImage(
              image: product.brand != null ? product.brand!.image: '',
              width: 32,
              height: 32,
              overlayColor: darkMode ? AppColors.primaryLight : AppColors.primary,
            ),
            TBrandTitleWithVerifiedIcon(
              title: product.brand != null ? product.brand!.name : '',
              brandTextSize: TextSizes.medium,
            ),
          ],
        ),
      ],
    );
  }
}
