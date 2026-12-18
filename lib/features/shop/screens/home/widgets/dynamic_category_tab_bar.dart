import 'dart:ui' show lerpDouble;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:flutter/material.dart';

/// Top horizontal scrollable category icon tab bar with:
/// - Smooth [BouncingScrollPhysics] + right-edge fade mask
/// - Monochrome vector icons (or backend `iconUrl`) + single-line labels
/// - Smooth collapse into compact text-only sticky mode (`compactProgress` 0→1)
/// - Active soft white radial glow + animated sliding bottom pill indicator
/// - 0.8dp translucent white divider spanning full width
class DynamicCategoryTabBar extends StatefulWidget {
  const DynamicCategoryTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.height = 68.0,
    this.compactProgress = 0.0,
  });

  final List<HeaderTabModel> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final double height;
  final double compactProgress;

  @override
  State<DynamicCategoryTabBar> createState() => _DynamicCategoryTabBarState();
}

class _DynamicCategoryTabBarState extends State<DynamicCategoryTabBar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant DynamicCategoryTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _scrollTabIntoView(widget.selectedIndex);
    }
  }

  List<HeaderTabModel>? _cachedTabs;
  TextScaler? _cachedScaler;
  TextDirection? _cachedDirection;
  String? _cachedFontFamily;
  List<double> _expandedWidths = const [];
  List<double> _compactWidths = const [];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _ensureWidthCache(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final fontFamily = Theme.of(context).textTheme.bodyMedium?.fontFamily;

    final tabsUnchanged = _cachedTabs != null &&
        _cachedTabs!.length == widget.tabs.length &&
        identical(_cachedTabs, widget.tabs);
    if (tabsUnchanged &&
        _cachedScaler == scaler &&
        _cachedDirection == direction &&
        _cachedFontFamily == fontFamily) {
      return;
    }

    _cachedTabs = widget.tabs;
    _cachedScaler = scaler;
    _cachedDirection = direction;
    _cachedFontFamily = fontFamily;

    double measure(HeaderTabModel tab, double fontSize) {
      final painter = TextPainter(
        text: TextSpan(
          text: tab.title,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        maxLines: 1,
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      return (painter.width + 26.0).clamp(64.0, 154.0);
    }

    _expandedWidths = [for (final tab in widget.tabs) measure(tab, 12.5)];
    _compactWidths = [for (final tab in widget.tabs) measure(tab, 13.8)];
  }

  List<double> _currentWidths(BuildContext context) {
    _ensureWidthCache(context);
    final t = widget.compactProgress.clamp(0.0, 1.0);
    return [
      for (var i = 0; i < _expandedWidths.length; i++)
        lerpDouble(_expandedWidths[i], _compactWidths[i], t) ??
            _expandedWidths[i],
    ];
  }

  void _scrollTabIntoView(int index) {
    if (!mounted || !_scrollController.hasClients || widget.tabs.isEmpty) {
      return;
    }
    final widths = _currentWidths(context);
    final clampedIdx = index.clamp(0, widths.length - 1);
    var offsetLeft = 10.0;
    for (var i = 0; i < clampedIdx; i++) {
      offsetLeft += widths[i] + 1.0;
    }
    final viewportWidth = _scrollController.position.viewportDimension;
    final target = (offsetLeft + widths[clampedIdx] / 2 - viewportWidth / 2)
        .clamp(0.0, _scrollController.position.maxScrollExtent);

    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) {
      return const SizedBox.shrink();
    }

    final t = widget.compactProgress.clamp(0.0, 1.0);
    final effectiveHeight = lerpDouble(widget.height, 44.0, t) ?? widget.height;
    final dividerOpacity = ((t - 0.35) / 0.65).clamp(0.0, 1.0);

    final safeIndex = widget.selectedIndex.clamp(0, widget.tabs.length - 1);
    final widths = _currentWidths(context);

    const double leadingPad = 10.0;
    const double trailingPad = 24.0;
    var activeLeft = leadingPad;
    for (var i = 0; i < safeIndex; i++) {
      activeLeft += widths[i];
      if (i < widget.tabs.length - 1) {
        activeLeft += 1.0; // account for subtle vertical separator width
      }
    }
    final activeWidth = widths[safeIndex];
    final indicatorWidth = (activeWidth - 12.0).clamp(36.0, 136.0);
    final indicatorLeft = activeLeft + (activeWidth - indicatorWidth) / 2;

    return SizedBox(
      key: const Key('dynamic_category_tab_bar'),
      height: effectiveHeight,
      child: Stack(
        children: [
          // Full-width 0.8dp translucent white bottom divider
          Positioned(
            left: 0,
            right: 0,
            bottom: 1.2,
            height: 0.8,
            child: ColoredBox(
              key: const Key('dynamic_tab_bar_divider'),
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          // Scrollable tabs with right-edge fade indicating more tabs
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0.0, 0.90, 1.0],
              colors: [
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: SingleChildScrollView(
              key: const Key('dynamic_tab_bar_scroll'),
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: SizedBox(
                height: effectiveHeight,
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(width: leadingPad),
                        for (var i = 0; i < widget.tabs.length; i++) ...[
                          _CategoryTabItem(
                            tab: widget.tabs[i],
                            width: widths[i],
                            isSelected: i == safeIndex,
                            compactProgress: t,
                            onTap: () => widget.onTabSelected(i),
                          ),
                          if (i < widget.tabs.length - 1)
                            Center(
                              child: Container(
                                width: 1.0,
                                height: 14.0,
                                color: Colors.white.withValues(
                                  alpha: 0.22 * dividerOpacity,
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(width: trailingPad),
                      ],
                    ),
                    // Smoothly sliding active white rounded underline indicator
                    AnimatedPositioned(
                      key: const Key('dynamic_tab_bar_indicator'),
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      left: indicatorLeft,
                      bottom: 0,
                      width: indicatorWidth,
                      height: 3.5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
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
    );
  }
}

class _CategoryTabItem extends StatelessWidget {
  const _CategoryTabItem({
    required this.tab,
    required this.width,
    required this.isSelected,
    required this.compactProgress,
    required this.onTap,
  });

  final HeaderTabModel tab;
  final double width;
  final bool isSelected;
  final double compactProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? Colors.white : Colors.white.withValues(alpha: 0.72);
    final iconOpacity = (1.0 - compactProgress * 1.8).clamp(0.0, 1.0);
    final iconAreaHeight =
        lerpDouble(30.0, 0.0, (compactProgress * 1.4).clamp(0.0, 1.0)) ?? 0.0;
    final topPad = lerpDouble(6.0, 4.0, compactProgress) ?? 6.0;
    final bottomPad = lerpDouble(9.0, 7.0, compactProgress) ?? 9.0;
    final fontSize = lerpDouble(12.5, 13.8, compactProgress) ?? 12.5;

    return GestureDetector(
      key: Key('header_tab_${tab.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft white radial glow behind active tab
            if (isSelected)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: Key('header_tab_glow_${tab.id}'),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, 0.75),
                        radius: 0.85,
                        colors: [
                          Colors.white.withValues(alpha: 0.24),
                          Colors.white.withValues(alpha: 0.08),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(6, topPad, 6, bottomPad),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconAreaHeight > 0.5)
                    SizedBox(
                      height: iconAreaHeight,
                      child: ClipRect(
                        child: Opacity(
                          opacity: iconOpacity,
                          child: OverflowBox(
                            maxHeight: 30,
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: _TabIcon(
                                iconKey: tab.iconKey,
                                iconUrl: tab.iconUrl,
                                color: color,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Text(
                    tab.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontSize: fontSize,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: -0.1,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({
    required this.iconKey,
    required this.color,
    this.iconUrl,
  });

  final String iconKey;
  final String? iconUrl;
  final Color color;

  IconData _resolveVectorIcon() {
    switch (iconKey.toLowerCase()) {
      case 'fruits_veg':
      case 'fruits':
      case 'vegetables':
        return Icons.eco_rounded;
      case 'dairy':
      case 'dairy_eggs':
        return Icons.local_drink_rounded;
      case 'bakery':
        return Icons.bakery_dining_rounded;
      case 'pantry':
        return Icons.shopping_basket_rounded;
      case 'beverages':
      case 'drinks':
        return Icons.local_cafe_rounded;
      case 'snacks':
      case 'snacks_nuts':
        return Icons.fastfood_rounded;
      case 'spices':
        return Icons.spa_rounded;
      case 'household':
        return Icons.cleaning_services_rounded;
      case 'offers':
        return Icons.local_offer_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (iconUrl != null && iconUrl!.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: iconUrl!,
        width: 25,
        height: 25,
        color: color,
        fit: BoxFit.contain,
        errorWidget: (_, _, _) => Icon(
          _resolveVectorIcon(),
          size: 25,
          color: color,
        ),
      );
    }

    if (iconKey == 'all_grid') {
      return _FourDotsGridIcon(color: color, size: 24);
    }

    return Icon(
      _resolveVectorIcon(),
      size: 25,
      color: color,
    );
  }
}

/// Crisp 2x2 four-dots grid icon matching the reference "All" tab icon.
class _FourDotsGridIcon extends StatelessWidget {
  const _FourDotsGridIcon({
    required this.color,
    this.size = 24,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dotSize = size * 0.34;
    final gap = size * 0.16;
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(dotSize),
                SizedBox(width: gap),
                _dot(dotSize),
              ],
            ),
            SizedBox(height: gap),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(dotSize),
                SizedBox(width: gap),
                _dot(dotSize),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(double d) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      );
}
