import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/animations/wavy_success_badge.dart';
import 'package:cartify/features/shop/controllers/brand_store_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/models/product_variation_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_merchandising_sections.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// 2-Column Flagship Product Card:
/// - Zero redundant brand name label
/// - Unified soft tinted image frame with top-left % OFF, LiquidHeartButton & Diet emblem
/// - Dedicated unit/pack line + optional quick-variant sheet trigger
/// - High-contrast tabular Selling Price + legible MRP + solid accent ADD -> RollUpCounter
class BrandGridProductCard extends StatelessWidget {
  BrandGridProductCard({
    super.key,
    required this.card,
    required this.labels,
    required this.palette,
    required this.storeController,
    required this.onFlyToCart,
    this.isCutout = false,
  });

  final BrandProductCardModel card;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final BrandStoreController storeController;
  final BrandAddFlyCallback onFlyToCart;
  final bool isCutout;

  final GlobalKey _addBtnKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final product = card.product;
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final tileW = ((screenW - 44) / 2).clamp(130.0, 240.0);
    final cachePx = (tileW * dpr).round().clamp(200, 540);

    return RepaintBoundary(
      child: Material(
        color: palette.cardSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key('brand_grid_card_${product.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => Get.to(() => ProductDetailScreen(product: product)),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.hairline, width: 0.9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Curated Image Canvas
                AspectRatio(
                  aspectRatio: 1.15,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: palette.tintWash,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          clipBehavior: Clip.antiAlias,
                          padding: isCutout
                              ? const EdgeInsets.all(8)
                              : EdgeInsets.zero,
                          child: product.thumbnail.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: product.thumbnail,
                                  fit: isCutout ? BoxFit.contain : BoxFit.cover,
                                  memCacheWidth: cachePx,
                                  memCacheHeight: cachePx,
                                  fadeInDuration: Duration.zero,
                                  placeholder: (_, _) =>
                                      ColoredBox(color: palette.softSurface),
                                  errorWidget: (_, _, _) => Icon(
                                    Icons.eco_rounded,
                                    size: 32,
                                    color: palette.accent,
                                  ),
                                )
                              : Icon(
                                  Icons.eco_rounded,
                                  size: 32,
                                  color: palette.accent,
                                ),
                        ),
                      ),
                      if (card.discountPercent > 0)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: palette.badgeBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${card.discountPercent}${labels.offSuffix}',
                              style: TextStyle(
                                color: palette.badgeFg,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: RepaintBoundary(
                          child: Obx(
                            () => LiquidHeartButton(
                              key: Key('brand_heart_${product.id}'),
                              size: 28,
                              isFavorite: wishlist.isFavourite(product.id),
                              backgroundColor:
                                  palette.cardSurface.withValues(alpha: 0.92),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                wishlist.toggleFavorite(product.id);
                              },
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 6,
                        bottom: 6,
                        child: PdpDietBadge(dietType: card.dietType, size: 15),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Dedicated Unit/Pack Row + Quick Variant Picker Trigger
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        card.unitLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.muted,
                        ),
                      ),
                    ),
                    if (card.hasMultipleVariants) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        key: Key('brand_variant_pill_${product.id}'),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _showQuickVariantSheet(
                            context,
                            card: card,
                            labels: labels,
                            palette: palette,
                            storeController: storeController,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.tintWash,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${card.variantsCount} ${labels.optionsSuffix} ▾',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: palette.accent,
                            ),
                          ),
                        ),
                      ),
                    ] else if (card.microTag.isNotEmpty) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.softSurface,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          card.microTag,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: palette.body,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 3),

                // Crisp 2-line Product Title (zero truncated pack suffix!)
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.heading,
                    height: 1.2,
                  ),
                ),

                const Spacer(),

                if (card.unitComparisonLabel.isNotEmpty)
                  Text(
                    card.unitComparisonLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: palette.muted,
                    ),
                  ),

                const SizedBox(height: 2),

                // Price + High-Contrast ADD -> RollUpCounter
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (card.showMrp)
                            Text(
                              card.formattedMrpPrice,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: palette.muted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: palette.muted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          Text(
                            card.formattedSellingPrice,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: palette.heading,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Obx(() {
                      final qty = cartController.quantityForProduct(product.id);
                      return _CardAddStepper(
                        buttonKey: _addBtnKey,
                        qty: qty,
                        addLabel: labels.addCtaLabel,
                        palette: palette,
                        onAdd: () {
                          HapticFeedback.lightImpact();
                          cartController.incrementProductQuantity(product);
                          if (qty == 0) {
                            onFlyToCart(_addBtnKey, product.thumbnail);
                            WavyAddToCartSuccessOverlay.show(
                              context,
                              productTitle: product.title,
                            );
                          }
                        },
                        onDecrement: () {
                          HapticFeedback.selectionClick();
                          cartController.decrementProductQuantity(product.id);
                        },
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 1-Column Horizontal Magazine Spotlight Card when user switches view mode.
class BrandMagazineProductCard extends StatelessWidget {
  BrandMagazineProductCard({
    super.key,
    required this.card,
    required this.labels,
    required this.palette,
    required this.storeController,
    required this.onFlyToCart,
    this.isCutout = false,
  });

  final BrandProductCardModel card;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final BrandStoreController storeController;
  final BrandAddFlyCallback onFlyToCart;
  final bool isCutout;

  final GlobalKey _addBtnKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final product = card.product;
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (116 * dpr).round().clamp(180, 360);

    return RepaintBoundary(
      child: Material(
        color: palette.cardSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key('brand_mag_card_${product.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => Get.to(() => ProductDetailScreen(product: product)),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.hairline, width: 0.9),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 114,
                  height: 114,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: palette.tintWash,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: product.thumbnail.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: product.thumbnail,
                                  fit: isCutout ? BoxFit.contain : BoxFit.cover,
                                  memCacheWidth: cachePx,
                                  memCacheHeight: cachePx,
                                  fadeInDuration: Duration.zero,
                                  placeholder: (_, _) =>
                                      ColoredBox(color: palette.softSurface),
                                  errorWidget: (_, _, _) => Icon(
                                    Icons.eco_rounded,
                                    color: palette.accent,
                                  ),
                                )
                              : Icon(Icons.eco_rounded, color: palette.accent),
                        ),
                      ),
                      if (card.discountPercent > 0)
                        Positioned(
                          left: 5,
                          top: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: palette.badgeBg,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '${card.discountPercent}${labels.offSuffix}',
                              style: TextStyle(
                                color: palette.badgeFg,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 5,
                        bottom: 5,
                        child: PdpDietBadge(dietType: card.dietType, size: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              card.unitLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: palette.muted,
                              ),
                            ),
                          ),
                          RepaintBoundary(
                            child: Obx(
                              () => LiquidHeartButton(
                                size: 28,
                                isFavorite: wishlist.isFavourite(product.id),
                                backgroundColor: palette.softSurface,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  wishlist.toggleFavorite(product.id);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: palette.heading,
                          height: 1.2,
                        ),
                      ),
                      if (card.nutritionPills.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: [
                            for (final pill in card.nutritionPills.take(2))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.softSurface,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  pill,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: palette.body,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        card.formattedSellingPrice,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: palette.heading,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (card.showMrp) ...[
                                      const SizedBox(width: 5),
                                      Text(
                                        card.formattedMrpPrice,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: palette.muted,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (card.unitComparisonLabel.isNotEmpty)
                                  Text(
                                    card.unitComparisonLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: palette.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final qty =
                                cartController.quantityForProduct(product.id);
                            return _CardAddStepper(
                              buttonKey: _addBtnKey,
                              qty: qty,
                              addLabel: labels.addCtaLabel,
                              palette: palette,
                              onAdd: () {
                                HapticFeedback.lightImpact();
                                cartController.incrementProductQuantity(product);
                                if (qty == 0) {
                                  onFlyToCart(_addBtnKey, product.thumbnail);
                                  WavyAddToCartSuccessOverlay.show(
                                    context,
                                    productTitle: product.title,
                                  );
                                }
                              },
                              onDecrement: () {
                                HapticFeedback.selectionClick();
                                cartController
                                    .decrementProductQuantity(product.id);
                              },
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardAddStepper extends StatelessWidget {
  const _CardAddStepper({
    required this.buttonKey,
    required this.qty,
    required this.addLabel,
    required this.palette,
    required this.onAdd,
    required this.onDecrement,
  });

  final GlobalKey buttonKey;
  final int qty;
  final String addLabel;
  final BrandPalette palette;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: qty <= 0
          ? GestureDetector(
              key: const ValueKey('add_btn'),
              onTap: onAdd,
              child: Container(
                key: buttonKey,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  addLabel,
                  style: TextStyle(
                    color: palette.onAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            )
          : Container(
              key: const ValueKey('stepper'),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onDecrement,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.remove_rounded,
                        size: 16,
                        color: palette.onAccent,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: RollUpCounterText(
                      count: qty,
                      style: TextStyle(
                        color: palette.onAccent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onAdd,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: palette.onAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

void _showQuickVariantSheet(
  BuildContext context, {
  required BrandProductCardModel card,
  required BrandUiLabels labels,
  required BrandPalette palette,
  required BrandStoreController storeController,
}) {
  final variations =
      card.product.productVariations ?? const <ProductVariationModel>[];
  if (variations.isEmpty) return;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                labels.selectVariantTitle,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: palette.heading,
                ),
              ),
              Text(
                card.product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, color: palette.muted),
              ),
              const SizedBox(height: 12),
              for (final v in variations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: palette.softSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.hairline, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.attributeValues.values.join(' • '),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.heading,
                                ),
                              ),
                              if ((v.description ?? '').isNotEmpty)
                                Text(
                                  v.description!,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${(v.salePrice > 0 ? v.salePrice : v.price).round()}',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: palette.heading,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            storeController.addProductVariantToCart(
                              card.product,
                              variationId: v.id,
                              selectedVariation: v.attributeValues,
                              overridePrice:
                                  v.salePrice > 0 ? v.salePrice : v.price,
                              image: v.image.isNotEmpty
                                  ? v.image
                                  : card.product.thumbnail,
                            );
                            Navigator.of(sheetCtx).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.accent,
                            foregroundColor: palette.onAccent,
                            elevation: 0,
                            minimumSize: const Size(64, 34),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: Text(
                            labels.addCtaLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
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
      );
    },
  );
}
