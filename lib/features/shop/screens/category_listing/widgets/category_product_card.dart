import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Quick-commerce 2-column product card matching the exact Blinkit/OjiKart
/// card anatomy: swipeable image box + carousel dots + veg/non-veg badge,
/// weight/pcs + ADD (`2 options` pill) / roll-up cart stepper, unit price,
/// bold price + strikethrough MRP + blue `% OFF` label, 3-line title,
/// Frozen/nutrition pills, 5-star rating count, delivery time + low stock.
class CategoryProductCard extends StatefulWidget {
  const CategoryProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  final CategoryProductItem product;
  final VoidCallback? onTap;

  @override
  State<CategoryProductCard> createState() => _CategoryProductCardState();
}

class _CategoryProductCardState extends State<CategoryProductCard> {
  VariantOption? _selectedVariant;

  static const Color _green = Color(0xFF0C831F);
  static const Color _lightGreenBg = Color(0xFFEDF8F0);
  static const Color _titleColor = Color(0xFF111827);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _discountBlue = Color(0xFF2563EB);
  static const Color _frozenBg = Color(0xFFEAF4FF);
  static const Color _frozenText = Color(0xFF1D6FE2);
  static const Color _nutritionBg = Color(0xFFF5F3E7);
  static const Color _nutritionText = Color(0xFF5C5338);
  static const Color _starGold = Color(0xFFF5B400);

  String _formatPrice(double value) =>
      AppConfigController.orRegister.formatPrice(value);

