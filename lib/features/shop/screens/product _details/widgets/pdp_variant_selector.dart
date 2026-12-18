import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Dynamic pack/unit selector supporting Weight / Volume / Piece / Pack / Combo,
/// floating API badges (`BEST VALUE`), in-cart indicator chip, OOS state, and
/// loose-quantity custom stepper when `allowCustomStep == true`.
class PdpVariantSelector extends StatelessWidget {
  const PdpVariantSelector({
    super.key,
    required this.productId,
    required this.sectionTitle,
    required this.availableModes,
    required this.selectedMode,
    required this.visibleVariants,
    required this.selectedVariant,
    required this.customQuantityMultiplier,
    required this.currencySymbol,
    required this.labels,
    required this.onSelectMode,
    required this.onSelectVariant,
    required this.onIncrementCustomStep,
    required this.onDecrementCustomStep,
  });

  final String productId;
  final String sectionTitle;
  final List<VariantUnitMode> availableModes;
  final VariantUnitMode? selectedMode;
  final List<ProductVariantModel> visibleVariants;
  final ProductVariantModel? selectedVariant;
  final double customQuantityMultiplier;
  final String currencySymbol;
  final PdpUiLabels labels;
  final ValueChanged<VariantUnitMode> onSelectMode;
  final ValueChanged<ProductVariantModel> onSelectVariant;
  final VoidCallback onIncrementCustomStep;
  final VoidCallback onDecrementCustomStep;

  String _fmt(double v) =>
      v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    if (visibleVariants.isEmpty) return const SizedBox.shrink();
    final tokens = PdpThemeTokens.of(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  sectionTitle,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.heading,
                    letterSpacing: -0.2,
                  ),
                ),
                if (selectedVariant != null &&
                    selectedVariant!.subLabel.isNotEmpty)
                  Text(
                    selectedVariant!.subLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: tokens.muted,
                    ),
                  ),
              ],
            ),
          ),

          // Optional segmented unit-mode toggle only when > 1 unitMode exists
          if (availableModes.length > 1) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 16),
                itemCount: availableModes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final mode = availableModes[idx];
                  final active = mode == selectedMode;
                  final label =
                      labels.unitModeLabels[mode.name] ?? mode.name.toUpperCase();
                  return GestureDetector(
                    key: Key('pdp_unit_mode_${mode.name}'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectMode(mode);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: active ? tokens.emeraldSoft : tokens.softSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active ? tokens.emerald : tokens.hairline,
                          width: active ? 1.2 : 0.8,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? tokens.emerald : tokens.body,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Horizontal Interactive Variant Cards
          SizedBox(
            height: 122,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(0, 8, 16, 2),
              itemCount: visibleVariants.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final v = visibleVariants[idx];
                final isSelected = selectedVariant?.variantId == v.variantId;
                return _VariantCard(
                  variant: v,
                  productId: productId,
                  isSelected: isSelected,
                  currencySymbol: currencySymbol,
                  labels: labels,
                  cartController: cartController,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectVariant(v);
                  },
                );
              },
            ),
          ),

          // Dynamic Loose-Quantity Custom Stepper when allowCustomStep == true
          if (selectedVariant != null && selectedVariant!.allowCustomStep)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: tokens.emeraldSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: tokens.emerald.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_fmt(customQuantityMultiplier)} ${selectedVariant!.netQuantityUnit}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: tokens.heading,
                          ),
                        ),
                        if (selectedVariant!.unitSalePriceLabel.isNotEmpty)
                          Text(
                            selectedVariant!.unitSalePriceLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: tokens.emerald,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          key: const Key('pdp_custom_step_dec'),
                          onPressed:
                              customQuantityMultiplier > selectedVariant!.minQty
                                  ? onDecrementCustomStep
                                  : null,
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                          color: tokens.emerald,
                        ),
                        Text(
                          '${_fmt(customQuantityMultiplier)} ${selectedVariant!.netQuantityUnit}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.heading,
                          ),
                        ),
                        IconButton(
                          key: const Key('pdp_custom_step_inc'),
                          onPressed:
                              customQuantityMultiplier < selectedVariant!.maxQty
                                  ? onIncrementCustomStep
                                  : null,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          color: tokens.emerald,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    required this.variant,
    required this.productId,
    required this.isSelected,
    required this.currencySymbol,
    required this.labels,
    required this.cartController,
    required this.onTap,
  });

  final ProductVariantModel variant;
  final String productId;
  final bool isSelected;
  final String currencySymbol;
  final PdpUiLabels labels;
  final CartController? cartController;
  final VoidCallback onTap;

  String _fmt(double v) =>
      v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final hasBadge = variant.badgeText.isNotEmpty;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          key: Key('pdp_variant_${variant.variantId}'),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 136,
            padding: const EdgeInsets.fromLTRB(11, 12, 11, 9),
            decoration: BoxDecoration(
              color: !variant.inStock
                  ? tokens.softSurface.withValues(alpha: 0.7)
                  : isSelected
                      ? tokens.emeraldSoft
                      : tokens.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? tokens.emerald
                    : tokens.hairline,
                width: isSelected ? 1.6 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        variant.displayLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: variant.inStock
                              ? tokens.heading
                              : tokens.muted,
                        ),
                      ),
                    ),
                    if (cartController != null)
                      Obx(() {
                        final qty = cartController!.quantityForVariant(
                          productId,
                          variant.variantId,
                        );
                        if (qty <= 0) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.buttonBg,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '$qty ${labels.inCartSuffix}',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: tokens.onButtonBg,
                            ),
                          ),
                        );
                      }),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!variant.inStock)
                      Text(
                        labels.outOfStockLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.badgeCoralText,
                        ),
                      )
                    else
                      Row(
                        children: [
                          Text(
                            '$currencySymbol${_fmt(variant.price)}',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: tokens.heading,
                            ),
                          ),
                          if (variant.mrp > variant.price) ...[
                            const SizedBox(width: 5),
                            Text(
                              '$currencySymbol${_fmt(variant.mrp)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                    if (variant.resolvedUnitPriceLabel(currencySymbol: currencySymbol).isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        variant.resolvedUnitPriceLabel(
                          currencySymbol: currencySymbol,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: tokens.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (hasBadge)
          Positioned(
            top: -7,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: variant.isBestValue
                    ? tokens.buttonBg
                    : tokens.verifiedBlue,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                variant.badgeText,
                style: TextStyle(
                  color: tokens.onButtonBg,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
