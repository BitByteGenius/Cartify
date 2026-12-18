import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';

/// Above-the-fold Buy Box featuring Seller/Brand + ETA row, Product Title &
/// Subtitle, Tappable Rating Pill, and Modern Price & Value hierarchy.
class PdpCoreBuyBox extends StatelessWidget {
  const PdpCoreBuyBox({
    super.key,
    required this.detail,
    required this.selectedVariant,
    required this.sellingPrice,
    required this.mrpPrice,
    required this.discountPercent,
    required this.unitComparisonLabel,
    required this.currencySymbol,
    required this.onBrandTap,
    required this.onRatingsTap,
  });

  final ProductDetailModel detail;
  final ProductVariantModel? selectedVariant;
  final double sellingPrice;
  final double mrpPrice;
  final int discountPercent;
  final String unitComparisonLabel;
  final String currencySymbol;
  final VoidCallback onBrandTap;
  final VoidCallback onRatingsTap;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final labels = detail.uiLabels;
    final savings = mrpPrice > sellingPrice ? mrpPrice - sellingPrice : 0.0;
    final rating = detail.ratingSummary;
    final delivery = detail.deliveryInfo;
    final variant = selectedVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Standardized 28dp Brand / Freshness / Delivery ETA / Urgency pills
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                key: const Key('pdp_brand_chip'),
                onTap: onBrandTap,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: tokens.softSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: tokens.hairline, width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        detail.sellerLabel.isNotEmpty
                            ? detail.sellerLabel
                            : detail.brand.name,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.heading,
                        ),
                      ),
                      if (detail.brand.isVerified) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.verified_rounded,
                          size: 13.5,
                          color: tokens.verifiedBlue,
                        ),
                      ],
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 14.5,
                        color: tokens.muted,
                      ),
                    ],
                  ),
                ),
              ),
              if (delivery.freshnessTag.isNotEmpty)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: tokens.emeraldSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: tokens.emerald.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        delivery.freshnessTag,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.emerald,
                        ),
                      ),
                    ],
                  ),
                ),
              if (delivery.deliveryBadgeLabel.isNotEmpty)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: tokens.softSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: tokens.hairline, width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        delivery.deliveryBadgeLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.heading,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              if (variant != null && variant.isLowStock)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: tokens.badgeCoralBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: tokens.badgeCoralText.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${delivery.lowStockPrefix}${variant.stockCount}${delivery.lowStockSuffix}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.badgeCoralText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // 2. Crisp Title + 2-Line Subtitle
          Text(
            detail.title,
            style: TextStyle(
              fontSize: 19.5,
              fontWeight: FontWeight.w700,
              color: tokens.heading,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          if (detail.subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              detail.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: tokens.muted,
                height: 1.32,
              ),
            ),
          ],

          const SizedBox(height: 8),

          // 3. Tappable Rating Pill with intl formatted count -> smooth-scrolls to Reviews
          if (rating.averageRating > 0)
            GestureDetector(
              key: const Key('pdp_rating_pill'),
              onTap: onRatingsTap,
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: tokens.emeraldSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: tokens.emerald.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 14.5,
                      color: tokens.emerald,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating.averageRating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: tokens.emerald,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Container(
                        width: 1,
                        height: 12,
                        color: tokens.emerald.withValues(alpha: 0.3),
                      ),
                    ),
                    Text(
                      '${rating.formattedTotalRatings} ${labels.ratingsSuffix}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: tokens.body,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                      color: tokens.emerald,
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 10),

          // 4. Unified Price & Value Block
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Wrap(
              key: ValueKey('${sellingPrice}_${variant?.variantId ?? ''}'),
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$currencySymbol${ProductVariantModel.formatAmount(sellingPrice)}',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: tokens.heading,
                    letterSpacing: -0.5,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (mrpPrice > sellingPrice)
                  Text(
                    '${labels.mrpPrefix}$currencySymbol${ProductVariantModel.formatAmount(mrpPrice)}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: tokens.muted,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: tokens.muted,
                      decorationThickness: 1.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (discountPercent > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.discountBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$discountPercent${labels.offSuffix}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: tokens.discountText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                if (savings > 0)
                  Text(
                    '${labels.savePrefix}$currencySymbol${ProductVariantModel.formatAmount(savings)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.emerald,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // Unit Comparison Price Pill + Inclusive of all taxes
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (unitComparisonLabel.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.softSurface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: tokens.hairline, width: 0.7),
                  ),
                  child: Text(
                    unitComparisonLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.body,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              if (labels.inclusiveTaxesLabel.isNotEmpty)
                Text(
                  labels.inclusiveTaxesLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: tokens.muted,
                  ),
                ),
            ],
          ),
          if (variant?.priorPrice30d != null) ...[
            const SizedBox(height: 4),
            Text(
              '${labels.priorLowPrefix}$currencySymbol${ProductVariantModel.formatAmount(variant!.priorPrice30d!)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
