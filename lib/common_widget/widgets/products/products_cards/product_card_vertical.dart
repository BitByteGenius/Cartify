import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/texts/t_brand_title_text_with_verified_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TProductCardVertical extends StatelessWidget {
  const TProductCardVertical({
    super.key,
    required this.product,
    this.onTap,
  });

  final ProductModel product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    final salePercentage = controller.calculateSalePercentage(
      product.price,
      product.salePrice,
    );
    final dark = THelperFunction.isDarkMode(context);
    final thumbnail =
        product.thumbnail.isNotEmpty ? product.thumbnail : TImage.productImage1;
    final isNetworkThumbnail = thumbnail.startsWith('http');

    final showMrp = (product.productType == ProductType.single.toString() ||
            product.productType == ProductType.single.name) &&
        (product.salePrice ?? 0) > 0 &&
        product.salePrice! < product.price;

    final cardBg = dark ? AppColors.darkSurface : AppColors.surface;
    final imageBg =
        dark ? AppColors.darkSurfaceVariant : const Color(0xFFF3F6F2);
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap ??
            () => ProductPreviewPopup.show(
                  context,
                  product: product,
                ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0F172A),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upper quick-commerce product image frame + badges + liquid heart
              Container(
                height: 134,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: imageBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Center(
                          child: TRoundedImage(
                            imageUrl: thumbnail,
                            applyImageRadius: true,
                            isNetworkImage: isNetworkThumbnail,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    if (salePercentage != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$salePercentage% OFF',
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: AppColors.onPrimary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.2,
                                    ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Obx(
                        () => LiquidHeartButton(
                          key: Key('product_heart_${product.id}'),
                          size: 30,
                          isFavorite: wishlist.isFavourite(product.id),
                          onTap: () => wishlist.toggleFavorite(product.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if ((product.brand?.name ?? '').isNotEmpty) ...[
                TBrandTitleWithVerifiedIcon(title: product.brand!.name),
                const SizedBox(height: 2),
              ] else
                Text(
                  'Express Fresh',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              const SizedBox(height: 2),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.22,
                    ),
              ),
              const Spacer(),
              // Bottom price + inline ADD / "Added" roll-up counter pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showMrp)
                          Text(
                            AppConfigController.orRegister.formatPrice(
                              product.price,
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color:
                                      dark ? AppColors.darkHint : AppColors.hint,
                                  decoration: TextDecoration.lineThrough,
                                  fontSize: 10.5,
                                ),
                          ),
                        Text(
                          '${AppConfigController.orRegister.config.value.currencySymbol}${controller.getProductPrice(product)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: dark
                                        ? AppColors.darkHeading
                                        : AppColors.heading,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Obx(() {
                    final qty = cartController.quantityForProduct(product.id);
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: qty <= 0
                          ? _InlineAddButton(
                              key: Key('product_add_btn_${product.id}'),
                              onTap: () =>
                                  cartController.incrementProductQuantity(product),
                            )
                          : _InlineAddedStepper(
                              key: Key('product_added_pill_${product.id}'),
                              productId: product.id,
                              quantity: qty,
                              onDecrement: () =>
                                  cartController.decrementProductQuantity(
                                product.id,
                              ),
                              onIncrement: () =>
                                  cartController.incrementProductQuantity(product),
                            ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineAddButton extends StatelessWidget {
  const _InlineAddButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primary,
              width: 1.2,
            ),
          ),
          child: Center(
            child: Text(
              AppConfigController.orRegister.config.value.addCtaLabel,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    letterSpacing: 0.4,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineAddedStepper extends StatelessWidget {
  const _InlineAddedStepper({
    super.key,
    required this.productId,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String productId;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: Key('product_dec_btn_$productId'),
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
            ),
            onTap: onDecrement,
            child: const SizedBox(
              width: 24,
              height: 32,
              child: Icon(
                Icons.remove_rounded,
                size: 14,
                color: AppColors.onPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Added ',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                      ),
                ),
                RollUpCounterText(
                  count: quantity,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                ),
              ],
            ),
          ),
          InkWell(
            key: Key('product_inc_btn_$productId'),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(10),
            ),
            onTap: onIncrement,
            child: const SizedBox(
              width: 24,
              height: 32,
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: AppColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
