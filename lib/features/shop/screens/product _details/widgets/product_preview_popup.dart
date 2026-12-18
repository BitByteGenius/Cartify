import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Floating modal pop-up displayed with exact margins (`top: 20, bottom: 20,
/// left: 10, right: 10`). As soon as the user starts scrolling inside to inspect
/// more details, transitions smoothly into the full-page [ProductDetailScreen].
class ProductPreviewPopup extends StatefulWidget {
  const ProductPreviewPopup({super.key, required this.product});

  final ProductModel product;

  static Future<void> show(
    BuildContext context, {
    required ProductModel product,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close product preview',
      barrierColor: Colors.black.withValues(alpha: 0.52),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, _) =>
          ProductPreviewPopup(product: product),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.93, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ProductPreviewPopup> createState() => _ProductPreviewPopupState();
}

class _ProductPreviewPopupState extends State<ProductPreviewPopup> {
  bool _transitioningToFullPage = false;

  void _openFullDetailPage() {
    if (_transitioningToFullPage || !mounted) return;
    _transitioningToFullPage = true;

    final navigator = Navigator.of(context, rootNavigator: false);
    navigator.pop();
    navigator.push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => ProductDetailScreen(product: widget.product),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final product = widget.product;
    final productCtrl = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    final salePercentage = productCtrl.calculateSalePercentage(
      product.price,
      product.salePrice,
    );
    final showMrp = (product.productType == ProductType.single.toString() ||
            product.productType == ProductType.single.name) &&
        (product.salePrice ?? 0) > 0 &&
        product.salePrice! < product.price;

    final image = product.thumbnail.isNotEmpty
        ? product.thumbnail
        : (product.images != null && product.images!.isNotEmpty
            ? product.images!.first
            : TImage.productImage1);
    final isNetworkImage = image.startsWith('http');

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
        child: Material(
          key: const Key('product_floating_popup_container'),
          color: surface,
          borderRadius: BorderRadius.circular(24),
          elevation: 18,
          shadowColor: Colors.black.withValues(alpha: 0.25),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Floating header bar
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 6),
                child: Row(
                  children: [
                    if (salePercentage != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$salePercentage% OFF',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.onPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          product.brand?.name ?? 'Fresh Organic',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    const Spacer(),
                    Obx(
                      () => LiquidHeartButton(
                        isFavorite: wishlist.isFavourite(product.id),
                        onTap: () => wishlist.toggleFavorite(product.id),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 22),
                    ),
                  ],
                ),
              ),
              // Scrollable preview -> scrolling triggers true full-page navigation
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification &&
                        notification.metrics.pixels > 10) {
                      _openFullDetailPage();
                    } else if (notification is OverscrollNotification &&
                        notification.overscroll > 4) {
                      _openFullDetailPage();
                    }
                    return false;
                  },
                  child: ListView(
                    key: const Key('product_floating_popup_scroll'),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    children: [
                      Container(
                        height: 240,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: isNetworkImage
                              ? CachedNetworkImage(
                                  imageUrl: image,
                                  fit: BoxFit.contain,
                                  memCacheWidth:
                                      (MediaQuery.sizeOf(context).width *
                                              MediaQuery.devicePixelRatioOf(
                                                context,
                                              ))
                                          .round(),
                                  errorWidget: (_, _, _) => const Icon(
                                    Iconsax.box,
                                    size: 64,
                                  ),
                                )
                              : Image.asset(image, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if ((product.brand?.name ?? '').isNotEmpty)
                        Text(
                          product.brand!.name,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        product.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${AppConfigController.orRegister.config.value.currencySymbol}${productCtrl.getProductPrice(product)}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          if (showMrp) ...[
                            const SizedBox(width: 8),
                            Text(
                              AppConfigController.orRegister.formatPrice(
                                product.price,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.darkHint
                                        : AppColors.hint,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        (product.description ?? '').isNotEmpty
                            ? product.description!
                            : AppConfigController
                                .orRegister
                                .config
                                .value
                                .defaultProductFallbackDescription,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color:
                                  isDark ? AppColors.darkBody : AppColors.body,
                              height: 1.45,
                            ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.keyboard_double_arrow_up_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  AppConfigController
                                      .orRegister
                                      .config
                                      .value
                                      .scrollForDetailsLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom action footer
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: _openFullDetailPage,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        AppConfigController
                            .orRegister.config.value.fullDetailsLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Obx(() {
                        final qty =
                            cartController.quantityForProduct(product.id);
                        if (qty <= 0) {
                          return ElevatedButton.icon(
                            onPressed: () =>
                                cartController.incrementProductQuantity(product),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Iconsax.shopping_bag, size: 18),
                            label: Text(
                              AppConfigController
                                  .orRegister.config.value.addToCartLabel,
                            ),
                          );
                        }
                        return Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(12),
                                ),
                                onTap: () =>
                                    cartController.decrementProductQuantity(
                                  product.id,
                                ),
                                child: const SizedBox(
                                  width: 34,
                                  height: 46,
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 18,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Added ',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: AppColors.onPrimary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      RollUpCounterText(
                                        count: qty,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: AppColors.onPrimary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(12),
                                ),
                                onTap: () =>
                                    cartController.incrementProductQuantity(
                                  product,
                                ),
                                child: const SizedBox(
                                  width: 34,
                                  height: 46,
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
