import 'package:cartify/data/repositories/category_product_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_listing_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/screens/category_listing/widgets/category_listing_skeleton.dart';
import 'package:cartify/features/shop/screens/category_listing/widgets/category_product_card.dart';
import 'package:cartify/features/shop/screens/category_listing/widgets/filters_sort_bottom_sheet.dart';
import 'package:cartify/features/shop/screens/category_listing/widgets/shop_by_brands_strip.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:cartify/features/shop/screens/home/widgets/location_picker_sheet.dart';
import 'package:cartify/features/shop/screens/home/widgets/search_overlay_sheet.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Production Category Product Listing Screen featuring:
/// - 2-line Top App Bar with delivery location selector, Search & Share actions
/// - Left Sub-Category vertical rail (~74dp) with active green edge indicator
/// - Sticky Horizontal Filter Chips bar (`Filters`, `Sort`, `Quantity`, `Brand`)
/// - 2-column Blinkit-style product grid with inline `Shop by brands` strip
///   inserted cleanly after the first 2 rows (4 products)
/// - Shimmer loading, empty state, error retry, and infinite scroll pagination.
class CategoryProductListingScreen extends StatefulWidget {
  const CategoryProductListingScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.repository,
    this.autoInitLocation = true,
  });

  final String categoryId;
  final String categoryName;
  final CategoryProductRepository? repository;
  final bool autoInitLocation;

  @override
  State<CategoryProductListingScreen> createState() =>
      _CategoryProductListingScreenState();
}

