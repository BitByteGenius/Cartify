import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/curved_edges/curved_edge_widget.dart';
import 'package:cartify/common_widget/widgets/icons/t_circular_icon.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/product/images_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TProductImageSlider extends StatelessWidget {
  const TProductImageSlider({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);

    final controller = Get.put(ImagesController());
    final images = controller.getAllProductImages(product);

    return TCurvedEdgeWidget(
      child: Container(
        color: dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
        child: Stack(
          children: [
            // -----Main Lagrge Image----
            SizedBox(
              height: 400,
              child: Padding(
                padding: EdgeInsets.all(TSizes.productImageRadius * 2),
                child: Center(
                  child: Obx(() {
                    final image = controller.selectedProductImage.value;
                    return GestureDetector(
                      onTap: () => controller.showEnlargedImage(image),
                      child: image.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: image,
                              memCacheWidth:
                                  (MediaQuery.sizeOf(context).width *
                                          MediaQuery.devicePixelRatioOf(context))
                                      .round(),
                              progressIndicatorBuilder:
                                  (_, _, downloadProgress) =>
                                      CircularProgressIndicator(
                                        value: downloadProgress.progress,
                                        color: AppColors.primary,
                                      ),
                            )
                          : image.isNotEmpty
                              ? Image.asset(image)
                              : const Icon(Icons.image_not_supported, size: 64),
                    );
                  }),
                ),
              ),
            ),
            // Image Slider Indicators----
            Positioned(
              right: 0,
              bottom: 30,
              left: TSizes.defaultSpace,
              child: SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: TSizes.spaceBtwItems),
                  itemCount: images.length,
                  itemBuilder: (_, index) => Obx(() {
                    final imageSelected =
                        controller.selectedProductImage.value == images[index];
                    return TRoundedImage(
                      width: 80,
                      isNetworkImage: images[index].startsWith('http'),
                      backgroundColor:
                          dark ? AppColors.darkSurface : AppColors.surface,
                      border: Border.all(
                        color: imageSelected
                            ? AppColors.primary
                            : Colors.transparent,
                      ),
                      padding: const EdgeInsets.all(TSizes.sm),
                      onPressed: () => controller.selectedProductImage.value = images[index],
                      imageUrl: images[index],
                    );
                  }),
                ),
              ),
            ),
            //----AppBar Icons----
            TAppBar(
              backgroundColor: Colors.transparent,
              showBackArrow: true,
              action: [
                Obx(() {
                  final wishlist = Get.isRegistered<WishlistController>()
                      ? WishlistController.instance
                      : Get.put(WishlistController());
                  final isFav = wishlist.isFavourite(product.id);
                  return TCircularIcon(
                    icon: isFav ? Iconsax.heart5 : Iconsax.heart,
                    color: isFav ? AppColors.error : AppColors.hint,
                    onPressed: () => wishlist.toggleFavorite(product.id),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
