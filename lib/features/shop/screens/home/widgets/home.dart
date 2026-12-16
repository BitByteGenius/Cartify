import 'dart:ui' show lerpDouble;
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/home/widgets/bestsellers_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/category_tab_feed_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/dynamic_category_tab_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_appbar.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:cartify/features/shop/screens/home/widgets/ojikart_promo_header_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/pastel_stores_grid_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/popular_cuisines_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/promo_slider.dart';
import 'package:cartify/features/shop/screens/home/widgets/rotating_search_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/search_overlay_sheet.dart';
import 'package:cartify/features/shop/screens/home/widgets/standard_category_grid_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/trending_dishes_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.autoInitLocation = true});

  final bool autoInitLocation;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _backToTopThreshold = 680.0;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _topOverscroll = ValueNotifier<double>(0.0);
  final ValueNotifier<bool> _showBackToTop = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScrollOffset);
  }

  void _handleScrollOffset() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final next = offset < 0 ? (-offset).clamp(0.0, 420.0) : 0.0;
    if ((next - _topOverscroll.value).abs() > 0.5) {
      _topOverscroll.value = next;
    }
    final shouldShowBackToTop = offset >= _backToTopThreshold;
    if (_showBackToTop.value != shouldShowBackToTop) {
      _showBackToTop.value = shouldShowBackToTop;
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScrollOffset);
    _scrollController.dispose();
    _topOverscroll.dispose();
    _showBackToTop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProductController>()) {
      Get.put(ProductController());
    }
    if (!Get.isRegistered<CategoryController>()) {
      Get.put(CategoryController());
    }
    if (!Get.isRegistered<HomePromoController>()) {
      Get.put(HomePromoController());
    }
    final promoController = HomePromoController.instance;
    final topSafeInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // Edge-to-edge status bar & dynamic pull-down overscroll backdrop
            // matching the crimson/magenta promo header gradient start
            ValueListenableBuilder<double>(
              valueListenable: _topOverscroll,
              builder: (_, overscroll, _) => Obx(() {
                final headerColor =
                    promoController.heroConfig.value.containerGradientStart;
                return Positioned(
                  key: const Key('home_overscroll_backdrop'),
                  top: 0,
                  left: 0,
                  right: 0,
                  height: topSafeInset + 36.0 + overscroll,
                  child: ColoredBox(color: headerColor),
                );
              }),
            ),
            Positioned.fill(
              top: topSafeInset,
              child: CustomScrollView(
                key: const Key('home_scroll_view'),
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // Top Header (Location + Bell) & Rotating Search Bar
                  SliverToBoxAdapter(
                    child: Obx(() {
                      final hero = promoController.heroConfig.value;
                      return Container(
                        key: const Key('home_top_header_container'),
                        color: hero.containerGradientStart,
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            THomeAppBar(
                              autoInitLocation: widget.autoInitLocation,
                              includeTopSafeArea: false,
                              accentColor: hero.highlightColor,
                              badgeBorderColor: hero.containerGradientStart,
                            ),
                            const SizedBox(height: 10),
                            TRotatingSearchBar(
                            onTap: () => SearchOverlaySheet.show(
                              context,
                              onProductTap: (product) =>
                                  ProductPreviewPopup.show(
                                context,
                                product: product,
                              ),
                              onCategoryTap: (category) => Get.to(
                                () => CategoryProductListingScreen(
                                  categoryId: category.id,
                                  categoryName: category.name,
                                ),
                              ),
                            ),
                            onVoiceTap: () => SearchOverlaySheet.show(
                              context,
                              startVoiceImmediately: true,
                              onProductTap: (product) =>
                                  ProductPreviewPopup.show(
                                context,
                                product: product,
                              ),
                              onCategoryTap: (category) => Get.to(
                                () => CategoryProductListingScreen(
                                  categoryId: category.id,
                                  categoryName: category.name,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                    }),
                  ),

                  // Sticky / Pinned Category Icon Tab Bar (`All | Fruits & Vegetables | Dairy & Eggs ...`)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyCategoryTabBarDelegate(promoController),
                  ),

                  // OjiKart "Welcome, foodie!" Hero & Bento Promo Grid
                  // Seamlessly continues the #D11157 -> #C60E50 gradient below the sticky tab bar
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: OjiKartPromoHeaderSection(includeTabBar: false),
                    ),
                  ),

                  // Dynamic Category Tab Filtered Feed (visible when non-All tab is active)
                  const SliverToBoxAdapter(
                    child: CategoryTabFeedSection(),
                  ),

                  // Full-bleed smooth Promo Banner Carousel
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: TPromoSlider(),
                      ),
                    ),
                  ),

                  // 1. Bestsellers (3-Column 2x2 Collage Grid)
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: BestsellersSection(),
                    ),
                  ),

                  // 4. Sticky / Pinned Popular Cuisines (sticks just below the sticky Category Tab Bar)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyPopularCuisinesDelegate(),
                  ),

                  // 5. Trending dishes near you (Horizontal Product Carousel)
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: TrendingDishesSection(),
                    ),
                  ),

                  // 2. Standard 4-Column Category Grids
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: StandardCategoryGridSection(
                        title: 'Grocery & Kitchen',
                        items: HomeShowcaseData.groceryKitchenItems,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: StandardCategoryGridSection(
                        title: 'Snacks & Drinks',
                        items: HomeShowcaseData.snacksDrinksItems,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: StandardCategoryGridSection(
                        title: 'Beauty & Personal Care',
                        items: HomeShowcaseData.beautyPersonalCareItems,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: StandardCategoryGridSection(
                        title: 'Household Essentials',
                        items: HomeShowcaseData.householdEssentialsItems,
                      ),
                    ),
                  ),

                  // 3. Pastel Portrait Store Cards
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: PastelStoresGridSection(
                        title: 'Stores in spotlight',
                        items: HomeShowcaseData.storesInSpotlight,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: PastelStoresGridSection(
                        title: 'Picks for your lifestyle',
                        items: HomeShowcaseData.lifestylePicks,
                      ),
                    ),
                  ),

                  // // 4. Popular Cuisines (Horizontal Plate Carousel)
                  // const SliverToBoxAdapter(
                  //   child: ColoredBox(
                  //     color: Colors.white,
                  //     child: PopularCuisinesSection(),
                  //   ),
                  // ),

                  // // 5. Trending dishes near you (Horizontal Product Carousel)
                  // const SliverToBoxAdapter(
                  //   child: ColoredBox(
                  //     color: Colors.white,
                  //     child: TrendingDishesSection(),
                  //   ),
                  // ),

                  // Bottom breathing space above navigation bar
                  const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Colors.white,
                      child: SizedBox(height: 24),
                    ),
                  ),
                ],
              ),
            ),

            // 6. Floating "Back to top" pill button when scrolled down
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: ValueListenableBuilder<bool>(
                valueListenable: _showBackToTop,
                builder: (_, visible, _) => IgnorePointer(
                  ignoring: !visible,
                  child: AnimatedSlide(
                    offset: visible ? Offset.zero : const Offset(0, 0.35),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: visible ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: Center(
                        child: _BackToTopPill(onTap: _scrollToTop),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackToTopPill extends StatelessWidget {
  const _BackToTopPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('home_back_to_top_pill'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.4),
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_upward_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'Back to top',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickyCategoryTabBarDelegate extends SliverPersistentHeaderDelegate {
  _StickyCategoryTabBarDelegate(this.promoController);

  final HomePromoController promoController;

  @override
  double get maxExtent => 72.0;

  @override
  double get minExtent => 46.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final compactProgress =
        (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final isPinned = overlapsContent || shrinkOffset > 0;

    return Obx(() {
      final hero = promoController.heroConfig.value;
      final tabs = promoController.tabs.toList();
      final selectedIndex = promoController.selectedTabIndex.value;

      return Container(
        key: const Key('sticky_category_tab_bar_header'),
        decoration: BoxDecoration(
          color: hero.containerGradientStart,
          boxShadow: [
            if (isPinned)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14 * compactProgress),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        padding: EdgeInsets.only(
          top: lerpDouble(4.0, 2.0, compactProgress) ?? 4.0,
        ),
        child: DynamicCategoryTabBar(
          tabs: tabs,
          selectedIndex: selectedIndex,
          compactProgress: compactProgress,
          onTabSelected: promoController.selectTab,
        ),
      );
    });
  }

  @override
  bool shouldRebuild(covariant _StickyCategoryTabBarDelegate oldDelegate) =>
      oldDelegate.promoController != promoController;
}

class _StickyPopularCuisinesDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get maxExtent => 158.0;

  @override
  double get minExtent => 108.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final compactProgress =
        (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final isPinned = overlapsContent || shrinkOffset > 0;
    final topPad = lerpDouble(12.0, 8.0, compactProgress) ?? 12.0;
    final bottomPad = lerpDouble(6.0, 4.0, compactProgress) ?? 6.0;

    return SizedBox.expand(
      child: Container(
        key: const Key('sticky_popular_cuisines_header'),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: isPinned ? const Color(0xFFE5E7EB) : Colors.transparent,
              width: 0.8,
            ),
          ),
          boxShadow: [
            if (isPinned)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: PopularCuisinesSection(
          padding: EdgeInsets.only(top: topPad, bottom: bottomPad),
          titleSpacing: 10,
          compactProgress: compactProgress,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyPopularCuisinesDelegate oldDelegate) =>
      false;
}
