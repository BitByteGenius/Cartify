import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Descriptor for a single product tile in [ProductMarqueeWall].
class MarqueeProductTileData {
  const MarqueeProductTileData({
    required this.label,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.accentColor,
  });

  final String label;
  final String imageUrl;
  final IconData fallbackIcon;
  final Color accentColor;
}

/// 4-row infinite 60fps animated product wall inspired by quick-commerce onboarding.
///
/// Uses four independent [AnimationController] tickers driving GPU-composited
/// [Transform.translate] offsets inside [RepaintBoundary] wrappers so motion stays
/// silky-smooth without jank, jump, or touch interference.
class ProductMarqueeWall extends StatefulWidget {
  const ProductMarqueeWall({
    super.key,
    this.tileSize = 88.0,
    this.horizontalGap = 12.0,
    this.verticalGap = 12.0,
  });

  final double tileSize;
  final double horizontalGap;
  final double verticalGap;

  static const Color tileBackground = Color(0xFFF2F8F9);

  static const List<List<MarqueeProductTileData>> _rowCatalog = [
    // Row 1: Fresh Produce & Daily Staples
    [
      MarqueeProductTileData(
        label: 'Fresh Bananas',
        imageUrl:
            'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.eco_rounded,
        accentColor: Color(0xFFEAB308),
      ),
      MarqueeProductTileData(
        label: 'Baby Care',
        imageUrl:
            'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.child_care_rounded,
        accentColor: Color(0xFF06B6D4),
      ),
      MarqueeProductTileData(
        label: 'Toor Dal',
        imageUrl:
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.rice_bowl_rounded,
        accentColor: Color(0xFF16A34A),
      ),
      MarqueeProductTileData(
        label: 'Red Apples',
        imageUrl:
            'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.apple_rounded,
        accentColor: Color(0xFFDC2626),
      ),
      MarqueeProductTileData(
        label: 'Farm Eggs',
        imageUrl:
            'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.egg_rounded,
        accentColor: Color(0xFFD97706),
      ),
      MarqueeProductTileData(
        label: 'Fresh Milk',
        imageUrl:
            'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.local_drink_rounded,
        accentColor: Color(0xFF2563EB),
      ),
    ],
    // Row 2: Pantry, Ice Cream & Oils
    [
      MarqueeProductTileData(
        label: 'Basmati Rice',
        imageUrl:
            'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.grain_rounded,
        accentColor: Color(0xFFEA580C),
      ),
      MarqueeProductTileData(
        label: 'Berry Treats',
        imageUrl:
            'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.favorite_rounded,
        accentColor: Color(0xFFE11D48),
      ),
      MarqueeProductTileData(
        label: 'Vanilla Tub',
        imageUrl:
            'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.icecream_rounded,
        accentColor: Color(0xFF0284C7),
      ),
      MarqueeProductTileData(
        label: 'Cooking Oil',
        imageUrl:
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.water_drop_rounded,
        accentColor: Color(0xFFCA8A04),
      ),
      MarqueeProductTileData(
        label: 'Artisan Bread',
        imageUrl:
            'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.bakery_dining_rounded,
        accentColor: Color(0xFFB45309),
      ),
      MarqueeProductTileData(
        label: 'Mixed Nuts',
        imageUrl:
            'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.spa_rounded,
        accentColor: Color(0xFF92400E),
      ),
    ],
    // Row 3: Greens, Coffee & Kitchenware
    [
      MarqueeProductTileData(
        label: 'Broccoli',
        imageUrl:
            'https://images.unsplash.com/photo-1584270354949-c26b0d5b4a0c?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.park_rounded,
        accentColor: Color(0xFF15803D),
      ),
      MarqueeProductTileData(
        label: 'Classic Coffee',
        imageUrl:
            'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.coffee_rounded,
        accentColor: Color(0xFF78350F),
      ),
      MarqueeProductTileData(
        label: 'Kitchen Tools',
        imageUrl:
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.kitchen_rounded,
        accentColor: Color(0xFFD97706),
      ),
      MarqueeProductTileData(
        label: 'Avocados',
        imageUrl:
            'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.eco_outlined,
        accentColor: Color(0xFF166534),
      ),
      MarqueeProductTileData(
        label: 'Tomatoes',
        imageUrl:
            'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.local_florist_rounded,
        accentColor: Color(0xFFDC2626),
      ),
      MarqueeProductTileData(
        label: 'Spices',
        imageUrl:
            'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.soup_kitchen_rounded,
        accentColor: Color(0xFFC2410C),
      ),
    ],
    // Row 4: Beverages, Snacks & Breakfast
    [
      MarqueeProductTileData(
        label: 'Green Tea',
        imageUrl:
            'https://images.unsplash.com/photo-1564890369478-c89ca6d9cde9?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.emoji_food_beverage_rounded,
        accentColor: Color(0xFF059669),
      ),
      MarqueeProductTileData(
        label: 'Chilled Soda',
        imageUrl:
            'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.local_bar_rounded,
        accentColor: Color(0xFFE11D48),
      ),
      MarqueeProductTileData(
        label: 'Cookies',
        imageUrl:
            'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.cookie_rounded,
        accentColor: Color(0xFFB45309),
      ),
      MarqueeProductTileData(
        label: 'Corn Flakes',
        imageUrl:
            'https://images.unsplash.com/photo-1521483451569-e33803c0330c?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.breakfast_dining_rounded,
        accentColor: Color(0xFFDC2626),
      ),
      MarqueeProductTileData(
        label: 'Crisp Chips',
        imageUrl:
            'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.fastfood_rounded,
        accentColor: Color(0xFFEA580C),
      ),
      MarqueeProductTileData(
        label: 'Orange Juice',
        imageUrl:
            'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=240&q=80&auto=format&fit=crop',
        fallbackIcon: Icons.local_cafe_rounded,
        accentColor: Color(0xFFF59E0B),
      ),
    ],
  ];

