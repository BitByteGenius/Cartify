import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Unified reusable OjiKart Cart Bag button with an optional circular outlined
/// wrapper and a granular, roll-up animated live item count badge.
class TCartCounterIcon extends StatelessWidget {
  const TCartCounterIcon({
    super.key,
    this.onPressed,
    this.iconColor,
    this.counterBgColor,
    this.counterTextColor,
    this.backgroundColor,
    this.borderColor,
    this.badgeBorderColor,
    this.circularWrapper = false,
    this.circleDiameter = 38.0,
    this.iconSize,
  });

  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? counterBgColor;
  final Color? counterTextColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? badgeBorderColor;
  final bool circularWrapper;
  final double circleDiameter;
  final double? iconSize;

  void _handleTap() {
    if (onPressed != null) {
      onPressed!();
    } else {
      Get.to(() => const CartScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = THelperFunction.isDarkMode(context);
    final cartController = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final resolvedBg = backgroundColor ??
        (dark
            ? theme.colorScheme.surface.withValues(alpha: 0.92)
            : theme.colorScheme.surface.withValues(alpha: 0.94));
    final resolvedBorder = borderColor ??
        (dark ? AppColors.darkBorder : AppColors.border);
    final resolvedIconColor = iconColor ??
        (circularWrapper
            ? (dark ? AppColors.darkHeading : AppColors.heading)
            : (dark ? AppColors.darkHeading : AppColors.heading));
    final resolvedBadgeBorder = badgeBorderColor ?? resolvedBg;
    final cartLabel = AppConfigController.orRegister.config.value.cartTitle;
    final tooltipText = cartLabel.isNotEmpty ? cartLabel : 'Cart';
    final resolvedIconSize = iconSize ?? (circularWrapper ? 19.0 : 22.0);

    final badge = Obx(() {
      final count = cartController.totalCartItems;
      if (count <= 0) return const SizedBox.shrink();
      final bg = counterBgColor ?? AppColors.secondary;
      final fg = counterTextColor ?? AppColors.onPrimary;
      return RepaintBoundary(
        child: Container(
          key: const Key('cart_bag_badge'),
          constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(100),
            border: circularWrapper
                ? Border.all(color: resolvedBadgeBorder, width: 1.2)
                : null,
          ),
          alignment: Alignment.center,
          child: count > 99
              ? Text(
                  '99+',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 9.5,
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                )
              : RollUpCounterText(
                  count: count,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
      );
    });

    if (circularWrapper) {
      return Semantics(
        button: true,
        label: tooltipText,
        child: Tooltip(
          message: tooltipText,
          child: InkResponse(
            onTap: _handleTap,
            radius: circleDiameter * 0.65,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: circleDiameter,
                      height: circleDiameter,
                      decoration: BoxDecoration(
                        color: resolvedBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: resolvedBorder,
                          width: 0.9,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 4,
                            offset: Offset(0, 1.5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Iconsax.shopping_bag,
                          size: resolvedIconSize,
                          color: resolvedIconColor,
                        ),
                      ),
                    ),
                    Positioned(right: -1, top: -1, child: badge),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: tooltipText,
      child: Tooltip(
        message: tooltipText,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: _handleTap,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: Icon(
                Iconsax.shopping_bag,
                size: resolvedIconSize,
                color: resolvedIconColor,
              ),
            ),
            Positioned(right: 4, top: 4, child: badge),
          ],
        ),
      ),
    );
  }
}
