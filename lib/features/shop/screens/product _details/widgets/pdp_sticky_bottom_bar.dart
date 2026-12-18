import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/animations/wavy_success_badge.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Compact floating `View Cart ->` cue docked cleanly above the sticky
/// footer inside the PDP body Stack whenever totalCartItems >= 1.
class PdpFloatingViewCartPill extends StatelessWidget {
  const PdpFloatingViewCartPill({
    super.key,
    required this.labels,
  });

  final PdpUiLabels labels;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    return Obx(() {
      final totalCount = cartController.totalCartItems;
      final visible = totalCount > 0;
      return IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          offset: visible ? Offset.zero : const Offset(0, 0.35),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: visible ? 1.0 : 0.0,
            child: GestureDetector(
              key: const Key('pdp_view_cart_pill'),
              onTap: visible ? () => Get.to(() => const CartScreen()) : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: tokens.buttonBg,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x2E000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.onButtonBg.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: RepaintBoundary(
                        child: RollUpCounterText(
                          count: totalCount,
                          style: TextStyle(
                            color: tokens.onButtonBg,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      labels.viewCartLabel,
                      style: TextStyle(
                        color: tokens.onButtonBg,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: tokens.onButtonBg,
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

/// SafeArea-protected sticky bottom Buy Bar displaying selected unit/price/savings
/// on the left and Add to Cart / Roll-Up Counter / Notify Me + See Similar on
/// the right.
class PdpStickyBottomBar extends StatelessWidget {
  const PdpStickyBottomBar({
    super.key,
    required this.productId,
    required this.productTitle,
    required this.variantLabel,
    required this.sellingPrice,
    required this.mrpPrice,
    required this.variantId,
    required this.inStock,
    required this.isNotified,
    required this.currencySymbol,
    required this.labels,
    required this.onAddToCart,
    required this.onDecrementCart,
    required this.onNotifyMe,
    required this.onSeeSimilar,
  });

  final String productId;
  final String productTitle;
  final String variantLabel;
  final double sellingPrice;
  final double mrpPrice;
  final String variantId;
  final bool inStock;
  final bool isNotified;
  final String currencySymbol;
  final PdpUiLabels labels;
  final VoidCallback onAddToCart;
  final VoidCallback onDecrementCart;
  final VoidCallback onNotifyMe;
  final VoidCallback onSeeSimilar;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final savings = mrpPrice > sellingPrice ? mrpPrice - sellingPrice : 0.0;

    return Container(
      key: const Key('pdp_sticky_bottom_bar'),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          top: BorderSide(color: tokens.hairline, width: 0.8),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Column(
                    key: ValueKey('${variantId}_${sellingPrice}_${variantLabel}'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (variantLabel.isNotEmpty)
                        Text(
                          variantLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$currencySymbol${ProductVariantModel.formatAmount(sellingPrice)}',
                            style: TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              color: tokens.heading,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (mrpPrice > sellingPrice) ...[
                            const SizedBox(width: 5),
                            Text(
                              '$currencySymbol${ProductVariantModel.formatAmount(mrpPrice)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.muted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: tokens.muted,
                                decorationThickness: 1.4,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (savings > 0)
                        Text(
                          '${labels.savePrefix}$currencySymbol${ProductVariantModel.formatAmount(savings)}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.emerald,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (!inStock) ...[
                TextButton(
                  key: const Key('pdp_see_similar_btn'),
                  onPressed: onSeeSimilar,
                  child: Text(
                    labels.seeSimilarLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tokens.emerald,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    key: const Key('pdp_notify_me_btn'),
                    onPressed: isNotified ? null : onNotifyMe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isNotified ? tokens.softSurface : tokens.heading,
                      foregroundColor:
                          isNotified ? tokens.emerald : tokens.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      isNotified
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                      size: 17,
                    ),
                    label: Text(
                      isNotified ? labels.notifiedLabel : labels.notifyMeLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ] else
                Obx(() {
                  final qty = cartController.quantityForVariant(
                    productId,
                    variantId,
                  );
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: qty <= 0
                        ? SizedBox(
                            key: const ValueKey('pdp_cta_add'),
                            height: 44,
                            child: ElevatedButton(
                              key: const Key('pdp_add_to_cart_btn'),
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                onAddToCart();
                                WavyAddToCartSuccessOverlay.show(
                                  context,
                                  productTitle: productTitle,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tokens.buttonBg,
                                foregroundColor: tokens.onButtonBg,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                labels.addToCartLabel,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                        : Container(
                            key: const Key('pdp_bottom_counter'),
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: tokens.buttonBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: const Key('pdp_bottom_dec_btn'),
                                  constraints: const BoxConstraints(
                                    minWidth: 44,
                                    minHeight: 44,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    onDecrementCart();
                                  },
                                  icon: Icon(
                                    Icons.remove_rounded,
                                    color: tokens.onButtonBg,
                                    size: 19,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: RepaintBoundary(
                                    child: RollUpCounterText(
                                      count: qty,
                                      style: TextStyle(
                                        color: tokens.onButtonBg,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const Key('pdp_bottom_inc_btn'),
                                  constraints: const BoxConstraints(
                                    minWidth: 44,
                                    minHeight: 44,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    onAddToCart();
                                  },
                                  icon: Icon(
                                    Icons.add_rounded,
                                    color: tokens.onButtonBg,
                                    size: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
