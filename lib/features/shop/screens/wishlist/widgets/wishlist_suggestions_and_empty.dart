import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/products/cart/floating_view_cart_capsule.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_item_cards.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_sheets.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// "Buy Again" & "Pairs With Your Wishlist" horizontal peeking shelves.
class WishlistSuggestionRail extends StatelessWidget {
  const WishlistSuggestionRail({
    super.key,
    required this.title,
    required this.items,
    required this.controller,
    required this.tokens,
  });

  final String title;
  final List<WishlistItemModel> items;
  final WishlistController controller;
  final WishlistThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (128 * dpr).round().clamp(160, 360);
    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final railHeight =
        (220.0 + ((textScale - 1.0) * 44.0)).clamp(220.0, 250.0);
    final labels = controller.uiLabels.value;

    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: tokens.heading,
                letterSpacing: -0.2,
              ),
            ),
          ),
          SizedBox(
            height: railHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final item = items[idx];
                final v = item.selectedVariant;
                return RepaintBoundary(
                  child: GestureDetector(
                    onTap: () => Get.to(
                      () => ProductDetailScreen(product: item.toProductModel()),
                    ),
                    child: Container(
                      width: 148,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tokens.cardSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: tokens.hairline, width: 0.9),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              AspectRatio(
                                aspectRatio: 1.24,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    color: tokens.softSurface,
                                    child: item.activeImage.startsWith('http')
                                        ? CachedNetworkImage(
                                            imageUrl: item.activeImage,
                                            fit: BoxFit.cover,
                                            memCacheWidth: cachePx,
                                            memCacheHeight: cachePx,
                                            fadeInDuration: Duration.zero,
                                            placeholder: (_, _) => ColoredBox(
                                              color: tokens.softSurface,
                                            ),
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
                              ),
                              Positioned(
                                right: 4,
                                top: 4,
                                child: RepaintBoundary(
                                  child: Obx(
                                    () => LiquidHeartButton(
                                      size: 26,
                                      isFavorite: controller.isFavourite(
                                        item.productId,
                                      ),
                                      backgroundColor: tokens.cardSurface
                                          .withValues(alpha: 0.92),
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        controller.toggleFavorite(
                                          item.productId,
                                          seedItem: item,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            v.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: tokens.muted,
                            ),
                          ),
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.heading,
                              height: 1.2,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  v.formattedPrice,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: tokens.heading,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Obx(() {
                                final qty = cartController
                                    .quantityForProduct(item.productId);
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Thoughtful Empty State (Empty Wishlist / Empty Collection / Filtered Empty).
class WishlistEmptyState extends StatelessWidget {
  const WishlistEmptyState({
    super.key,
    required this.controller,
    required this.tokens,
    required this.isFiltered,
    required this.isCustomCollection,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final bool isFiltered;
  final bool isCustomCollection;

  @override
  Widget build(BuildContext context) {
    final labels = controller.uiLabels.value;
    final title = isFiltered
        ? labels.emptyFilteredTitle
        : (isCustomCollection
            ? labels.emptyCollectionTitle
            : labels.emptyTitle);
    final subtitle = isFiltered
        ? labels.emptyFilteredSubtitle
        : (isCustomCollection
            ? labels.emptyCollectionSubtitle
            : labels.emptySubtitle);

    return Padding(
      key: const Key('wishlist_empty_state'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: tokens.tintWash,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered
                  ? Icons.filter_alt_off_rounded
                  : Icons.favorite_border_rounded,
              size: 34,
              color: tokens.accent,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: tokens.heading,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: tokens.muted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            key: Key(
              isFiltered
                  ? 'wishlist_clear_filters_btn'
                  : 'wishlist_explore_btn',
            ),
            onPressed: () {
              if (isFiltered) {
                controller.clearFiltersAndSearch();
              } else if (Get.isRegistered<NavigationController>()) {
                Get.find<NavigationController>().selectedIndex.value = 0;
              } else {
                controller.selectCollection('all');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: tokens.accent,
              foregroundColor: tokens.onAccent,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: Text(
              isFiltered ? labels.clearFiltersLabel : labels.exploreCtaLabel,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// Docked floating `View Cart ->` capsule (with overlapping circular thumbs)
/// swapping cleanly to the Multi-Select action bar (`Add` | `Move` | `Remove`)
/// whenever `controller.isSelectMode` is active.
class WishlistFloatingBottomBar extends StatelessWidget {
  const WishlistFloatingBottomBar({
    super.key,
    required this.controller,
    required this.tokens,
    required this.currencySymbol,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selecting = controller.isSelectMode.value;
      final selectedIds = controller.selectedProductIds.toList(growable: false);
      final labels = controller.uiLabels.value;

      if (!selecting) {
        return const FloatingViewCartCapsule(
          pillKey: Key('wishlist_floating_view_cart'),
          includeBottomSafeArea: true,
          bottomPadding: 12,
        );
      }

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: RepaintBoundary(
            child: Container(
              key: const Key('wishlist_multi_select_bar'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.cardSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tokens.hairline),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 16,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      key: const Key('wishlist_bulk_add_sel_btn'),
                      onPressed: selectedIds.isNotEmpty
                          ? () => controller.bulkAddToCart(selectedOnly: true)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tokens.accent,
                        foregroundColor: tokens.onAccent,
                        elevation: 0,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        '${labels.addSelectedPrefix} (${selectedIds.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      key: const Key('wishlist_bulk_move_btn'),
                      onPressed: selectedIds.isNotEmpty
                          ? () => showMoveToListSheet(
                                context,
                                controller: controller,
                                tokens: tokens,
                                productIds: selectedIds,
                              )
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.heading,
                        side: BorderSide(color: tokens.hairline),
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        labels.moveToListLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      key: const Key('wishlist_bulk_remove_btn'),
                      onPressed: selectedIds.isNotEmpty
                          ? controller.removeSelectedItems
                          : null,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: tokens.dangerFg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class WishlistShimmerSkeleton extends StatelessWidget {
  const WishlistShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                TShimmerEffect(width: 94, height: 34, radius: 99),
                SizedBox(width: 8),
                TShimmerEffect(width: 112, height: 34, radius: 99),
                SizedBox(width: 8),
                TShimmerEffect(width: 88, height: 34, radius: 99),
              ],
            ),
            SizedBox(height: 14),
            TShimmerEffect(width: double.infinity, height: 56, radius: 14),
            SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TShimmerEffect(
                    width: double.infinity,
                    height: 256,
                    radius: 16,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: TShimmerEffect(
                    width: double.infinity,
                    height: 256,
                    radius: 16,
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