class _CategoryProductListingScreenState
    extends State<CategoryProductListingScreen> {
  static const Color _green = Color(0xFF0C831F);
  static const Color _lightGreenBg = Color(0xFFEDF8F0);
  static const Color _titleColor = Color(0xFF111827);

  late final String _controllerTag;
  late final CategoryListingController _controller;
  final ScrollController _gridScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controllerTag =
        'cat_listing_${widget.categoryId}_${DateTime.now().microsecondsSinceEpoch}';
    _controller = Get.put(
      CategoryListingController(repository: widget.repository),
      tag: _controllerTag,
    );
    _controller.loadCategory(
      categoryId: widget.categoryId,
      categoryName: widget.categoryName,
    );
    _gridScrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_gridScrollController.hasClients) return;
    final maxExtent = _gridScrollController.position.maxScrollExtent;
    if (_gridScrollController.offset >= maxExtent - 260) {
      _controller.loadNextPage();
    }
  }

  @override
  void dispose() {
    _gridScrollController.removeListener(_onScroll);
    _gridScrollController.dispose();
    if (Get.isRegistered<CategoryListingController>(tag: _controllerTag)) {
      Get.delete<CategoryListingController>(tag: _controllerTag);
    }
    super.dispose();
  }

  Future<void> _openFilterModal(FilterCategoryTab initialTab) async {
    final result = await FiltersSortBottomSheet.show(
      context,
      initialState: _controller.filterState.value,
      metadata: _controller.filtersMetadata.value,
      initialTab: initialTab,
    );
    if (result != null) {
      await _controller.applyFilters(result);
    }
  }

  void _handleShare() {
    final cleanName = widget.categoryName.replaceAll('\n', ' ').trim();
    Clipboard.setData(
      ClipboardData(
        text: 'Shop $cleanName on OjiKart — express doorstep delivery!',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Link for $cleanName copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locationController = Get.isRegistered<LocationController>()
        ? LocationController.instance
        : Get.put(LocationController(autoInitialize: widget.autoInitLocation));
    final cleanTitle = widget.categoryName.replaceAll('\n', ' ').trim();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // A. Top App Bar
            _buildTopAppBar(context, cleanTitle, locationController),

            // B. Split Body: Left Sub-Category Rail + Right Filter/Grid Pane
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLeftSubCategoryRail(),
                  Expanded(
                    child: Column(
                      children: [
                        _buildHorizontalFilterChips(),
                        Expanded(child: _buildRightProductPane()),
                      ],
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

  Widget _buildTopAppBar(
    BuildContext context,
    String title,
    LocationController locationController,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 8, 12, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('category_listing_back_btn'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 22,
              color: _titleColor,
            ),
            splashRadius: 20,
          ),
          Expanded(
            child: GestureDetector(
              key: const Key('category_listing_location_btn'),
              behavior: HitTestBehavior.opaque,
              onTap: () => LocationPickerSheet.show(context, locationController),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: _titleColor,
                      letterSpacing: -0.25,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Obx(() {
                    final cfg = AppConfigController.orRegister.config.value;
                    final address = locationController.currentAddress.value;
                    final displayAddress =
                        (address == cfg.fetchingLocationText || address.isEmpty)
                            ? cfg.selectDeliveryAreaLabel
                            : address;
                    return Row(
                      children: [
                        Text(
                          cfg.deliveringToLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _green,
                            height: 1.2,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ' : $displayAddress',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF374151),
                              height: 1.2,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 16,
                          color: Color(0xFF374151),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _TopCircleIconButton(
            key: const Key('category_listing_search_btn'),
            icon: Icons.search_rounded,
            onTap: () => SearchOverlaySheet.show(
              context,
              onProductTap: (product) => ProductPreviewPopup.show(
                context,
                product: product,
              ),
              onCategoryTap: (cat) => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => CategoryProductListingScreen(
                    categoryId: cat.id,
                    categoryName: cat.name,
                    repository: widget.repository,
                    autoInitLocation: widget.autoInitLocation,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _TopCircleIconButton(
            key: const Key('category_listing_share_btn'),
            icon: Icons.ios_share_rounded,
            onTap: _handleShare,
          ),
        ],
      ),
    );
  }

  Widget _buildLeftSubCategoryRail() {
    return Container(
      width: 74,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFECEEF2), width: 1),
        ),
      ),
      child: Obx(() {
        final subs = _controller.subCategories;
        final activeId = _controller.selectedSubCategoryId.value;

        return ListView.builder(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: subs.length,
          itemBuilder: (_, idx) {
            final sub = subs[idx];
            final selected = sub.id == activeId;

            return GestureDetector(
              key: Key('subcat_rail_${sub.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _controller.selectSubCategory(sub.id),
              child: Container(
                color: selected ? const Color(0xFFF7FCF8) : Colors.white,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF3F4F6),
                              border: selected
                                  ? Border.all(
                                      color: _green.withValues(alpha: 0.35),
                                      width: 1.2,
                                    )
                                  : null,
                            ),
                            child: ClipOval(
                              child: ShowcaseCachedImage(
                                imageUrl: sub.imageUrl,
                                fallbackIcon: sub.fallbackIcon,
                                fit: BoxFit.cover,
                                memCacheWidth: 160,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sub.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? _titleColor
                                  : const Color(0xFF4B5563),
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Positioned(
                        right: 0,
                        top: 8,
                        bottom: 8,
                        child: Container(
                          width: 3.5,
                          decoration: const BoxDecoration(
                            color: _green,
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildHorizontalFilterChips() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: Obx(() {
        final cfg = AppConfigController.orRegister.config.value;
        final state = _controller.filterState.value;
        final totalActive = state.activeFilterCount;
        final sortActive = state.sortBy != SortOption.relevance;
        final qtyCount = state.quantities.length;
        final brandCount = state.brands.length;
        final priceCount = state.priceRanges.length;

        return ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          children: [
            _QuickFilterChip(
              key: const Key('quick_chip_filters'),
              leadingIcon: Icons.tune_rounded,
              label: cfg.filtersTitle,
              badgeCount: totalActive,
              isActive: totalActive > 0,
              onTap: () => _openFilterModal(FilterCategoryTab.sortBy),
            ),
            const SizedBox(width: 8),
            _QuickFilterChip(
              key: const Key('quick_chip_sort'),
              label: cfg.sortLabel,
              isActive: sortActive,
              onTap: () => _openFilterModal(FilterCategoryTab.sortBy),
            ),
            const SizedBox(width: 8),
            _QuickFilterChip(
              key: const Key('quick_chip_quantity'),
              label: cfg.quantityLabel,
              badgeCount: qtyCount,
              isActive: qtyCount > 0,
              onTap: () => _openFilterModal(FilterCategoryTab.quantity),
            ),
            const SizedBox(width: 8),
            _QuickFilterChip(
              key: const Key('quick_chip_brand'),
              label: cfg.brandLabel,
              badgeCount: brandCount,
              isActive: brandCount > 0,
              onTap: () => _openFilterModal(FilterCategoryTab.brand),
            ),
            const SizedBox(width: 8),
            _QuickFilterChip(
              key: const Key('quick_chip_price'),
              label: cfg.priceLabel,
              badgeCount: priceCount,
              isActive: priceCount > 0,
              onTap: () => _openFilterModal(FilterCategoryTab.price),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildRightProductPane() {
    return Obx(() {
      if (_controller.isInitialLoading.value) {
        return const CategoryListingSkeleton();
      }

      if (_controller.hasError.value) {
        return _buildErrorState();
      }

      final items = _controller.products;
      if (items.isEmpty) {
        return _buildEmptyState();
      }

      final firstBatch = items.length > 4 ? items.sublist(0, 4) : items;
      final remainingBatch =
          items.length > 4 ? items.sublist(4) : const <CategoryProductItem>[];
      final brands = _controller.shopByBrands;
      final selectedBrands = _controller.filterState.value.brands;

      return CustomScrollView(
        key: const Key('category_products_scroll'),
        controller: _gridScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // First 2 rows (up to 4 products)
          _buildProductRowsSliver(firstBatch),

          // Inline "Shop by brands" Strip after 2nd row
          if (brands.isNotEmpty)
            SliverToBoxAdapter(
              child: ShopByBrandsStrip(
                brands: brands,
                selectedBrands: selectedBrands,
                onBrandTap: (brand) =>
                    _controller.toggleBrandQuickFilter(brand.name),
              ),
            ),

          // Remaining product rows below "Shop by brands"
          if (remainingBatch.isNotEmpty) _buildProductRowsSliver(remainingBatch),

          // Pagination loader footer
          if (_controller.isLoadingMore.value)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: _green,
                    ),
                  ),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      );
    });
  }

  SliverPadding _buildProductRowsSliver(List<CategoryProductItem> items) {
    final rowCount = (items.length / 2).ceil();
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      sliver: SliverList.builder(
        itemCount: rowCount,
        itemBuilder: (_, rowIdx) {
          final firstIdx = rowIdx * 2;
          final secondIdx = firstIdx + 1;

          return Padding(
            padding: EdgeInsets.only(bottom: rowIdx < rowCount - 1 ? 16 : 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CategoryProductCard(product: items[firstIdx]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: secondIdx < items.length
                      ? CategoryProductCard(product: items[secondIdx])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final cfg = AppConfigController.orRegister.config.value;
    return Center(
      key: const Key('category_empty_state'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: _lightGreenBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.filter_alt_off_outlined,
                color: _green,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              cfg.emptyCategoryTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: _titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cfg.emptyCategorySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('category_empty_clear_btn'),
              onPressed: _controller.clearAllFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                cfg.clearFiltersLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    final cfg = AppConfigController.orRegister.config.value;
    return Center(
      key: const Key('category_error_state'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFFEF4444),
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              cfg.errorGenericTitle,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: _titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cfg.errorGenericSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('category_error_retry_btn'),
              onPressed: _controller.retry,
              style: OutlinedButton.styleFrom(
                foregroundColor: _green,
                side: const BorderSide(color: _green),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                cfg.retryLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopCircleIconButton extends StatelessWidget {
  const _TopCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 4,
              offset: Offset(0, 1.5),
            ),
          ],
        ),
        child: Center(
          child: Icon(icon, size: 19, color: const Color(0xFF111827)),
        ),
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    super.key,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.badgeCount = 0,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final int badgeCount;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF0C831F);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEDF8F0) : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isActive ? green : const Color(0xFFE5E7EB),
            width: isActive ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 14,
                color: isActive ? green : const Color(0xFF111827),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? green : const Color(0xFF1F2937),
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 17,
              color: isActive ? green : const Color(0xFF1F2937),
            ),
          ],
        ),
      ),
    );
  }
}
