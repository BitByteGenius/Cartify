import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Adaptive translucent -> solid surface sticky top bar that fades in the
/// truncated product title and bottom hairline divider once scrolled.
/// Features Back on the left and Wishlist Heart + Cart Bag on the right.
class PdpAdaptiveAppBar extends StatelessWidget {
  const PdpAdaptiveAppBar({
    super.key,
    required this.scrollOffsetNotifier,
    required this.title,
    required this.isWishlisted,
    required this.onBackTap,
    required this.onWishlistTap,
    required this.wishlistTooltip,
  });

  final ValueNotifier<double> scrollOffsetNotifier;
  final String title;
  final bool isWishlisted;
  final VoidCallback onBackTap;
  final VoidCallback onWishlistTap;
  final String wishlistTooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final topPad = MediaQuery.paddingOf(context).top;
    final btnSurface = tokens.surface.withValues(alpha: 0.92);

    return ValueListenableBuilder<double>(
      valueListenable: scrollOffsetNotifier,
      builder: (_, offset, _) {
        final t = ((offset - 120.0) / 140.0).clamp(0.0, 1.0);
        final titleAlpha = ((offset - 220.0) / 90.0).clamp(0.0, 1.0);

        return Container(
          padding: EdgeInsets.only(top: topPad + 4),
          decoration: BoxDecoration(
            color: tokens.surface.withValues(alpha: t),
            border: t > 0.45
                ? Border(
                    bottom: BorderSide(
                      color: tokens.hairline.withValues(alpha: t),
                      width: 0.6,
                    ),
                  )
                : null,
          ),
          child: SizedBox(
            height: 54,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  PdpCircleActionButton(
                    key: const Key('pdp_back_btn'),
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    backgroundColor: btnSurface,
                    borderColor: tokens.hairline,
                    iconColor: tokens.heading,
                    onTap: onBackTap,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: IgnorePointer(
                      child: titleAlpha <= 0.01
                          ? const SizedBox.shrink()
                          : Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.heading.withValues(alpha: titleAlpha),
                                letterSpacing: -0.2,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: wishlistTooltip,
                    child: Tooltip(
                      message: wishlistTooltip,
                      child: RepaintBoundary(
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: LiquidHeartButton(
                              key: const Key('pdp_wishlist_btn'),
                              size: 38,
                              isFavorite: isWishlisted,
                              backgroundColor: btnSurface,
                              outlineColor: tokens.heading,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                onWishlistTap();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TCartCounterIcon(
                    key: const Key('pdp_cart_bag_btn'),
                    circularWrapper: true,
                    circleDiameter: 38,
                    backgroundColor: btnSurface,
                    borderColor: tokens.hairline,
                    badgeBorderColor: tokens.surface,
                    iconColor: tokens.emerald,
                    counterBgColor: tokens.buttonBg,
                    counterTextColor: tokens.onButtonBg,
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
