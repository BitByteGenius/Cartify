import 'package:cartify/common_widget/styles/shadows.dart';
import 'package:cartify/common_widget/widgets/icons/t_circular_icon.dart';
import 'package:cartify/common_widget/widgets/image_text_widgets/product_price_text.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/common_widget/widgets/texts/product_title_text.dart';
import 'package:cartify/common_widget/widgets/texts/t_brand_title_text_with_verified_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TProductCardVertical extends StatelessWidget {
  const TProductCardVertical({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final salePercentage = controller.calculateSalePercentage(
      product.price,
      product.salePrice,
    );
    final dark = THelperFunction.isDarkMode(context);
    final thumbnail =
        product.thumbnail.isNotEmpty ? product.thumbnail : TImage.productImage1;
    final isNetworkThumbnail = thumbnail.startsWith('http');

    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: product)),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          boxShadow: const [TShadowStyle.verticalProductShadow],
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dark ? AppColors.darkBorder : AppColors.border,
          ),
          color: dark ? AppColors.darkSurface : AppColors.surface,
        ),
        child: Column(
          children: [
            TRoundedContainer(
              height: 180,
              width: 180,
              radius: 12,
              padding: const EdgeInsets.all(TSizes.sm),
              backgroundColor:
                  dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
              child: Stack(
                children: [
                  Center(
                    child: TRoundedImage(
                      imageUrl: thumbnail,
                      applyImageRadius: true,
                      isNetworkImage: isNetworkThumbnail,
                    ),
                  ),
                  if (salePercentage != null)
                    Positioned(
                      top: 8,
                      left: 4,
                      child: TRoundedContainer(
                        radius: 8,
                        backgroundColor: AppColors.discountBadgeBackground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: TSizes.sm,
                          vertical: TSizes.xs,
                        ),
                        child: Text(
                          '$salePercentage%',
                          style: Theme.of(context).textTheme.labelLarge!.apply(
                                color: AppColors.discountBadgeText,
                              ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Obx(() {
                      final wishlist = Get.isRegistered<WishlistController>()
                          ? WishlistController.instance
                          : Get.put(WishlistController());
                      final isFav = wishlist.isFavourite(product.id);
                      return TCircularIcon(
                        icon: isFav ? Iconsax.heart5 : Iconsax.heart,
                        color: isFav
                            ? AppColors.error
                            : (dark ? AppColors.darkHint : AppColors.hint),
                        onPressed: () => wishlist.toggleFavorite(product.id),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwItems / 2),
            Padding(
              padding: const EdgeInsets.only(left: TSizes.sm, right: TSizes.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TProductTitleText(title: product.title, smallSize: true),
                  const SizedBox(height: TSizes.spaceBtwItems / 2),
                  TBrandTitleWithVerifiedIcon(title: product.brand?.name ?? ''),
                ],
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((product.productType ==
                                  ProductType.single.toString() ||
                              product.productType == ProductType.single.name) &&
                          (product.salePrice ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: TSizes.sm),
                          child: Text(
                            '₹${product.price}',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium!
                                .apply(
                                  color: dark ? AppColors.darkHint : AppColors.hint,
                                  decoration: TextDecoration.lineThrough,
                                ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(left: TSizes.sm),
                        child: TProductPriceText(
                          price: controller.getProductPrice(product),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomRight: Radius.circular(14),
                  ),
                  onTap: () {
                    final cartController = Get.isRegistered<CartController>()
                        ? CartController.instance
                        : Get.put(CartController());
                    cartController.addToCart(product, quantity: 1);
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomRight: Radius.circular(14),
                      ),
                    ),
                    child: const SizedBox(
                      width: TSizes.iconLg * 1.2,
                      height: TSizes.iconLg * 1.2,
                      child: Center(
                        child: Icon(Iconsax.add, color: AppColors.onPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
