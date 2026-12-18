import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Unified, constant production-grade `View Cart ->` floating capsule used
/// identically across Wishlist, Product Details (PDP), Brand Storefront,
/// Category Listing, Store, Home, and All Products.
class FloatingViewCartCapsule extends StatelessWidget {
  const FloatingViewCartCapsule({
    super.key,
    this.pillKey,
    this.includeBottomSafeArea = true,
    this.bottomPadding = 12.0,
    this.onTap,
  });

  final Key? pillKey;
  final bool includeBottomSafeArea;
  final double bottomPadding;
  final VoidCallback? onTap;

  static Color _resolveAccent(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness == Brightness.dark) {
      final hsl = HSLColor.fromColor(theme.colorScheme.primary);
      if (hsl.lightness < 0.34) {
        return hsl.withLightness(0.36).withSaturation(0.68).toColor();
      }
      if (hsl.lightness > 0.48) {
        return hsl.withLightness(0.40).toColor();
      }
      return theme.colorScheme.primary;
    }
    return const Color(0xFF0C831F);
  }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final thumbCache = (28 * dpr).round().clamp(48, 112);
    final accent = _resolveAccent(context);
    const onAccent = Colors.white;

    return Obx(() {
      final cfg = AppConfigController.orRegister.config.value;
      final currencySymbol =
          cfg.currencySymbol.isNotEmpty ? cfg.currencySymbol : '₹';
      final itemsSuffix =
          cfg.itemsSuffix.isNotEmpty ? cfg.itemsSuffix : 'items';
      final viewCartLabel =
          cfg.viewCartLabel.isNotEmpty ? cfg.viewCartLabel : 'View Cart';

      final totalItems = cartController.totalCartItems;
      final items = cartController.cartItems.toList(growable: false);
      final subtotal = items.fold<double>(
        0.0,
        (sum, e) => sum + ((e.price ?? 0.0) * e.quantity),
      );
      final visible = totalItems > 0;
      final thumbs = items
          .map((e) => e.image ?? '')
          .where((u) => u.isNotEmpty)
          .toSet()
          .take(3)
          .toList(growable: false);

      Widget capsule = IgnorePointer(
        ignoring: !visible,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            offset: visible ? Offset.zero : const Offset(0, 0.5),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 170),
              opacity: visible ? 1.0 : 0.0,
              child: RepaintBoundary(
                child: GestureDetector(
                  key: pillKey,
                  onTap: visible
                      ? (onTap ?? () => Get.to(() => const CartScreen()))
                      : null,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _OverlappingCartThumbs(
                          thumbs: thumbs,
                          accent: accent,
                          thumbCache: thumbCache,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RollUpCounterText(
                                count: totalItems,
                                style: const TextStyle(
                                  color: onAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  ' $itemsSuffix • $currencySymbol${subtotal.round()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: onAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                viewCartLabel,
                                style: const TextStyle(
                                  color: onAccent,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: onAccent,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      if (includeBottomSafeArea) {
        capsule = SafeArea(top: false, child: capsule);
      }
      return capsule;
    });
  }
}

class _OverlappingCartThumbs extends StatelessWidget {
  const _OverlappingCartThumbs({
    required this.thumbs,
    required this.accent,
    required this.thumbCache,
  });

  final List<String> thumbs;
  final Color accent;
  final int thumbCache;

  @override
  Widget build(BuildContext context) {
    final displayCount = thumbs.isNotEmpty ? thumbs.length : 1;
    return SizedBox(
      width: 28.0 + (displayCount - 1) * 14.0,
      height: 28,
      child: Stack(
        children: [
          for (var i = 0; i < displayCount; i++)
            Positioned(
              left: i * 14.0,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: accent, width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: thumbs.isNotEmpty && thumbs[i].startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: thumbs[i],
                        fit: BoxFit.cover,
                        memCacheWidth: thumbCache,
                        memCacheHeight: thumbCache,
                        fadeInDuration: Duration.zero,
                        placeholder: (_, _) => Icon(
                          Icons.shopping_bag_outlined,
                          size: 13,
                          color: accent,
                        ),
                        errorWidget: (_, _, _) => Icon(
                          Icons.shopping_bag_outlined,
                          size: 13,
                          color: accent,
                        ),
                      )
                    : Icon(
                        Icons.shopping_bag_outlined,
                        size: 13,
                        color: accent,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
