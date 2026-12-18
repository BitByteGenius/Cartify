import 'dart:io' show Platform;
import 'dart:ui' show lerpDouble;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/home_feed_controller.dart';
import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/home/widgets/bestsellers_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/dynamic_category_tab_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_appbar.dart';
import 'package:cartify/features/shop/screens/home/widgets/ojikart_promo_header_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/pastel_stores_grid_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/popular_cuisines_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/promo_slider.dart';
import 'package:cartify/features/shop/screens/home/widgets/rotating_search_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/search_overlay_sheet.dart';
import 'package:cartify/features/shop/screens/home/widgets/standard_category_grid_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/trending_dishes_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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

  bool _precachedHeroImages = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScrollOffset);
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheAboveFoldImages());
  }

  void _precacheAboveFoldImages() {
    if (!mounted || _precachedHeroImages) return;
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) return;
    _precachedHeroImages = true;
    if (!Get.isRegistered<HomePromoController>()) return;
    for (final banner in HomePromoController.instance.bentoBanners) {
      if (banner.imageUrl.startsWith('http')) {
        precacheImage(CachedNetworkImageProvider(banner.imageUrl), context);
      }
    }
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
    if (!Get.isRegistered<AppConfigController>()) {
      Get.put(AppConfigController());
    }
    if (!Get.isRegistered<ProductController>()) {
      Get.put(ProductController());
    }
    if (!Get.isRegistered<CategoryController>()) {
      Get.put(CategoryController());
    }
    if (!Get.isRegistered<HomePromoController>()) {
      Get.put(HomePromoController());
    }
    if (!Get.isRegistered<HomeFeedController>()) {
      Get.put(HomeFeedController());
    }
    final appConfigController = AppConfigController.instance;
    final promoController = HomePromoController.instance;
    final feedController = HomeFeedController.instance;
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
                            Obx(() {
                              final cfg = appConfigController.config.value;
                              return TRotatingSearchBar(
                                prefixText: cfg.searchPrefix,
                                categories: cfg.rotatingSearchHints,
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
                              );
                            }),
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

                  // 2 & 3. Dynamic API-Driven Category & Storefront Sections (lazy SliverList)
                  Obx(() {
                    final feed = feedController.feed.value;
                    if (feedController.isLoading.value &&
                        feed.isCompletelyEmpty) {
                      return const SliverToBoxAdapter(
                        child: ColoredBox(
                          color: Colors.white,
                          child: _HomeFeedSkeleton(),
                        ),
                      );
                    }
                    if (feedController.hasError.value &&
                        feed.isCompletelyEmpty) {
                      return SliverToBoxAdapter(
                        child: ColoredBox(
                          color: Colors.white,
                          child: _HomeFeedErrorCard(
                            message: feedController.errorMessage.value,
                            onRetry: feedController.retry,
                          ),
                        ),
                      );
                    }
                    if (feed.isCompletelyEmpty) {
                      return SliverToBoxAdapter(
                        child: ColoredBox(
                          color: Colors.white,
                          child: _HomeFeedEmptyCard(
                            onRefresh: feedController.retry,
                          ),
                        ),
                      );
                    }
                    final catCount = feed.categoryGridGroups.length;
                    final storeCount = feed.storeGridGroups.length;
                    return SliverList.builder(
                      itemCount: catCount + storeCount,
                      itemBuilder: (context, index) {
                        if (index < catCount) {
                          final group = feed.categoryGridGroups[index];
                          return ColoredBox(
                            color: Colors.white,
                            child: RepaintBoundary(
                              child: StandardCategoryGridSection(
                                title: group.title,
                                items: group.items,
                              ),
                            ),
                          );
                        }
                        final group = feed.storeGridGroups[index - catCount];
                        return ColoredBox(
                          color: Colors.white,
                          child: RepaintBoundary(
                            child: PastelStoresGridSection(
                              title: group.title,
                              items: group.items,
                            ),
                          ),
                        );
                      },
                    );
                  }),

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
            Obx(
              () => Text(
                AppConfigController.orRegister.config.value.backToTopLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                  height: 1.1,
                ),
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

class _HomeFeedSkeleton extends StatelessWidget {
  const _HomeFeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('home_feed_loading_skeleton'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TShimmerEffect(width: 150, height: 22, radius: 8),
          const SizedBox(height: 14),
          Row(
            children: const [
              Expanded(child: TShimmerEffect(width: double.infinity, height: 96, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: TShimmerEffect(width: double.infinity, height: 96, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: TShimmerEffect(width: double.infinity, height: 96, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: TShimmerEffect(width: double.infinity, height: 96, radius: 14)),
            ],
          ),
          const SizedBox(height: 22),
          const TShimmerEffect(width: 170, height: 22, radius: 8),
          const SizedBox(height: 14),
          Row(
            children: const [
              Expanded(child: TShimmerEffect(width: double.infinity, height: 112, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: TShimmerEffect(width: double.infinity, height: 112, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: TShimmerEffect(width: double.infinity, height: 112, radius: 14)),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeFeedErrorCard extends StatelessWidget {
  const _HomeFeedErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    return Padding(
      key: const Key('home_feed_error_state'),
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 32, color: Color(0xFFDC2626)),
            const SizedBox(height: 8),
            Text(
              message.isNotEmpty ? message : cfg.errorGenericSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(cfg.retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeFeedEmptyCard extends StatelessWidget {
  const _HomeFeedEmptyCard({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    return Padding(
      key: const Key('home_feed_empty_state'),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.storefront_outlined, size: 40, color: Color(0xFF9CA3AF)),
          const SizedBox(height: 8),
          Text(
            cfg.emptyStorefrontTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRefresh,
            child: Text(cfg.refreshLabel),
          ),
        ],
      ),
    );
  }
}
