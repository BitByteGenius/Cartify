import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

typedef BrandAddFlyCallback = void Function(
  GlobalKey sourceKey,
  String imageUrl,
);

/// 1. Hero Drop / Deal Spotlight Card with live optional countdown timer & inline ADD.
class BrandHeroDropCard extends StatefulWidget {
  const BrandHeroDropCard({
    super.key,
    required this.title,
    required this.drop,
    required this.labels,
    required this.palette,
    required this.currencySymbol,
    required this.onFlyToCart,
  });

  final String title;
  final BrandHeroDropDeal drop;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final String currencySymbol;
  final BrandAddFlyCallback onFlyToCart;

  @override
  State<BrandHeroDropCard> createState() => _BrandHeroDropCardState();
}

class _BrandHeroDropCardState extends State<BrandHeroDropCard> {
  final GlobalKey _ctaKey = GlobalKey();
  Timer? _countdownTimer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _syncRemaining();
    if (widget.drop.endsAt != null) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(_syncRemaining);
      });
    }
  }

  void _syncRemaining() {
    final ends = widget.drop.endsAt;
    if (ends == null) {
      _remaining = Duration.zero;
      return;
    }
    final diff = ends.difference(DateTime.now());
    _remaining = diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '${h}h : ${m}m : ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final pCard = widget.drop.productCard;
    final palette = widget.palette;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final imgCache = (108 * dpr).round().clamp(160, 360);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: GestureDetector(
          key: const Key('brand_hero_drop_card'),
          onTap: () => Get.to(() => ProductDetailScreen(product: pCard.product)),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.tintWash,
                  palette.cardSurface,
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: palette.accent.withValues(alpha: 0.35),
                width: 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.drop.badgeText.isNotEmpty
                              ? widget.drop.badgeText
                              : widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.onAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (widget.drop.endsAt != null &&
                        _remaining > Duration.zero) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.cardSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: palette.hairline, width: 0.7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 13,
                              color: palette.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatCountdown(_remaining),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: palette.cardSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.hairline, width: 0.7),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: pCard.product.thumbnail.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: pCard.product.thumbnail,
                              fit: BoxFit.cover,
                              memCacheWidth: imgCache,
                              memCacheHeight: imgCache,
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.drop.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: palette.heading,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pCard.unitLabel,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: palette.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pCard.formattedSellingPrice,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: palette.heading,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    if (pCard.showMrp)
                                      Text(
                                        pCard.formattedMrpPrice,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: palette.muted,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Obx(() {
                                final qty = cartController.quantityForProduct(
                                  pCard.product.id,
                                );
                                return _InlineBrandAddControl(
                                  buttonKey: _ctaKey,
                                  qty: qty,
                                  addLabel: widget.labels.addCtaLabel,
                                  palette: palette,
                                  onAdd: () {
                                    HapticFeedback.lightImpact();
                                    cartController.incrementProductQuantity(
                                      pCard.product,
                                    );
                                    widget.onFlyToCart(
                                      _ctaKey,
                                      pCard.product.thumbnail,
                                    );
                                  },
                                  onDecrement: () {
                                    HapticFeedback.selectionClick();
                                    cartController.decrementProductQuantity(
                                      pCard.product.id,
                                    );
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 2. "Shop the Combo" One-Tap Pairing Deck (strictly same-brand kits).
class BrandComboPairingDeck extends StatelessWidget {
  const BrandComboPairingDeck({
    super.key,
    required this.title,
    required this.subtitle,
    required this.combos,
    required this.labels,
    required this.palette,
    required this.currencySymbol,
    required this.onAddCombo,
  });

  final String title;
  final String subtitle;
  final List<BrandComboKit> combos;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final String currencySymbol;
  final ValueChanged<BrandComboKit> onAddCombo;

  @override
  Widget build(BuildContext context) {
    if (combos.isEmpty) return const SizedBox.shrink();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final comboHeight =
        (166.0 + ((textScale - 1.0) * 34.0)).clamp(166.0, 192.0);
    final cardWidth = (screenW - 44.0).clamp(292.0, 326.0);
    final circleCache = (40 * dpr).round().clamp(72, 160);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: palette.heading,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: palette.muted),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: comboHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: combos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final combo = combos[idx];
                return RepaintBoundary(
                  child: Container(
                    width: cardWidth,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.hairline, width: 0.9),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    combo.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: palette.heading,
                                    ),
                                  ),
                                  Text(
                                    combo.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (combo.savings > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.tintWash,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${labels.savePrefix}$currencySymbol${combo.savings.round()}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.accent,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (var i = 0;
                                          i < combo.items.length;
                                          i++) ...[
                                        if (i > 0)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 2.5,
                                            ),
                                            child: Icon(
                                              Icons.add_rounded,
                                              size: 12,
                                              color: palette.muted,
                                            ),
                                          ),
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: palette.softSurface,
                                            border: Border.all(
                                              color: palette.hairline,
                                              width: 0.8,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: combo.items[i].thumbnail
                                                  .startsWith('http')
                                              ? CachedNetworkImage(
                                                  imageUrl:
                                                      combo.items[i].thumbnail,
                                                  fit: BoxFit.cover,
                                                  memCacheWidth: circleCache,
                                                  memCacheHeight: circleCache,
                                                  fadeInDuration: Duration.zero,
                                                  placeholder: (_, _) =>
                                                      ColoredBox(
                                                    color: palette.softSurface,
                                                  ),
                                                  errorWidget: (_, _, _) =>
                                                      Icon(
                                                    Icons.eco_rounded,
                                                    size: 15,
                                                    color: palette.accent,
                                                  ),
                                                )
                                              : Icon(
                                                  Icons.eco_rounded,
                                                  size: 15,
                                                  color: palette.accent,
                                                ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$currencySymbol${combo.comboPrice.round()}',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.heading,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (combo.originalTotal > combo.comboPrice)
                                  Text(
                                    '$currencySymbol${combo.originalTotal.round()}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: palette.muted,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              key: Key('brand_combo_add_${combo.comboId}'),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                onAddCombo(combo);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.accent,
                                foregroundColor: palette.onAccent,
                                elevation: 0,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 34),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                combo.ctaLabel,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

/// 3. Shop by Deal Buckets Row.
class BrandDealBucketsRow extends StatelessWidget {
  const BrandDealBucketsRow({
    super.key,
    required this.title,
    required this.buckets,
    required this.palette,
    required this.onBucketTap,
  });

  final String title;
  final List<BrandDealBucket> buckets;
  final BrandPalette palette;
  final ValueChanged<BrandDealBucket> onBucketTap;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return const SizedBox.shrink();
    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final bucketHeight =
        (80.0 + ((textScale - 1.0) * 20.0)).clamp(80.0, 96.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.heading,
              ),
            ),
          ),
          SizedBox(
            height: bucketHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: buckets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final b = buckets[idx];
                return GestureDetector(
                  key: Key('brand_bucket_${b.key}'),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onBucketTap(b);
                  },
                  child: Container(
                    width: 122,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: b.accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: b.accentColor.withValues(alpha: 0.35),
                        width: 0.9,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(
                              resolveAppIconKey(b.iconKey),
                              size: 14,
                              color: b.accentColor,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                b.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: palette.heading,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (b.subLabel.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            b.subLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: palette.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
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

/// 4. Top Rated / Bestsellers Horizontal Peek Rail with rank pill (`#1`, `#2`, ...).
class BrandTopRatedRail extends StatelessWidget {
  const BrandTopRatedRail({
    super.key,
    required this.title,
    required this.items,
    required this.labels,
    required this.palette,
    required this.onFlyToCart,
  });

  final String title;
  final List<BrandProductCardModel> items;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final BrandAddFlyCallback onFlyToCart;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final railHeight =
        (222.0 + ((textScale - 1.0) * 44.0)).clamp(222.0, 252.0);
    final cachePx = (120 * dpr).round().clamp(160, 360);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.heading,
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
                final card = items[idx];
                return RepaintBoundary(
                  child: _RankedMiniCard(
                    rank: idx + 1,
                    card: card,
                    cachePx: cachePx,
                    addLabel: labels.addCtaLabel,
                    palette: palette,
                    cartController: cartController,
                    onFlyToCart: onFlyToCart,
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

class _RankedMiniCard extends StatelessWidget {
  _RankedMiniCard({
    required this.rank,
    required this.card,
    required this.cachePx,
    required this.addLabel,
    required this.palette,
    required this.cartController,
    required this.onFlyToCart,
  });

  final int rank;
  final BrandProductCardModel card;
  final int cachePx;
  final String addLabel;
  final BrandPalette palette;
  final CartController cartController;
  final BrandAddFlyCallback onFlyToCart;

  final GlobalKey _ctaKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: card.product)),
      child: Container(
        width: 146,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: palette.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.hairline, width: 0.9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.softSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: card.product.thumbnail.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: card.product.thumbnail,
                            fit: BoxFit.cover,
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
                Positioned(
                  left: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827).withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#$rank',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              card.unitLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: palette.muted,
              ),
            ),
            Text(
              card.product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.heading,
                height: 1.2,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    card.formattedSellingPrice,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: palette.heading,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Obx(() {
                  final qty =
                      cartController.quantityForProduct(card.product.id);
                  return _InlineBrandAddControl(
                    buttonKey: _ctaKey,
                    qty: qty,
                    addLabel: addLabel,
                    palette: palette,
                    compact: true,
                    onAdd: () {
                      HapticFeedback.lightImpact();
                      cartController.incrementProductQuantity(card.product);
                      onFlyToCart(_ctaKey, card.product.thumbnail);
                    },
                    onDecrement: () {
                      HapticFeedback.selectionClick();
                      cartController.decrementProductQuantity(card.product.id);
                    },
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

class _InlineBrandAddControl extends StatelessWidget {
  const _InlineBrandAddControl({
    required this.buttonKey,
    required this.qty,
    required this.addLabel,
    required this.palette,
    required this.onAdd,
    required this.onDecrement,
    this.compact = false,
  });

  final GlobalKey buttonKey;
  final int qty;
  final String addLabel;
  final BrandPalette palette;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 28.0 : 32.0;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: qty <= 0
          ? GestureDetector(
              key: ValueKey('add_$compact'),
              onTap: onAdd,
              child: Container(
                key: buttonKey,
                height: h,
                padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 14),
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  addLabel,
                  style: TextStyle(
                    color: palette.onAccent,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            )
          : Container(
              key: ValueKey('cnt_$compact'),
              height: h,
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
                        size: 15,
                        color: palette.onAccent,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: RollUpCounterText(
                      count: qty,
                      style: TextStyle(
                        color: palette.onAccent,
                        fontSize: 12,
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
                        size: 15,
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
