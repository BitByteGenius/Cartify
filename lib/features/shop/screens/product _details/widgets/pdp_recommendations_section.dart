import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Horizontal quick-commerce product carousel for `Top Products in Category` &
/// `People Also Bought`, plus an optional Frequently Bought Together combo box.
class PdpRecommendationsSection extends StatelessWidget {
  const PdpRecommendationsSection({
    super.key,
    required this.title,
    this.subtitle = '',
    this.ctaLabel = '',
    required this.products,
    required this.currencySymbol,
    required this.labels,
    this.bundleOffer,
    this.onSeeAllTap,
    required this.onProductTap,
    this.onAddBundleTap,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final List<ProductModel> products;
  final String currencySymbol;
  final PdpUiLabels labels;
  final ProductBundleOffer? bundleOffer;
  final VoidCallback? onSeeAllTap;
  final ValueChanged<ProductModel> onProductTap;
  final ValueChanged<ProductBundleOffer>? onAddBundleTap;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty && bundleOffer == null) {
      return const SizedBox.shrink();
    }
    final tokens = PdpThemeTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bundleOffer != null) ...[
            _BundleOfferCard(
              bundle: bundleOffer!,
              currencySymbol: currencySymbol,
              onAddTap: onAddBundleTap,
            ),
            const SizedBox(height: 16),
          ],
          if (products.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: tokens.heading,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: tokens.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (ctaLabel.isNotEmpty && onSeeAllTap != null)
                    TextButton(
                      onPressed: onSeeAllTap,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ctaLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.emerald,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: tokens.emerald,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 242,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  return RepaintBoundary(
                    child: _PdpMiniProductCard(
                      product: products[idx],
                      currencySymbol: currencySymbol,
                      addLabel: labels.addCtaLabel,
                      onTap: () => onProductTap(products[idx]),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PdpMiniProductCard extends StatelessWidget {
  const _PdpMiniProductCard({
    required this.product,
    required this.currencySymbol,
    required this.addLabel,
    required this.onTap,
  });

  final ProductModel product;
  final String currencySymbol;
  final String addLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : null;
    final wishlist = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : null;

    final sellPrice =
        (product.salePrice ?? 0) > 0 ? product.salePrice! : product.price;
    final showMrp = product.price > sellPrice;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (146 * dpr).round().clamp(160, 480);

    return GestureDetector(
      key: Key('pdp_rec_card_${product.id}'),
      onTap: onTap,
      child: Container(
        width: 146,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.softSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: product.thumbnail.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: product.thumbnail,
                            fit: BoxFit.cover,
                            memCacheWidth: cacheW,
                            memCacheHeight: cacheW,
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
                  const Positioned(
                    left: 5,
                    bottom: 5,
                    child: PdpDietBadge(dietType: ProductDietType.veg, size: 13),
                  ),
                  if (wishlist != null)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Obx(
                        () => LiquidHeartButton(
                          size: 26,
                          isFavorite: wishlist.isFavourite(product.id),
                          onTap: () => wishlist.toggleFavorite(product.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tokens.heading,
                height: 1.2,
              ),
            ),
            const Spacer(),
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
                          '$currencySymbol${product.price.toInt()}',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: tokens.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      Text(
                        '$currencySymbol${sellPrice.toInt()}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.heading,
                        ),
                      ),
                    ],
                  ),
                ),
                if (cart != null)
                  Obx(() {
                    final qty = cart.quantityForProduct(product.id);
                    if (qty <= 0) {
                      return GestureDetector(
                        onTap: () => cart.incrementProductQuantity(product),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.emeraldSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: tokens.emerald,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            addLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: tokens.emerald,
                            ),
                          ),
                        ),
                      );
                    }
                    return Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: tokens.buttonBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () =>
                                cart.decrementProductQuantity(product.id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Icon(
                                Icons.remove_rounded,
                                size: 14,
                                color: tokens.onButtonBg,
                              ),
                            ),
                          ),
                          RepaintBoundary(
                            child: RollUpCounterText(
                              count: qty,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.onButtonBg,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => cart.incrementProductQuantity(product),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Icon(
                                Icons.add_rounded,
                                size: 14,
                                color: tokens.onButtonBg,
                              ),
                            ),
                          ),
                        ],
                      ),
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

class _BundleOfferCard extends StatelessWidget {
  const _BundleOfferCard({
    required this.bundle,
    required this.currencySymbol,
    required this.onAddTap,
  });

  final ProductBundleOffer bundle;
  final String currencySymbol;
  final ValueChanged<ProductBundleOffer>? onAddTap;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tokens.emeraldSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: tokens.emerald.withValues(alpha: 0.35),
            width: 0.9,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bundle.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.heading,
                        ),
                      ),
                      if (bundle.subtitle.isNotEmpty)
                        Text(
                          bundle.subtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: tokens.body,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '$currencySymbol${bundle.bundlePrice.toInt()}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: tokens.emerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < bundle.items.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: tokens.muted,
                      ),
                    ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tokens.hairline, width: 0.6),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: bundle.items[i].thumbnail.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: bundle.items[i].thumbnail,
                            fit: BoxFit.cover,
                            memCacheWidth: 120,
                            memCacheHeight: 120,
                            fadeInDuration: Duration.zero,
                          )
                        : Icon(Icons.shopping_bag_outlined, color: tokens.muted),
                  ),
                ],
                const Spacer(),
                ElevatedButton(
                  onPressed:
                      onAddTap != null ? () => onAddTap!(bundle) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.buttonBg,
                    foregroundColor: tokens.onButtonBg,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    bundle.ctaLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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
