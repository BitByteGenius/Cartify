import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_sheets.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

typedef WishlistRemoveCallback = void Function(WishlistItemModel item);

/// Uniform-height 2-Column Wishlist Grid Card:
/// - Uniform `1:0.98` image stage via `ClipRRect` (zero letterboxing)
/// - `↓ DROP` or `% OFF` badge, LiquidHeartButton (or Select checkbox), Diet + ETA/Stock badge
/// - Tappable Brand row -> `BrandScreen(BrandPreviewArgs)`
/// - Clean 2-line Title, separated tappable Unit/Variant pill, per-unit price
/// - Fixed-height bottom CTA slot (`ADD` <-> compact `- 1 +` RollUpCounterText, or `Notify Me`/`Swap`)
class WishlistGridItemCard extends StatelessWidget {
  const WishlistGridItemCard({
    super.key,
    required this.item,
    required this.controller,
    required this.tokens,
    required this.onRemoveWithUndo,
  });

  final WishlistItemModel item;
  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final WishlistRemoveCallback onRemoveWithUndo;

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (168 * dpr).round().clamp(220, 480);
    final labels = controller.uiLabels.value;
    final v = item.selectedVariant;

    return RepaintBoundary(
      child: Material(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key('wishlist_grid_card_${item.productId}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (controller.isSelectMode.value) {
              HapticFeedback.selectionClick();
              controller.toggleItemSelected(item.productId);
              return;
            }
            Get.to(() => ProductDetailScreen(product: item.toProductModel()));
          },
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.hairline, width: 0.9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Uniform Image Stage (zero letterboxing, ClipRRect boundary)
                AspectRatio(
                  aspectRatio: 1.04,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(color: tokens.softSurface),
                            padding: item.isCutout
                                ? const EdgeInsets.all(8)
                                : EdgeInsets.zero,
                            child: ColorFiltered(
                              colorFilter: item.isOutOfStock
                                  ? const ColorFilter.matrix(<double>[
                                      0.35, 0.35, 0.3, 0, 0,
                                      0.35, 0.35, 0.3, 0, 0,
                                      0.35, 0.35, 0.3, 0, 0,
                                      0, 0, 0, 0.65, 0,
                                    ])
                                  : const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.dst,
                                    ),
                              child: item.activeImage.startsWith('http')
                                  ? CachedNetworkImage(
                                      imageUrl: item.activeImage,
                                      fit: item.isCutout
                                          ? BoxFit.contain
                                          : BoxFit.cover,
                                      memCacheWidth: cachePx,
                                      memCacheHeight: cachePx,
                                      fadeInDuration: Duration.zero,
                                      placeholder: (_, _) =>
                                          ColoredBox(color: tokens.softSurface),
                                      errorWidget: (_, _, _) => Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 32,
                                        color: tokens.muted,
                                      ),
                                    )
                                  : Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 32,
                                      color: tokens.muted,
                                    ),
                            ),
                          ),
                        ),
                      ),

                      // Top-left Priority Badge (Price Drop or % OFF)
                      if (item.hasPriceDrop || v.discountPercent > 0)
                        Positioned(
                          left: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: item.hasPriceDrop
                                  ? tokens.dropBg
                                  : tokens.discountBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.hasPriceDrop
                                  ? item.formattedDropLabel
                                  : '${v.discountPercent}${labels.offSuffix}',
                              style: TextStyle(
                                color: item.hasPriceDrop
                                    ? tokens.dropFg
                                    : tokens.discountFg,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),

                      // Top-right Heart OR Selection Checkbox
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Obx(() {
                          final selecting = controller.isSelectMode.value;
                          final isChecked = controller.selectedProductIds
                              .contains(item.productId);
                          final isSaved =
                              controller.isFavourite(item.productId);

                          if (selecting) {
                            return GestureDetector(
                              key: Key('wishlist_select_chk_${item.productId}'),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                controller.toggleItemSelected(item.productId);
                              },
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isChecked
                                      ? tokens.accent
                                      : tokens.cardSurface.withValues(alpha: 0.92),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isChecked
                                        ? tokens.accent
                                        : tokens.hairline,
                                    width: 1.4,
                                  ),
                                ),
                                child: Icon(
                                  isChecked
                                      ? Icons.check_rounded
                                      : Icons.circle_outlined,
                                  size: 16,
                                  color: isChecked
                                      ? tokens.onAccent
                                      : Colors.transparent,
                                ),
                              ),
                            );
                          }

                          return RepaintBoundary(
                            child: LiquidHeartButton(
                              key: Key('wishlist_heart_${item.productId}'),
                              size: 28,
                              isFavorite: isSaved,
                              backgroundColor:
                                  tokens.cardSurface.withValues(alpha: 0.92),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                onRemoveWithUndo(item);
                              },
                            ),
                          );
                        }),
                      ),

                      // Bottom-left Diet + Urgency / ETA / OOS Pill inside image bounds
                      Positioned(
                        left: 6,
                        bottom: 6,
                        right: 6,
                        child: Row(
                          children: [
                            PdpDietBadge(dietType: item.dietType, size: 15),
                            if (item.dietType.name != 'none')
                              const SizedBox(width: 4),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.isOutOfStock
                                      ? tokens.dangerBg
                                      : tokens.cardSurface
                                          .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  item.isOutOfStock
                                      ? labels.outOfStockLabel
                                      : item.isLowStock &&
                                              item.urgencyLabel.isNotEmpty
                                          ? item.urgencyLabel
                                          : '⚡ ${item.etaMinutes} ${labels.minsSuffix}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: item.isOutOfStock
                                        ? tokens.dangerFg
                                        : (item.isLowStock
                                            ? const Color(0xFFB45309)
                                            : tokens.heading),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // 2. Tappable Brand Row -> BrandScreen(BrandPreviewArgs)
                GestureDetector(
                  key: Key('wishlist_brand_tap_${item.productId}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Get.to(
                      () => BrandScreen(
                        BrandPreviewArgs(
                          brandId: item.brandId,
                          brandName: item.brandName,
                          logoUrl: item.brandLogoUrl,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.brandName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                          ),
                        ),
                      ),
                      if (item.brandVerified) ...[
                        const SizedBox(width: 3),
                        Icon(
                          Icons.verified_rounded,
                          size: 12,
                          color: tokens.verifiedBlue,
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 2),

                // 3. Clean 2-Line Product Title
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.heading,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 4),

                // 4. Separated Unit / Tappable Quick Variant Pill
                if (item.hasMultipleVariants)
                  GestureDetector(
                    key: Key('wishlist_variant_pill_${item.productId}'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      showQuickVariantPickerSheet(
                        context,
                        item: item,
                        controller: controller,
                        tokens: tokens,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.tintWash,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: tokens.accent.withValues(alpha: 0.35),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              '${v.label} ▾',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    v.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),

                const Spacer(),

                if (v.unitSalePriceLabel.isNotEmpty)
                  Text(
                    v.unitSalePriceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: tokens.muted,
                    ),
                  ),

                const SizedBox(height: 3),

                // 5. Uniform Fixed-Height CTA Footer (`ADD` <-> compact `- 1 +`)
                SizedBox(
                  height: 36,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (v.showMrp)
                              Text(
                                v.formattedMrp,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.05,
                                  color: tokens.muted,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: tokens.muted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            Text(
                              v.formattedPrice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                color: tokens.heading,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (item.isOutOfStock)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 94),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: _OosActionCluster(
                              item: item,
                              controller: controller,
                              tokens: tokens,
                            ),
                          ),
                        )
                      else
                        Obx(() {
                          final qty =
                              cartController.quantityForProduct(item.productId);
                          return WishlistCompactAddControl(
                            key: Key('wishlist_cta_${item.productId}'),
                            qty: qty,
                            addLabel: labels.addCtaLabel,
                            tokens: tokens,
                            onAdd: () {
                              HapticFeedback.lightImpact();
                              cartController.addToCart(
                                item.toProductModel(),
                                quantity: 1,
                                variationId: v.variantId,
                                selectedVariation: {'Pack': v.label},
                                image: item.activeImage,
                                overridePrice: v.price,
                                showToast: false,
                              );
                            },
                            onDecrement: () {
                              HapticFeedback.selectionClick();
                              cartController.decrementProductQuantity(
                                item.productId,
                              );
                            },
                          );
                        }),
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

/// Compact Checklist Row Card (`~98dp` height) with swipe-to-remove + `•••` menu.
class WishlistCompactListCard extends StatelessWidget {
  const WishlistCompactListCard({
    super.key,
    required this.item,
    required this.controller,
    required this.tokens,
    required this.onRemoveWithUndo,
  });

  final WishlistItemModel item;
  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final WishlistRemoveCallback onRemoveWithUndo;

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (74 * dpr).round().clamp(112, 240);
    final v = item.selectedVariant;
    final labels = controller.uiLabels.value;

    return RepaintBoundary(
      child: Dismissible(
        key: Key('wishlist_dismiss_${item.productId}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: tokens.dangerBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.delete_outline_rounded, color: tokens.dangerFg),
        ),
        onDismissed: (_) => onRemoveWithUndo(item),
        child: Material(
          color: tokens.cardSurface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            key: Key('wishlist_list_card_${item.productId}'),
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              if (controller.isSelectMode.value) {
                controller.toggleItemSelected(item.productId);
                return;
              }
              Get.to(() => ProductDetailScreen(product: item.toProductModel()));
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.hairline, width: 0.9),
              ),
              child: Row(
                children: [
                  Obx(() {
                    if (!controller.isSelectMode.value) {
                      return const SizedBox.shrink();
                    }
                    final checked = controller.selectedProductIds
                        .contains(item.productId);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        checked
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: checked ? tokens.accent : tokens.muted,
                      ),
                    );
                  }),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 72,
                      height: 72,
                      color: tokens.softSurface,
                      child: item.activeImage.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: item.activeImage,
                              fit: BoxFit.cover,
                              memCacheWidth: cachePx,
                              memCacheHeight: cachePx,
                              fadeInDuration: Duration.zero,
                              placeholder: (_, _) =>
                                  ColoredBox(color: tokens.softSurface),
                              errorWidget: (_, _, _) => Icon(
                                Icons.shopping_bag_outlined,
                                color: tokens.muted,
                              ),
                            )
                          : Icon(
                              Icons.shopping_bag_outlined,
                              color: tokens.muted,
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: GestureDetector(
                                onTap: () => Get.to(
                                  () => BrandScreen(
                                    BrandPreviewArgs(
                                      brandId: item.brandId,
                                      brandName: item.brandName,
                                      logoUrl: item.brandLogoUrl,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  item.brandName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.muted,
                                  ),
                                ),
                              ),
                            ),
                            if (item.hasPriceDrop) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.dropBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.formattedDropLabel,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: tokens.dropFg,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.heading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              v.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: tokens.muted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              v.formattedPrice,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: tokens.heading,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (v.showMrp) ...[
                              const SizedBox(width: 4),
                              Text(
                                v.formattedMrp,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: tokens.muted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (item.optionalNote.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              item.optionalNote,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontStyle: FontStyle.italic,
                                color: tokens.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PopupMenuButton<String>(
                        key: Key('wishlist_list_more_${item.productId}'),
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          size: 18,
                          color: tokens.muted,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 28,
                        ),
                        onSelected: (action) {
                          if (action == 'move') {
                            showMoveToListSheet(
                              context,
                              controller: controller,
                              tokens: tokens,
                              productIds: [item.productId],
                              initialCollectionIds: item.collectionIds,
                            );
                          } else if (action == 'note') {
                            showAddNoteSheet(
                              context,
                              item: item,
                              controller: controller,
                              tokens: tokens,
                            );
                          } else if (action == 'brand') {
                            Get.to(
                              () => BrandScreen(
                                BrandPreviewArgs(
                                  brandId: item.brandId,
                                  brandName: item.brandName,
                                  logoUrl: item.brandLogoUrl,
                                ),
                              ),
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'move',
                            child: Text(labels.moveToListLabel),
                          ),
                          PopupMenuItem(
                            value: 'note',
                            child: Text(labels.addNoteLabel),
                          ),
                          PopupMenuItem(
                            value: 'brand',
                            child: Text(labels.openBrandLabel),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (item.isOutOfStock)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 94),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: _OosActionCluster(
                              item: item,
                              controller: controller,
                              tokens: tokens,
                            ),
                          ),
                        )
                      else
                        Obx(() {
                          final qty =
                              cartController.quantityForProduct(item.productId);
                          return WishlistCompactAddControl(
                            qty: qty,
                            addLabel: labels.addCtaLabel,
                            tokens: tokens,
                            onAdd: () {
                              HapticFeedback.lightImpact();
                              cartController.addToCart(
                                item.toProductModel(),
                                quantity: 1,
                                variationId: v.variantId,
                                selectedVariation: {'Pack': v.label},
                                image: item.activeImage,
                                overridePrice: v.price,
                                showToast: false,
                              );
                            },
                            onDecrement: () {
                              HapticFeedback.selectionClick();
                              cartController.decrementProductQuantity(
                                item.productId,
                              );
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
      ),
    );
  }
}

/// High-contrast `ADD` morphing cleanly into compact inline `- 1 +`
/// RollUpCounterText (never stretching card height and zero `"Added"` text).
class WishlistCompactAddControl extends StatelessWidget {
  const WishlistCompactAddControl({
    super.key,
    required this.qty,
    required this.addLabel,
    required this.tokens,
    required this.onAdd,
    required this.onDecrement,
  });

  final int qty;
  final String addLabel;
  final WishlistThemeTokens tokens;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: qty <= 0
          ? GestureDetector(
              key: const ValueKey('wish_add'),
              onTap: onAdd,
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  color: tokens.isDark ? tokens.accent : tokens.cardSurface,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: tokens.accent, width: 1.3),
                ),
                alignment: Alignment.center,
                child: Text(
                  addLabel,
                  style: TextStyle(
                    color: tokens.isDark ? tokens.onAccent : tokens.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.35,
                  ),
                ),
              ),
            )
          : Container(
              key: const ValueKey('wish_cnt'),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: tokens.accent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onDecrement,
                    child: SizedBox(
                      width: 24,
                      height: 32,
                      child: Icon(
                        Icons.remove_rounded,
                        size: 14.5,
                        color: tokens.onAccent,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: RollUpCounterText(
                      count: qty,
                      style: TextStyle(
                        color: tokens.onAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onAdd,
                    child: SizedBox(
                      width: 24,
                      height: 32,
                      child: Icon(
                        Icons.add_rounded,
                        size: 14.5,
                        color: tokens.onAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _OosActionCluster extends StatelessWidget {
  const _OosActionCluster({
    required this.item,
    required this.controller,
    required this.tokens,
  });

  final WishlistItemModel item;
  final WishlistController controller;
  final WishlistThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final labels = controller.uiLabels.value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(() {
          final notified =
              controller.notifiedProductIds.contains(item.productId);
          return GestureDetector(
            key: Key('wishlist_notify_${item.productId}'),
            onTap: () {
              HapticFeedback.selectionClick();
              controller.notifyBackInStock(item.productId);
            },
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: notified ? tokens.tintWash : tokens.softSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: notified ? tokens.accent : tokens.hairline,
                  width: 0.9,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                notified ? labels.notifiedLabel : labels.notifyMeLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: notified ? tokens.accent : tokens.heading,
                ),
              ),
            ),
          );
        }),
        const SizedBox(width: 4),
        GestureDetector(
          key: Key('wishlist_swap_${item.productId}'),
          onTap: () {
            HapticFeedback.selectionClick();
            showSwapAlternativesSheet(
              context,
              oosItem: item,
              controller: controller,
              tokens: tokens,
            );
          },
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              color: tokens.tintWash,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              labels.swapLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: tokens.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
