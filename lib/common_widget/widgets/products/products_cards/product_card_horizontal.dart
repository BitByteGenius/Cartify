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
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TProductCardHorizontal extends StatelessWidget {
  const TProductCardHorizontal({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final salePercentage = productController.calculateSalePercentage(
      product.price,
      product.salePrice,
    );

    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: product)),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dark ? AppColors.darkBorder : AppColors.border,
          ),
          boxShadow: const [TShadowStyle.verticalProductShadow],
          color: dark ? AppColors.darkSurface : AppColors.surface,
        ),
        child: Row(
          children: [
            TRoundedContainer(
              height: 120,
              radius: 12,
              padding: const EdgeInsets.all(TSizes.sm),
              backgroundColor:
                  dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
              child: Stack(
                children: [
                  SizedBox(
                    height: 104,
                    width: 104,
                    child: TRoundedImage(
                      imageUrl: product.thumbnail,
                      isNetworkImage: product.thumbnail.startsWith('http'),
                      applyImageRadius: true,
                    ),
                  ),
                  if (salePercentage != null)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: TRoundedContainer(
                        radius: 6,
                        backgroundColor: AppColors.discountBadgeBackground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          '$salePercentage%',
                          style: Theme.of(context).textTheme.labelSmall?.apply(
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
                        width: 28,
                        height: 28,
                        size: 15,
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: TSizes.sm, left: TSizes.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: TSizes.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TProductTitleText(
                            title: product.title,
                            smallSize: true,
                            maxLines: 2,
                          ),
                          const SizedBox(height: TSizes.xs),
                          TBrandTitleWithVerifiedIcon(
                            title: product.brand?.name ?? 'Cartify Fresh',
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: TProductPriceText(
                            price: productController.getProductPrice(product),
                          ),
                        ),
                        InkWell(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomRight: Radius.circular(14),
                          ),
                          onTap: () {
                            final cart = Get.isRegistered<CartController>()
                                ? CartController.instance
                                : Get.put(CartController());
                            cart.addToCart(product, quantity: 1);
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
                                child: Icon(
                                  Iconsax.add,
                                  color: AppColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
