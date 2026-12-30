import 'package:cartify/common_widget/widgets/brands/brand_show_case.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/store_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lazy sliver-backed category tab view for StoreScreen:
/// - Reuses NestedScrollView PrimaryScrollController + SliverOverlapInjector
/// - Preserves scroll position per category via PageStorageKey
/// - Independent Loading / Error+Retry / Empty / Paginated Success states
/// - Zero shrinkWrap, zero eager showcase loops, full bottom nav clearance
class TCategoryTab extends StatefulWidget {
  const TCategoryTab({super.key, required this.category});

  final CategoryModel category;

  @override
  State<TCategoryTab> createState() => _TCategoryTabState();
}

class _TCategoryTabState extends State<TCategoryTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ensureTabLoaded();
    });
  }

  void _ensureTabLoaded({bool forceRefresh = false}) {
    final storeCtrl = Get.isRegistered<StoreController>()
        ? StoreController.instance
        : Get.put(StoreController());
    final allCats = Get.isRegistered<CategoryController>()
        ? CategoryController.instance.allCategories.toList(growable: false)
        : const <CategoryModel>[];
    storeCtrl.loadCategoryTab(
      widget.category.id,
      allCategories: allCats,
      forceRefresh: forceRefresh,
    );
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification ||
        notification is ScrollEndNotification) {
      final metrics = notification.metrics;
      if (metrics.maxScrollExtent > 0 &&
          metrics.pixels >= metrics.maxScrollExtent - 260) {
        if (!Get.isRegistered<StoreController>()) return false;
        final allCats = Get.isRegistered<CategoryController>()
            ? CategoryController.instance.allCategories.toList(growable: false)
            : const <CategoryModel>[];
        StoreController.instance.loadMoreForTab(
          widget.category.id,
          allCategories: allCats,
        );
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final storeCtrl = Get.isRegistered<StoreController>()
        ? StoreController.instance
        : Get.put(StoreController());
    final cfg = AppConfigController.orRegister.config.value;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final textScale =
        MediaQuery.textScalerOf(context).scale(14.0) / 14.0;
    final cardExtent =
        (268.0 + ((textScale - 1.0).clamp(0.0, 0.5) * 64.0)).clamp(268.0, 310.0);

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: Obx(() {
        final state = storeCtrl.stateForTab(widget.category.id);

        return CustomScrollView(
          key: PageStorageKey<String>('store_tab_${widget.category.id}'),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),

            if (state.isLoading && !state.hasContent)
              SliverPadding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                sliver: const SliverToBoxAdapter(
                  child: _StoreCategoryTabShimmer(),
                ),
              )
            else if (state.hasError && !state.hasContent)
              SliverPadding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                sliver: SliverToBoxAdapter(
                  child: _StoreTabErrorState(
                    message: state.errorMessage.isNotEmpty
                        ? state.errorMessage
                        : cfg.errorGenericSubtitle,
                    retryLabel: cfg.retryLabel,
                    onRetry: () => _ensureTabLoaded(forceRefresh: true),
                  ),
                ),
              )
            else ...[
              // 1. Lazy Brand Showcase SliverList
              if (state.showcases.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    TSizes.defaultSpace,
                    TSizes.defaultSpace,
                    TSizes.defaultSpace,
                    0,
                  ),
                  sliver: SliverList.builder(
                    itemCount: state.showcases.length,
                    itemBuilder: (_, idx) {
                      final showcase = state.showcases[idx];
                      return TBrandShowcase(
                        brand: showcase.brand,
                        images: showcase.previewImages,
                        onTap: () {
                          if (!storeCtrl.allowNavigationTap(
                            'brand_${showcase.brand.id}',
                          )) {
                            return;
                          }
                          Get.to(() => BrandProducts(brand: showcase.brand));
                        },
                      );
                    },
                  ),
                ),

              // 2. You Might Like Heading
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  TSizes.defaultSpace,
                  TSizes.spaceBtwItems,
                  TSizes.defaultSpace,
                  TSizes.spaceBtwItems,
                ),
                sliver: SliverToBoxAdapter(
                  child: TSectionHeading(
                    title: cfg.youMightLikeTitle,
                    onPressed: () {
                      if (!storeCtrl.allowNavigationTap(
                        'all_${widget.category.id}',
                      )) {
                        return;
                      }
                      Get.to(
                        () => AllProducts(
                          title: widget.category.name,
                          products: state.products,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // 3. Lazy Product Grid
              if (state.products.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TSizes.defaultSpace,
                    vertical: TSizes.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: Text(
                        cfg.emptyCategoryTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TSizes.defaultSpace,
                  ),
                  sliver: SliverGrid.builder(
                    itemCount: state.products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: cardExtent,
                      mainAxisSpacing: TSizes.gridViewSpacing,
                      crossAxisSpacing: TSizes.gridViewSpacing,
                    ),
                    itemBuilder: (_, index) => RepaintBoundary(
                      child: TProductCardVertical(
                        product: state.products[index],
                      ),
                    ),
                  ),
                ),

              // 4. Pagination Footer + Floating Bottom Nav Bar Clearance
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: TSizes.md,
                    bottom: bottomInset + 24,
                  ),
                  child: state.isLoadingMore
                      ? const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _StoreCategoryTabShimmer extends StatelessWidget {
  const _StoreCategoryTabShimmer();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          TShimmerEffect(width: double.infinity, height: 176, radius: 16),
          SizedBox(height: TSizes.spaceBtwItems),
          TShimmerEffect(width: double.infinity, height: 176, radius: 16),
          SizedBox(height: TSizes.spaceBtwItems),
          TShimmerEffect(width: 150, height: 22, radius: 6),
        ],
      ),
    );
  }
}

class _StoreTabErrorState extends StatelessWidget {
  const _StoreTabErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: TSizes.sm),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
