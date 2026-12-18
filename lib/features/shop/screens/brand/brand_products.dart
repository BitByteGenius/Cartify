import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/data/repositories/brand_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/brand_store_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_aisle_control_dock.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_marquee_ticker.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_merchandising_sections.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_parallax_hero.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_product_cards.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_shimmer_and_cart_bar.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_story_footer.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Route arguments for unified [BrandScreen] launches across Wishlist, PDP & Store.
class BrandPreviewArgs {
  const BrandPreviewArgs({
    required this.brandId,
    required this.brandName,
    this.logoUrl = '',
    this.isFeatured = true,
  });

  final String brandId;
  final String brandName;
  final String logoUrl;
  final bool isFeatured;

  BrandModel toBrandModel() => BrandModel(
        id: brandId,
        name: brandName,
        image: logoUrl,
        isFeatured: isFeatured,
      );
}

/// Unified Brand Storefront route alias accepting [BrandPreviewArgs].
class BrandScreen extends StatelessWidget {
  const BrandScreen(
    this.args, {
    super.key,
    this.repository,
  });

  final BrandPreviewArgs args;
  final BrandRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BrandProducts(
      brand: args.toBrandModel(),
      repository: repository,
    );
  }
}

/// Flagship Brand Storefront ("Brand-Chameleon" Blinkit-level experience):
/// - Multi-layer Parallax Hero + Collapsing Top Bar + In-Brand Search & Cart Bag
/// - Kinetic Brand Marquee Ticker
/// - Visual Aisle Story Pills + Sleek Control Dock (`Filters`, `Sort` sheet, Grid/List toggle)
/// - Server-driven Hero Drop, Shop the Combo, Deal Buckets & Top Rated Rail
/// - 2-Col Grid <-> 1-Col Magazine Spotlight Feed (strict brandId isolation)
/// - Flying-to-Cart Bezier arc + Rubber-band Cart bounce + Floating `View Cart ->` bar
class BrandProducts extends StatefulWidget {
  const BrandProducts({
    super.key,
    this.brand,
    this.repository,
  });

  final BrandModel? brand;
  final BrandRepository? repository;

  @override
  State<BrandProducts> createState() => _BrandProductsState();
}

