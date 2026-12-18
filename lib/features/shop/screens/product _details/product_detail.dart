import 'package:cartify/common_widget/widgets/products/cart/floating_view_cart_capsule.dart';
import 'package:cartify/data/repositories/product_detail_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_detail_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_adaptive_app_bar.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_core_buy_box.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_hero_media_gallery.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_info_hub_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_offers_trust_strip.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_recommendations_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_reviews_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_shimmer_skeleton.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_sticky_bottom_bar.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_variant_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Next-Gen Dynamic Server-Driven Product Details Page (PDP) featuring:
/// - Light default / Theme-bound dark surfaces (zero hardcoded green blocks)
/// - Adaptive top bar with Back, LiquidHeartButton, Share & Cart Bag
/// - Clean hero gallery + external mini thumbnail strip + double-tap wishlist
/// - Core Buy Box + Dynamic Weight/Piece/Volume/Pack Variants & Custom Stepper
/// - Key Highlights + Expandable Info Hub (Nutrition %RDA + FSSAI compliance)
/// - Top in Category & People Also Bought carousels + Combo Bundle
/// - Interactive Ratings & Reviews with filters, helpful toggle & Write Review
/// - SafeArea-protected sticky Buy Bar + floating `View Cart ->` cue
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    this.initialVariantId,
    this.repository,
  });

  final ProductModel product;
  final String? initialVariantId;
  final ProductDetailRepository? repository;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final String _controllerTag;
  late final ProductDetailController _controller;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(0);
  final ValueNotifier<int> _activeGalleryNotifier = ValueNotifier<int>(0);

  final GlobalKey _reviewsSectionKey = GlobalKey();
  final GlobalKey _topCategorySectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controllerTag =
        'pdp_${widget.product.id}_${DateTime.now().microsecondsSinceEpoch}';
    _controller = Get.put(
      ProductDetailController(
        seedProduct: widget.product,
        initialVariantId: widget.initialVariantId,
        repository: widget.repository,
      ),
      tag: _controllerTag,
    );
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset.clamp(0.0, 2000.0);
    if ((_scrollOffsetNotifier.value - offset).abs() > 0.5) {
      _scrollOffsetNotifier.value = offset;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    _activeGalleryNotifier.dispose();
    if (Get.isRegistered<ProductDetailController>(tag: _controllerTag)) {
      Get.delete<ProductDetailController>(tag: _controllerTag);
    }
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final appCfg = AppConfigController.orRegister.config.value;
    final wishlistController = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());

    return Scaffold(
      backgroundColor: tokens.background,
      bottomNavigationBar: Obx(() {
        final detail = _controller.detail.value;
        if (detail == null) return const SizedBox.shrink();
        final variant = _controller.selectedVariant.value;
        final isNotified =
            _controller.notifiedVariantIds.contains(_controller.effectiveVariantId);

        return PdpStickyBottomBar(
          productId: detail.id,
          productTitle: detail.title,
          variantLabel: _controller.effectiveVariantLabel,
          sellingPrice: _controller.effectiveUnitPrice,
          mrpPrice: _controller.effectiveMrpPrice,
          variantId: _controller.effectiveVariantId,
          inStock: variant?.inStock ?? true,
          isNotified: isNotified,
          currencySymbol: appCfg.currencySymbol,
          labels: detail.uiLabels,
          onAddToCart: _controller.addSelectedToCart,
          onDecrementCart: _controller.decrementSelectedFromCart,
          onNotifyMe: _controller.requestNotifyMe,
          onSeeSimilar: () => _scrollToSection(_topCategorySectionKey),
        );
      }),
      body: Obx(() {
        final detail = _controller.detail.value;

        if (_controller.isLoading.value && detail == null) {
          return const PdpShimmerSkeleton();
        }

        if (_controller.hasError.value && detail == null) {
          return Center(
            key: const Key('pdp_error_state'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_off_rounded, size: 48, color: tokens.muted),
                  const SizedBox(height: 12),
                  Text(
                    _controller.errorMessage.value.isNotEmpty
                        ? _controller.errorMessage.value
                        : appCfg.errorGenericSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tokens.body),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('pdp_retry_btn'),
                    onPressed: () =>
                        _controller.loadProduct(forceRefresh: true),
                    child: Text(appCfg.retryLabel),
                  ),
                ],
              ),
            ),
          );
        }

        if (detail == null) {
          return Center(
            key: const Key('pdp_empty_state'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(appCfg.emptyCategoryTitle),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Get.off(() => const AllProducts()),
                    child: Text(appCfg.browseGroceriesLabel),
                  ),
                ],
              ),
            ),
          );
        }

        final sections = detail.orderedVisibleSections;
        final currency = appCfg.currencySymbol;

        return Stack(
          children: [
            CustomScrollView(
              key: const Key('pdp_custom_scroll_view'),
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverList.builder(
                  itemCount: sections.length,
                  itemBuilder: (context, idx) {
                    final section = sections[idx];
                    return _buildSection(
                      context,
                      section: section,
                      detail: detail,
                      currency: currency,
                      appTagline: appCfg.appTagline,
                      appName: appCfg.appName,
                      tokens: tokens,
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 76)),
              ],
            ),

            // Unified `View Cart ->` capsule cleanly docked above footer
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: Center(
                child: FloatingViewCartCapsule(
                  pillKey: const Key('pdp_view_cart_pill'),
                  includeBottomSafeArea: false,
                  bottomPadding: 0,
                ),
              ),
            ),

            // Adaptive Translucent -> Surface Top Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Obx(
                () => PdpAdaptiveAppBar(
                  scrollOffsetNotifier: _scrollOffsetNotifier,
                  title: detail.title,
                  isWishlisted: wishlistController.isFavourite(detail.id),
                  onBackTap: () => Navigator.of(context).maybePop(),
                  onWishlistTap: _controller.toggleWishlist,
                  wishlistTooltip: detail.uiLabels.wishlistTooltip,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required PdpLayoutSection section,
    required ProductDetailModel detail,
    required String currency,
    required String appName,
    required String appTagline,
    required PdpThemeTokens tokens,
  }) {
    Widget child;
    switch (section.sectionKey) {
      case 'hero_gallery':
        child = Obx(() {
          final gallery = _controller.activeMediaGallery;
          return PdpHeroMediaGallery(
            mediaItems: gallery,
            dietType: detail.dietType,
            heroBadgeText: _controller.effectiveHeroBadgeText,
            activeIndexNotifier: _activeGalleryNotifier,
            onDoubleTapWishlist: _controller.toggleWishlist,
          );
        });
        break;

      case 'core_buy_box':
        child = Obx(() {
          return PdpCoreBuyBox(
            detail: detail,
            selectedVariant: _controller.selectedVariant.value,
            sellingPrice: _controller.effectiveUnitPrice,
            mrpPrice: _controller.effectiveMrpPrice,
            discountPercent: _controller.effectiveDiscountPercent,
            unitComparisonLabel:
                _controller.effectiveUnitComparisonLabel(currency),
            currencySymbol: currency,
            onBrandTap: () => Get.to(
              () => BrandProducts(brand: detail.brand.toBrandModel()),
            ),
            onRatingsTap: () => _scrollToSection(_reviewsSectionKey),
          );
        });
        break;

      case 'variant_selector':
        child = Obx(() {
          return PdpVariantSelector(
            productId: detail.id,
            sectionTitle: section.title,
            availableModes: _controller.availableUnitModes,
            selectedMode: _controller.selectedUnitMode.value,
            visibleVariants: _controller.visibleVariants,
            selectedVariant: _controller.selectedVariant.value,
            customQuantityMultiplier:
                _controller.customQuantityMultiplier.value,
            currencySymbol: currency,
            labels: detail.uiLabels,
            onSelectMode: _controller.selectUnitMode,
            onSelectVariant: _controller.selectVariant,
            onIncrementCustomStep: _controller.incrementCustomStep,
            onDecrementCustomStep: _controller.decrementCustomStep,
          );
        });
        break;

      case 'offers_trust':
        child = PdpOffersAndTrustSection(
          sectionTitle: section.title,
          offers: detail.offers,
          trustBadges: detail.trustBadges,
          labels: detail.uiLabels,
        );
        break;

      case 'product_info_hub':
        child = PdpInfoHubSection(detail: detail);
        break;

      case 'top_in_category':
        child = Container(
          key: _topCategorySectionKey,
          child: Obx(
            () => PdpRecommendationsSection(
              title: section.title,
              subtitle: section.subtitle,
              ctaLabel: section.ctaLabel,
              products: _controller.topInCategoryProducts.toList(),
              currencySymbol: currency,
              labels: detail.uiLabels,
              onSeeAllTap: () => Get.to(
                () => CategoryProductListingScreen(
                  categoryId: detail.categoryId,
                  categoryName: detail.categoryName.isNotEmpty
                      ? detail.categoryName
                      : detail.title,
                ),
              ),
              onProductTap: (p) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(product: p),
                ),
              ),
            ),
          ),
        );
        break;

      case 'people_also_bought':
        child = Obx(
          () => PdpRecommendationsSection(
            title: section.title,
            subtitle: section.subtitle,
            ctaLabel: section.ctaLabel,
            products: _controller.peopleAlsoBoughtProducts.toList(),
            currencySymbol: currency,
            labels: detail.uiLabels,
            bundleOffer: detail.bundleOffer,
            onSeeAllTap: () => Get.to(() => const AllProducts()),
            onAddBundleTap: _controller.addBundleToCart,
            onProductTap: (p) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProductDetailScreen(product: p),
              ),
            ),
          ),
        );
        break;

      case 'ratings_reviews':
        child = Container(
          key: _reviewsSectionKey,
          child: Obx(
            () => PdpReviewsSection(
              sectionTitle: section.title,
              summary: _controller.reviewsSummary.value,
              labels: detail.uiLabels,
              isLoading: _controller.reviewsLoading.value,
              activeFilter: _controller.activeReviewFilter.value,
              activeSort: _controller.activeReviewSort.value,
              selectedStar: _controller.selectedStarFilter.value,
              isSubmitting: _controller.isSubmittingReview.value,
              onSelectChip: _controller.selectReviewChip,
              onToggleHelpful: _controller.toggleHelpfulVote,
              onSubmitReview: _controller.submitReview,
            ),
          ),
        );
        break;

      case 'brand_footer':
        child = Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              GestureDetector(
                key: const Key('pdp_brand_footer_card'),
                onTap: () => Get.to(
                  () => BrandProducts(brand: detail.brand.toBrandModel()),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tokens.softSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: tokens.hairline, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: tokens.emeraldSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.storefront_rounded,
                          color: tokens.emerald,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${detail.uiLabels.exploreBrandPrefix}${detail.brand.name}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.heading,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: tokens.muted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                appName,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted.withValues(alpha: 0.65),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                appTagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: tokens.muted.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        );
        break;

      default:
        return const SizedBox.shrink();
    }

    // Wrap interactive blocks with soft section divider except hero_gallery & brand_footer
    if (section.sectionKey == 'hero_gallery' ||
        section.sectionKey == 'brand_footer') {
      return ColoredBox(color: tokens.background, child: child);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(color: tokens.background, child: child),
        Container(height: 8, color: tokens.sectionDivider),
      ],
    );
  }
}