  @override
  State<ProductMarqueeWall> createState() => _ProductMarqueeWallState();
}

class _ProductMarqueeWallState extends State<ProductMarqueeWall>
    with TickerProviderStateMixin {
  static const List<Duration> _rowDurations = [
    Duration(seconds: 24),
    Duration(seconds: 28),
    Duration(seconds: 22),
    Duration(seconds: 30),
  ];

  static const List<bool> _rowReverseDirections = [
    false,
    true,
    false,
    true,
  ];

  static const List<double> _rowInitialPhases = [
    0.04,
    0.36,
    0.61,
    0.18,
  ];

  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      ProductMarqueeWall._rowCatalog.length,
      (index) => AnimationController(
        vsync: this,
        duration: _rowDurations[index],
      )..repeat(),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 4 infinitely scrolling product rows anchored at bottom so
              // collapsing the marquee height when the keyboard opens clips cleanly
              // without triggering RenderFlex overflow.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var rowIdx = 0;
                        rowIdx < ProductMarqueeWall._rowCatalog.length;
                        rowIdx++) ...[
                      if (rowIdx > 0) SizedBox(height: widget.verticalGap),
                      _InfiniteMarqueeRow(
                        key: Key('marquee_row_$rowIdx'),
                        items: ProductMarqueeWall._rowCatalog[rowIdx],
                        controller: _controllers[rowIdx],
                        reverse: _rowReverseDirections[rowIdx],
                        initialPhase: _rowInitialPhases[rowIdx],
                        tileSize: widget.tileSize,
                        gap: widget.horizontalGap,
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              // Subtle top soft white edge behind status bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 36,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.72),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // Smooth bottom white gradient fade melting 4th row into login card
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 118,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.56, 1.0],
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.85),
                        Colors.white,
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
}

class _InfiniteMarqueeRow extends StatelessWidget {
  const _InfiniteMarqueeRow({
    super.key,
    required this.items,
    required this.controller,
    required this.reverse,
    required this.initialPhase,
    required this.tileSize,
    required this.gap,
  });

  final List<MarqueeProductTileData> items;
  final AnimationController controller;
  final bool reverse;
  final double initialPhase;
  final double tileSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    // Repeat base items twice per cycle (~12 tiles = 1200dp) so one seamless
    // cycle exceeds any mobile/tablet viewport width, then render 2 cycles side-by-side.
    final cycleItems = [...items, ...items];
    final singleCycleWidth = cycleItems.length * (tileSize + gap);

    final staticStrip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in [...cycleItems, ...cycleItems])
          Padding(
            padding: EdgeInsets.only(right: gap),
            child: _MarqueeProductTile(
              item: item,
              size: tileSize,
            ),
          ),
      ],
    );

    return RepaintBoundary(
      child: SizedBox(
        height: tileSize,
        width: double.infinity,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            minHeight: tileSize,
            maxHeight: tileSize,
            child: AnimatedBuilder(
              animation: controller,
              child: staticStrip,
              builder: (context, child) {
                final progress = (controller.value + initialPhase) % 1.0;
                final dx = reverse
                    ? -singleCycleWidth + (progress * singleCycleWidth)
                    : -(progress * singleCycleWidth);
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MarqueeProductTile extends StatelessWidget {
  const _MarqueeProductTile({
    required this.item,
    required this.size,
  });

  final MarqueeProductTileData item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ProductMarqueeWall.tileBackground,
        borderRadius: BorderRadius.circular(19),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: CachedNetworkImage(
          imageUrl: item.imageUrl,
          fit: BoxFit.cover,
          memCacheWidth: 200,
          placeholder: (context, url) => _TileFallbackIcon(item: item),
          errorWidget: (context, url, error) => _TileFallbackIcon(item: item),
        ),
      ),
    );
  }
}

class _TileFallbackIcon extends StatelessWidget {
  const _TileFallbackIcon({required this.item});

  final MarqueeProductTileData item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: item.accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          item.fallbackIcon,
          color: item.accentColor,
          size: 32,
        ),
      ),
    );
  }
}