class _BrandProductsState extends State<BrandProducts>
    with TickerProviderStateMixin {
  late final String _controllerTag;
  late final BrandStoreController _controller;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(0);
  final GlobalKey _cartBagTargetKey = GlobalKey();

  final GlobalKey _heroDropKey = GlobalKey();
  final GlobalKey _comboDeckKey = GlobalKey();
  final GlobalKey _catalogFeedKey = GlobalKey();
  final GlobalKey _storyFooterKey = GlobalKey();

  late final AnimationController _cartBounceController;
  late final Animation<double> _cartBounceScale;
  final List<OverlayEntry> _activeFlyEntries = [];

  BrandModel _resolveSeedBrand() {
    if (widget.brand != null) return widget.brand!;
    if (Get.isRegistered<ProductController>()) {
      final brands = ProductController.instance.brands;
      if (brands.isNotEmpty) return brands.first;
    }
    return BrandModel(
      id: 'farmtobucket',
      name: 'FarmToBucket Fresh',
      image: '',
      isFeatured: true,
    );
  }

  @override
  void initState() {
    super.initState();
    final seed = _resolveSeedBrand();
    _controllerTag =
        'brand_flagship_${seed.id}_${DateTime.now().microsecondsSinceEpoch}';
    _controller = Get.put(
      BrandStoreController(seedBrand: seed, repository: widget.repository),
      tag: _controllerTag,
    );

    _cartBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _cartBounceScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.22), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.22, end: 1.0), weight: 55),
    ]).animate(
      CurvedAnimation(
        parent: _cartBounceController,
        curve: Curves.easeOutCubic,
      ),
    );

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final offset = pos.pixels.clamp(0.0, 2000.0);
    if ((_scrollOffsetNotifier.value - offset).abs() > 0.5) {
      _scrollOffsetNotifier.value = offset;
    }
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 280) {
      _controller.loadMoreProducts();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    _cartBounceController.dispose();
    for (final entry in _activeFlyEntries) {
      try {
        entry.remove();
      } catch (_) {}
    }
    _activeFlyEntries.clear();
    if (Get.isRegistered<BrandStoreController>(tag: _controllerTag)) {
      Get.delete<BrandStoreController>(tag: _controllerTag);
    }
    super.dispose();
  }

  void _triggerFlyToCart(GlobalKey sourceKey, String imageUrl) {
    final palette = BrandPalette.resolve(
      context,
      _controller.storefront.value?.theme ?? const BrandThemeConfig(),
    );
    late OverlayEntry? entry;
    entry = BrandFlyingToCartRunner.launch(
      context: context,
      vsync: this,
      sourceKey: sourceKey,
      targetKey: _cartBagTargetKey,
      accentColor: palette.accent,
      imageUrl: imageUrl,
      onArrive: () {
        if (entry != null) _activeFlyEntries.remove(entry);
        if (mounted) _cartBounceController.forward(from: 0.0);
      },
    );
    if (entry != null) {
      _activeFlyEntries.add(entry);
    }
  }

  void _scrollToSectionKey(String sectionKey) {
    GlobalKey? target;
    switch (sectionKey) {
      case 'hero_drop':
        target = _heroDropKey;
        break;
      case 'combo_deck':
        target = _comboDeckKey;
        break;
      case 'catalog_feed':
        target = _catalogFeedKey;
        break;
      case 'brand_story':
        target = _storyFooterKey;
        break;
    }
    final ctx = target?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: 0.14,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appCfg = AppConfigController.orRegister.config.value;

    return Scaffold(
      body: Obx(() {
        final storefront = _controller.storefront.value;
        final isLoading = _controller.isLoading.value;
        final hasError = _controller.hasError.value;
        final errorMsg = _controller.errorMessage.value;

        if (isLoading && storefront == null) {
          return const BrandShimmerSkeleton();
        }

        if (hasError && storefront == null) {
          return Center(
            key: const Key('brand_error_state'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    errorMsg.isNotEmpty
                        ? errorMsg
                        : appCfg.errorGenericSubtitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('brand_retry_btn'),
                    onPressed: () => _controller.loadInitial(forceRefresh: true),
                    child: Text(appCfg.retryLabel),
                  ),
                ],
              ),
            ),
          );
        }

        if (storefront == null) {
          return const SizedBox.shrink();
        }

        final palette = BrandPalette.resolve(context, storefront.theme);
        final labels = storefront.uiLabels;
        final currency = appCfg.currencySymbol;
        final textScale =
            (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
        final screenW = MediaQuery.sizeOf(context).width;
        final bottomInset = MediaQuery.paddingOf(context).bottom;
        final gridCardW = ((screenW - 28.0 - 12.0) / 2.0).clamp(140.0, 220.0);
        final gridImgH = (gridCardW - 18.0) / 1.15;
        final gridCardExtent =
            (gridImgH + 152.0 + ((textScale - 1.0) * 60.0)).ceilToDouble();

        return ColoredBox(
          color: palette.canvas,
          child: Stack(
            children: [
              CustomScrollView(
                key: const Key('brand_custom_scroll_view'),
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // 1. Living Parallax Hero SliverAppBar
                  BrandParallaxHeroSliver(
                    controller: _controller,
                    profile: storefront.profile,
                    labels: labels,
                    palette: palette,
                    scrollOffsetNotifier: _scrollOffsetNotifier,
                    cartBagKey: _cartBagTargetKey,
                    cartBounceScale: _cartBounceScale,
                  ),

                  // 2. Inline Brand-Scoped Search Bar (when expanded)
                  SliverToBoxAdapter(
                    child: BrandInlineSearchBar(
                      controller: _controller,
                      labels: labels,
                      palette: palette,
                    ),
                  ),

                  // 3. Kinetic Brand Ticker Marquee
                  if (storefront.marqueeItems.isNotEmpty)
                    SliverToBoxAdapter(
                      child: BrandMarqueeTicker(
                        items: storefront.marqueeItems,
                        palette: palette,
                        onItemTap: (item) =>
                            _scrollToSectionKey(item.targetSectionKey),
                      ),
                    ),

                  // 4. Pinned Visual Aisle Pills + Sleek Control Dock
                  if (storefront.aisles.isNotEmpty)
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: BrandAisleControlDockDelegate(
                        controller: _controller,
                        storefront: storefront,
                        palette: palette,
                        textScale: textScale,
                      ),
                    ),

                  // 5. Server-Driven Merchandising Modules (Hero Drop, Combos,
                  //    Deal Buckets, Top Rated Rail) — shown cleanly on All + Unfiltered
                  SliverToBoxAdapter(
                    child: Obx(() {
                      // Always read reactive filter/aisle/search fields unconditionally
                      final isAll = _controller.selectedAisleId.value == 'all';
                      final hasQuery =
                          _controller.searchQuery.value.trim().isNotEmpty;
                      final hasChips = _controller.activeQuickChips.isNotEmpty;
                      final isDefaultFilter =
                          _controller.filterState.value.isDefault;

                      if (!(isAll && !hasQuery && !hasChips && isDefaultFilter)) {
                        return const SizedBox.shrink();
                      }

                      final ordered = storefront.orderedVisibleSections;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final sec in ordered) ...[
                            if (sec.sectionKey == 'hero_drop' &&
                                storefront.heroDrop != null)
                              KeyedSubtree(
                                key: _heroDropKey,
                                child: BrandHeroDropCard(
                                  title: sec.title,
                                  drop: storefront.heroDrop!,
                                  labels: labels,
                                  palette: palette,
                                  currencySymbol: currency,
                                  onFlyToCart: _triggerFlyToCart,
                                ),
                              ),
                            if (sec.sectionKey == 'combo_deck' &&
                                storefront.combos.isNotEmpty)
                              KeyedSubtree(
                                key: _comboDeckKey,
                                child: BrandComboPairingDeck(
                                  title: sec.title,
                                  subtitle: sec.subtitle,
                                  combos: storefront.combos,
                                  labels: labels,
                                  palette: palette,
                                  currencySymbol: currency,
                                  onAddCombo: _controller.addComboToCart,
                                ),
                              ),
                            if (sec.sectionKey == 'deal_buckets' &&
                                storefront.dealBuckets.isNotEmpty)
                              BrandDealBucketsRow(
                                title: sec.title,
                                buckets: storefront.dealBuckets,
                                palette: palette,
                                onBucketTap: (bucket) {
                                  _controller.applyDealBucket(bucket.key);
                                  _scrollToSectionKey('catalog_feed');
                                },
                              ),
                            if (sec.sectionKey == 'bestsellers_rail' &&
                                storefront.topRated.isNotEmpty)
                              BrandTopRatedRail(
                                title: sec.title,
                                items: storefront.topRated,
                                labels: labels,
                                palette: palette,
                                onFlyToCart: _triggerFlyToCart,
                              ),
                          ],
                        ],
                      );
                    }),
                  ),

                  // 6. Catalog Feed Section Heading
                  SliverToBoxAdapter(
                    child: KeyedSubtree(
                      key: _catalogFeedKey,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Obx(() {
                          final count = _controller.totalCount.value;
                          final sectionTitle = storefront.orderedVisibleSections
                              .firstWhereOrNull(
                                (s) => s.sectionKey == 'catalog_feed',
                              )
                              ?.title;
                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  sectionTitle?.isNotEmpty == true
                                      ? sectionTitle!
                                      : storefront.profile.name,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.heading,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              Text(
                                '$count ${labels.picksSuffix}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),

                  // 7. Creative Flagship Product Feed (2-Col Grid <-> 1-Col Magazine)
                  Obx(() {
                    final loadingProducts = _controller.productsLoading.value;
                    final prodError = _controller.productsError.value;
                    final list = _controller.products;
                    final isGrid = _controller.isGridView.value;

                    if (loadingProducts && list.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: TVerticalProductShimmer(itemCount: 4),
                        ),
                      );
                    }

                    if (prodError && list.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                appCfg.errorGenericSubtitle,
                                style: TextStyle(color: palette.body),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: () =>
                                    _controller.loadInitial(forceRefresh: true),
                                child: Text(labels.retryLabel),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (list.isEmpty) {
                      return SliverToBoxAdapter(
                        key: const Key('brand_empty_state'),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 42,
                                color: palette.muted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                labels.emptyTitle,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.heading,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                labels.emptySubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: palette.muted,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                key: const Key('brand_clear_filters_btn'),
                                onPressed: _controller.clearAllFilters,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: palette.accent,
                                  foregroundColor: palette.onAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: Text(labels.viewAllPicksLabel),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (isGrid) {
                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        sliver: SliverGrid.builder(
                          itemCount: list.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: gridCardExtent,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                          itemBuilder: (_, idx) => BrandGridProductCard(
                            card: list[idx],
                            labels: labels,
                            palette: palette,
                            storeController: _controller,
                            isCutout: storefront.theme.isCutout,
                            onFlyToCart: _triggerFlyToCart,
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      sliver: SliverList.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) => BrandMagazineProductCard(
                          card: list[idx],
                          labels: labels,
                          palette: palette,
                          storeController: _controller,
                          isCutout: storefront.theme.isCutout,
                          onFlyToCart: _triggerFlyToCart,
                        ),
                      ),
                    );
                  }),

                  // 8. Pagination Footer Loader
                  SliverToBoxAdapter(
                    child: Obx(() {
                      if (!_controller.isLoadingMore.value) {
                        return const SizedBox.shrink();
                      }
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ),
                      );
                    }),
                  ),

                  // 9. Brand Story & Freshness Promise Footer + SafeArea Clearance
                  SliverToBoxAdapter(
                    child: KeyedSubtree(
                      key: _storyFooterKey,
                      child: BrandStoryFooterCard(
                        profile: storefront.profile,
                        labels: labels,
                        palette: palette,
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(height: bottomInset + 90),
                  ),
                ],
              ),

              // 10. Docked Floating "View Cart ->" Capsule above SafeArea(top: false)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: BrandFloatingViewCartBar(
                    labels: labels,
                    palette: palette,
                    currencySymbol: currency,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
