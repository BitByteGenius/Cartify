import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/home_feed_controller.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Horizontal "Trending dishes near you" product carousel matching the exact
/// quick-commerce layout: 1:1 dish photo, floating `+` / roll-up stepper button,
/// Veg/Non-Veg indicator, 2-line dish name, MRP + yellow deal price badge,
/// mint rating pill, and muted store label.
class TrendingDishesSection extends StatelessWidget {
  const TrendingDishesSection({
    super.key,
    this.title,
    this.items,
  });

  final String? title;
  final List<TrendingDishItem>? items;

  static const Color _titleColor = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    final currencySymbol =
        AppConfigController.orRegister.config.value.currencySymbol;

    if (items != null) {
      final resolvedTitle = title ??
          (Get.isRegistered<HomeFeedController>()
              ? HomeFeedController.instance.feed.value.trendingDishesTitle
              : '');
      return _buildContent(
        resolvedTitle,
        items!,
        currencySymbol,
      );
    }

    final feedCtrl = Get.isRegistered<HomeFeedController>()
        ? HomeFeedController.instance
        : Get.put(HomeFeedController());

    return Obx(() {
      final feed = feedCtrl.feed.value;
      return _buildContent(
        title ?? feed.trendingDishesTitle,
        feed.trendingDishes,
        currencySymbol,
      );
    });
  }

  Widget _buildContent(
    String sectionTitle,
    List<TrendingDishItem> resolvedItems,
    String currencySymbol,
  ) {
    if (resolvedItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              sectionTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _titleColor,
                letterSpacing: -0.3,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 292,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: resolvedItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _TrendingDishCard(
                dish: resolvedItems[index],
                currencySymbol: currencySymbol,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendingDishCard extends StatelessWidget {
  const _TrendingDishCard({
    required this.dish,
    required this.currencySymbol,
  });

  final TrendingDishItem dish;
  final String currencySymbol;

  static const Color _cardTitleColor = Color(0xFF1F2937);
  static const Color _mrpColor = Color(0xFF4B5563);
  static const Color _yellowTag = Color(0xFFFFE141);
  static const Color _mintPillBg = Color(0xFFE6F7F0);
  static const Color _mintPillText = Color(0xFF0F8A65);
  static const Color _storeColor = Color(0xFF757575);
  static const Color _plusColor = Color(0xFF1BA672);

  String _formatPrice(double value) {
    if (value == value.truncateToDouble()) {
      return '$currencySymbol${value.toInt()}';
    }
    return '$currencySymbol${value.toStringAsFixed(2)}';
  }

  String _formatRating(double rating) {
    if (rating == rating.truncateToDouble()) {
      return '${rating.toInt()}';
    }
    return rating.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final productModel = dish.toProductModel();
    final cartRegistered = Get.isRegistered<CartController>();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ProductPreviewPopup.show(context, product: productModel),
      child: SizedBox(
        width: 148,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 1:1 Dish Image + floating bottom-right `+` / stepper button
            AspectRatio(
              aspectRatio: 1.0,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: ShowcaseCachedImage(
                          imageUrl: dish.imageUrl,
                          fallbackIcon: Icons.fastfood_outlined,
                          fit: BoxFit.cover,
                          memCacheWidth: 340,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: cartRegistered
                        ? Obx(() {
                            final cart = CartController.instance;
                            final qty = cart.quantityForProduct(dish.id);
                            return _FloatingAddButton(
                              dishId: dish.id,
                              quantity: qty,
                              onIncrement: () =>
                                  cart.incrementProductQuantity(productModel),
                              onDecrement: () =>
                                  cart.decrementProductQuantity(dish.id),
                            );
                          })
                        : _FloatingAddButton(
                            dishId: dish.id,
                            quantity: 0,
                            onIncrement: () => ProductPreviewPopup.show(
                              context,
                              product: productModel,
                            ),
                            onDecrement: () {},
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 2. Veg / Non-Veg Icon + 2-line Dish Title
            SizedBox(
              height: 36,
              child: Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 5, bottom: 1),
                        child: _VegNonVegIndicator(isVeg: dish.isVeg),
                      ),
                    ),
                    TextSpan(text: dish.title),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: _cardTitleColor,
                  height: 1.22,
                  letterSpacing: -0.15,
                ),
              ),
            ),

            const SizedBox(height: 6),

            // 3. Price Row (Strikethrough MRP + Yellow Deal Tag)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  _formatPrice(dish.mrp),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _mrpColor,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: _mrpColor,
                    height: 1.1,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: _yellowTag,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF111827),
                        offset: Offset(1.5, 1.0),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    _formatPrice(dish.offerPrice),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                      height: 1.1,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            // 4. Mint Rating Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
              decoration: BoxDecoration(
                color: _mintPillBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: _mintPillText,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '${_formatRating(dish.rating)} (${dish.reviewCountLabel})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _mintPillText,
                        height: 1.1,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 5. Hairline Divider + Restaurant / Store Name
            Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              height: 1,
              color: const Color(0xFFEEEEEE),
            ),
            Text(
              dish.restaurantName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: _storeColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingAddButton extends StatelessWidget {
  const _FloatingAddButton({
    required this.dishId,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String dishId;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    if (quantity <= 0) {
      return GestureDetector(
        key: Key('trending_dish_add_$dishId'),
        behavior: HitTestBehavior.opaque,
        onTap: onIncrement,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
              width: 0.6,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.add_rounded,
              size: 22,
              color: _TrendingDishCard._plusColor,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _TrendingDishCard._plusColor,
            width: 1.1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              key: Key('trending_dish_dec_$dishId'),
              behavior: HitTestBehavior.opaque,
              onTap: onDecrement,
              child: const SizedBox(
                width: 24,
                height: 34,
                child: Icon(
                  Icons.remove_rounded,
                  size: 17,
                  color: _TrendingDishCard._plusColor,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: RollUpCounterText(
                count: quantity,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _TrendingDishCard._plusColor,
                ),
              ),
            ),
            GestureDetector(
              key: Key('trending_dish_inc_$dishId'),
              behavior: HitTestBehavior.opaque,
              onTap: onIncrement,
              child: const SizedBox(
                width: 24,
                height: 34,
                child: Icon(
                  Icons.add_rounded,
                  size: 17,
                  color: _TrendingDishCard._plusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VegNonVegIndicator extends StatelessWidget {
  const _VegNonVegIndicator({required this.isVeg});

  final bool isVeg;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? const Color(0xFF0F8A65) : const Color(0xFFDC2626);

    return Container(
      width: 13,
      height: 13,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color, width: 1.25),
      ),
      child: Center(
        child: isVeg
            ? Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              )
            : CustomPaint(
                size: const Size(7, 6),
                painter: _TrianglePainter(color: color),
              ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