  Future<void> _openVariantPicker(BuildContext context) async {
    final variants = widget.product.variants;
    if (variants.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _titleColor,
                ),
              ),
              const SizedBox(height: 12),
              for (final variant in variants)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() => _selectedVariant = variant);
                      if (Get.isRegistered<CartController>()) {
                        CartController.instance.incrementProductQuantity(
                          widget.product.toProductModel(selectedVariant: variant),
                        );
                      }
                      Navigator.of(sheetCtx).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedVariant?.id == variant.id
                              ? _green
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  variant.label,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: _titleColor,
                                  ),
                                ),
                                if (variant.piecesLabel != null)
                                  Text(
                                    variant.piecesLabel!,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: _mutedText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            _formatPrice(variant.price),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: _titleColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _green, width: 1.1),
                            ),
                            child: Text(
                              AppConfigController.orRegister.config.value.addCtaLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.product;
    final activeVariant = _selectedVariant;
    final effectiveWeight = activeVariant?.weightLabel ?? item.weightLabel;
    final effectivePieces = activeVariant?.piecesLabel ?? item.piecesLabel;
    final effectivePrice = activeVariant?.price ?? item.offerPrice;
    final effectiveMrp = activeVariant?.mrp ?? item.mrp;
    final effectiveUnitLabel =
        activeVariant?.unitPriceLabel ?? item.unitPriceLabel;
    final bridgedModel = item.toProductModel(selectedVariant: activeVariant);
    final cartRegistered = Get.isRegistered<CartController>();

    return GestureDetector(
      key: Key('category_product_card_${item.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap ??
          () => ProductPreviewPopup.show(context, product: bridgedModel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Rounded Image Container + Carousel Dots + Veg/Non-Veg Indicator
          AspectRatio(
            aspectRatio: 1.0,
            child: _ProductImageCarousel(
              images: item.images,
              isVeg: item.isVeg,
            ),
          ),

          const SizedBox(height: 6),

          // 2. Quantity + ADD Button Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      effectiveWeight,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _titleColor,
                        height: 1.2,
                      ),
                    ),
                    if (effectivePieces != null && effectivePieces.isNotEmpty)
                      Text(
                        effectivePieces,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B5563),
                          height: 1.2,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              cartRegistered
                  ? Obx(() {
                      final cart = CartController.instance;
                      final qty = cart.quantityForProduct(bridgedModel.id);
                      return _CategoryAddButton(
                        productId: item.id,
                        quantity: qty,
                        optionsCount: item.variants.length,
                        onAdd: () => cart.incrementProductQuantity(bridgedModel),
                        onRemove: () =>
                            cart.decrementProductQuantity(bridgedModel.id),
                        onOptionsTap: () => _openVariantPicker(context),
                      );
                    })
                  : _CategoryAddButton(
                      productId: item.id,
                      quantity: 0,
                      optionsCount: item.variants.length,
                      onAdd: () => ProductPreviewPopup.show(
                        context,
                        product: bridgedModel,
                      ),
                      onRemove: () {},
                      onOptionsTap: () => _openVariantPicker(context),
                    ),
            ],
          ),

          const SizedBox(height: 5),

          // 3. Per-unit price, Offer price + Strikethrough MRP, Discount %
          if (effectiveUnitLabel.isNotEmpty)
            Text(
              effectiveUnitLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: _mutedText,
                height: 1.15,
              ),
            ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _formatPrice(effectivePrice),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: _titleColor,
                  height: 1.15,
                  letterSpacing: -0.2,
                ),
              ),
              if (effectiveMrp > effectivePrice) ...[
                const SizedBox(width: 4),
                Text(
                  _formatPrice(effectiveMrp),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8A94A6),
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Color(0xFF8A94A6),
                    height: 1.15,
                  ),
                ),
              ],
            ],
          ),
          if (item.discountPercent > 0) ...[
            const SizedBox(height: 2),
            Text(
              '${item.discountPercent}% OFF on MRP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _discountBlue,
                height: 1.15,
              ),
            ),
          ],

          const SizedBox(height: 4),

          // 4. 3-line Product Title
          Text(
            item.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _titleColor,
              height: 1.24,
              letterSpacing: -0.15,
            ),
          ),

          // 5. Feature & Nutrition Pills
          if (item.isFrozen || item.nutritionTags.isNotEmpty) ...[
            const SizedBox(height: 5),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                if (item.isFrozen)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: _frozenBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.ac_unit_rounded,
                          size: 11,
                          color: _frozenText,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          AppConfigController.orRegister.config.value.frozenLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _frozenText,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final tag in item.nutritionTags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: _nutritionBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tag.label,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _nutritionText,
                        height: 1.1,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 5),

          // 6. 5 Golden Stars + Review Count
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                Icon(
                  i < item.rating.floor()
                      ? Icons.star_rounded
                      : (i < item.rating
                          ? Icons.star_half_rounded
                          : Icons.star_border_rounded),
                  size: 12,
                  color: _starGold,
                ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.formattedReviewCount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: _mutedText,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // 7. Delivery Time & Low Stock Badge
          Row(
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 11.5,
                color: Color(0xFF4B5563),
              ),
              const SizedBox(width: 3),
              Text(
                '${item.deliveryMinutes} mins',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4B5563),
                  height: 1.15,
                ),
              ),
              if (item.lowStockLeft != null) ...[
                const SizedBox(width: 7),
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 11,
                  color: Color(0xFF4B5563),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    '${item.lowStockLeft} left',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B5563),
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryAddButton extends StatelessWidget {
  const _CategoryAddButton({
    required this.productId,
    required this.quantity,
    required this.optionsCount,
    required this.onAdd,
    required this.onRemove,
    required this.onOptionsTap,
  });

  final String productId;
  final int quantity;
  final int optionsCount;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onOptionsTap;

  @override
  Widget build(BuildContext context) {
    if (quantity > 0) {
      return GestureDetector(
        onTap: () {},
        child: Container(
          key: Key('category_stepper_$productId'),
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: _CategoryProductCardState._green,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                key: Key('category_dec_btn_$productId'),
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: const SizedBox(
                  width: 22,
                  height: 28,
                  child: Icon(
                    Icons.remove_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: RollUpCounterText(
                  count: quantity,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                key: Key('category_inc_btn_$productId'),
                behavior: HitTestBehavior.opaque,
                onTap: onAdd,
                child: const SizedBox(
                  width: 22,
                  height: 28,
                  child: Icon(
                    Icons.add_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final hasOptions = optionsCount > 1;
    return Container(
      width: 68,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _CategoryProductCardState._green,
          width: 1.1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: Key('category_add_btn_$productId'),
            behavior: HitTestBehavior.opaque,
            onTap: onAdd,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: hasOptions ? 4.5 : 7,
              ),
              child: Center(
                child: Text(
                  AppConfigController.orRegister.config.value.addCtaLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _CategoryProductCardState._green,
                    height: 1.1,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
          if (hasOptions)
            GestureDetector(
              key: Key('category_options_btn_$productId'),
              behavior: HitTestBehavior.opaque,
              onTap: onOptionsTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 2),
                color: _CategoryProductCardState._lightGreenBg,
                child: Text(
                  '$optionsCount options',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: _CategoryProductCardState._green,
                    height: 1.1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VegNonVegBadge extends StatelessWidget {
  const _VegNonVegBadge({required this.isVeg});

  final bool isVeg;

  @override
  Widget build(BuildContext context) {
    final color =
        isVeg ? const Color(0xFF0C831F) : const Color(0xFF9A3412);

    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: color, width: 1.3),
      ),
      child: Center(
        child: isVeg
            ? Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              )
            : CustomPaint(
                size: const Size(8, 7),
                painter: _NonVegTrianglePainter(color: color),
              ),
      ),
    );
  }
}

class _NonVegTrianglePainter extends CustomPainter {
  const _NonVegTrianglePainter({required this.color});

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
  bool shouldRepaint(covariant _NonVegTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Isolated image carousel with localized [ValueNotifier] dot indicator
/// so swiping images never triggers a parent [CategoryProductCard] rebuild.
class _ProductImageCarousel extends StatefulWidget {
  const _ProductImageCarousel({
    required this.images,
    required this.isVeg,
  });

  final List<String> images;
  final bool isVeg;

  @override
  State<_ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<_ProductImageCarousel> {
  final ValueNotifier<int> _activeIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _activeIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFECEEF2),
            width: 0.7,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                itemCount: images.isNotEmpty ? images.length : 1,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (idx) => _activeIndex.value = idx,
                itemBuilder: (_, idx) {
                  final img = images.isNotEmpty ? images[idx] : '';
                  return ShowcaseCachedImage(
                    imageUrl: img,
                    fit: BoxFit.cover,
                    memCacheWidth: 320,
                  );
                },
              ),
              if (images.length > 1)
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _activeIndex,
                    builder: (_, currentIdx, _) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          images.length.clamp(1, 5),
                          (dotIdx) {
                            final active = dotIdx == currentIdx;
                            return Container(
                              width: active ? 5.5 : 4.5,
                              height: active ? 5.5 : 4.5,
                              margin: EdgeInsets.only(
                                right: dotIdx < images.length - 1 ? 3 : 0,
                              ),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: active
                                    ? const Color(0xFF374151)
                                    : const Color(0xFFCBD5E1),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 6,
                bottom: 6,
                child: _VegNonVegBadge(isVeg: widget.isVeg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
