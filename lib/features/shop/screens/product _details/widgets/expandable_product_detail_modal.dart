import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/wavy_success_badge.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/checkout/checkout.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_attributes.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_meta_data.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/rating_share_widget.dart';
import 'package:cartify/features/shop/screens/product_reviews/product_reviews.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:readmore/readmore.dart';

class ExpandableProductDetailModal extends StatefulWidget {
  const ExpandableProductDetailModal({super.key, required this.product});

  final ProductModel product;

  static Future<void> show(
    BuildContext context, {
    required ProductModel product,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.48),
      builder: (_) => ExpandableProductDetailModal(product: product),
    );
  }

  @override
  State<ExpandableProductDetailModal> createState() =>
      _ExpandableProductDetailModalState();
}

class _ExpandableProductDetailModalState
    extends State<ExpandableProductDetailModal> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  double _currentExtent = 0.84;
  bool _autoExpanding = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_onSheetChanged);
  }

  void _onSheetChanged() {
    if (!mounted || !_sheetController.isAttached) return;
    final next = _sheetController.size;
    if ((next - _currentExtent).abs() > 0.002) {
      setState(() => _currentExtent = next);
    }
  }

  Future<void> _expandToFullScreen() async {
    if (_autoExpanding || _currentExtent >= 0.985 || !_sheetController.isAttached) {
      return;
    }
    _autoExpanding = true;
    try {
      await _sheetController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _autoExpanding = false;
    }
  }

  @override
  void dispose() {
    _sheetController.removeListener(_onSheetChanged);
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final topSafePadding = MediaQuery.of(context).padding.top;
    final expandT = ((_currentExtent - 0.84) / (1.0 - 0.84)).clamp(0.0, 1.0);
    final horizontalMargin = 6.0 * (1.0 - expandT);
    final topRadius = 24.0 * (1.0 - expandT);

    final product = widget.product;
    final isVariableProduct =
        product.productType == ProductType.variable.toString() ||
            product.productType == ProductType.variable.name;
    final productCtrl = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    final image = product.thumbnail.isNotEmpty
        ? product.thumbnail
        : (product.images != null && product.images!.isNotEmpty
            ? product.images!.first
            : TImage.productImage1);
    final isNetworkImage = image.startsWith('http');

    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.84,
      minChildSize: 0.45,
      maxChildSize: 1.0,
      snap: true,
      snapSizes: const [0.84, 1.0],
      builder: (sheetContext, scrollController) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
          child: Container(
            key: const Key('expandable_product_modal_container'),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(topRadius),
              ),
              boxShadow: [
                if (expandT < 0.99)
                  const BoxShadow(
                    color: Color(0x300F172A),
                    blurRadius: 24,
                    offset: Offset(0, -6),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(topRadius),
              ),
              child: Column(
                children: [
                  SizedBox(height: topSafePadding * expandT),
                  // Header row: drag handle / full-screen transition bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Row(
                      children: [
                        if (expandT > 0.75)
                          IconButton(
                            key: const Key('modal_fullscreen_back_btn'),
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Iconsax.arrow_left),
                          )
                        else
                          const SizedBox(width: 40),
                        Expanded(
                          child: Center(
                            child: expandT > 0.75
                                ? Text(
                                    product.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  )
                                : Container(
                                    width: 42,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.border,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                          ),
                        ),
                        Obx(
                          () => LiquidHeartButton(
                            isFavorite: wishlist.isFavourite(product.id),
                            onTap: () => wishlist.toggleFavorite(product.id),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (expandT <= 0.75)
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded, size: 22),
                          ),
                      ],
                    ),
                  ),
                  // Scrollable Product Content (scroll down auto-expands modal)
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollUpdateNotification &&
                            notification.metrics.pixels > 16 &&
                            _currentExtent < 0.985) {
                          _expandToFullScreen();
                        }
                        return false;
                      },
                      child: ListView(
                        controller: scrollController,
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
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
                                      errorWidget: (_, _, _) => const Icon(
                                        Iconsax.box,
                                        size: 64,
                                      ),
                                    )
                                  : Image.asset(image, fit: BoxFit.contain),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const TRatingAndShare(),
                          TProductMetaData(product: product),
                          if (isVariableProduct)
                            TProductAttributes(product: product),
                          if (isVariableProduct)
                            const SizedBox(height: TSizes.spaceBtwSections),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                if (cartController.cartItems.isEmpty) {
                                  cartController.addToCart(
                                    product,
                                    quantity: _quantity,
                                  );
                                }
                                Navigator.of(context).pop();
                                AuthenticationRepo.instance
                                    .requireAuthForCheckout(
                                  () => Get.to(() => const CheckoutScreen()),
                                );
                              },
                              child: const Text('Express Checkout'),
                            ),
                          ),
                          const SizedBox(height: TSizes.spaceBtwSections),
                          const TSectionHeading(
                            title: 'Product Details',
                            showActionButton: false,
                          ),
                          const SizedBox(height: TSizes.spaceBtwItems / 2),
                          ReadMoreText(
                            (product.description ?? '').isNotEmpty
                                ? product.description!
                                : 'Farm-fresh organic selection quality checked and delivered straight to your doorstep in OjiKart express packaging.',
                            trimLines: 3,
                            trimCollapsedText: ' Show more',
                            trimMode: TrimMode.Line,
                            trimExpandedText: ' Less',
                            moreStyle: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            lessStyle: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(
                                child: TSectionHeading(
                                  title: 'Reviews & Quality Notes',
                                  showActionButton: false,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Get.to(() => const ProductReviewsScreen());
                                },
                                icon: const Icon(Iconsax.arrow_right_3),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Bottom Add to Cart bar triggering WavySuccessBadge
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: surface,
                        border: Border(
                          top: BorderSide(
                            color:
                                isDark ? AppColors.darkBorder : AppColors.border,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceVariant
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Iconsax.minus, size: 18),
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                ),
                                Text(
                                  '$_quantity',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                IconButton(
                                  icon: const Icon(Iconsax.add, size: 18),
                                  onPressed: () => setState(() => _quantity++),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                cartController.addToCart(
                                  product,
                                  quantity: _quantity,
                                );
                                WavyAddToCartSuccessOverlay.show(
                                  context,
                                  productTitle: product.title,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Iconsax.shopping_bag, size: 18),
                              label: Text(
                                'Add • ₹${productCtrl.getProductPrice(product)}',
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
        );
      },
    );
  }
}
