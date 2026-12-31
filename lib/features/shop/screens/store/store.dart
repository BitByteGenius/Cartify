import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/appbar/tabbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/container/search_container.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/store_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/store_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/features/shop/screens/brand/all_brands.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/store/category_tab.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/device/device_utility.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Production Store Screen preserving the exact existing visual design while
/// resolving the 4.7px Featured Brands overflow, title truncation, redundant
/// rebuilds, image memory pressure, and bottom-nav scroll clearance.
class StoreScreen extends StatelessWidget {
  const StoreScreen({
    super.key,
    this.storeRepository,
  });

  final StoreRepository? storeRepository;

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());
    final storeController = Get.isRegistered<StoreController>()
        ? StoreController.instance
        : Get.put(StoreController(repository: storeRepository));

    return Obx(() {
      final categories = categoryController.featuredCategories.toList(
        growable: false,
      );

      if (categories.isEmpty) {
        return _StoreCategoriesEmptyScaffold(
          categoryController: categoryController,
          storeController: storeController,
        );
      }

      return _StoreTabShell(
        key: ValueKey(categories.map((c) => c.id).join(',')),
        categories: categories,
        allCategories: categoryController.allCategories.toList(growable: false),
        storeController: storeController,
      );
    });
  }
}

class _StoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StoreAppBar({
    required this.title,
    required this.storeController,
  });

  final String title;
  final StoreController storeController;

  @override
  Widget build(BuildContext context) {
    return TAppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      action: [
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: RepaintBoundary(
            child: TCartCounterIcon(
              onPressed: () {
                if (!storeController.allowNavigationTap('cart')) return;
                Get.to(() => const CartScreen());
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}

class _StoreCategoriesEmptyScaffold extends StatelessWidget {
  const _StoreCategoriesEmptyScaffold({
    required this.categoryController,
    required this.storeController,
  });

  final CategoryController categoryController;
  final StoreController storeController;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    return Scaffold(
      appBar: _StoreAppBar(
        title: cfg.storeTitle,
        storeController: storeController,
      ),
      body: Obx(
        () => categoryController.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : categoryController.hasError.value
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(TSizes.defaultSpace),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            categoryController.errorMessage.value,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: TSizes.sm),
                          ElevatedButton(
                            onPressed: () =>
                                categoryController.fetchCategories(
                              forceRefresh: true,
                            ),
                            child: Text(cfg.retryLabel),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(child: Text(cfg.noCategoriesText)),
      ),
    );
  }
}

class _StoreTabShell extends StatefulWidget {
  const _StoreTabShell({
    super.key,
    required this.categories,
    required this.allCategories,
    required this.storeController,
  });

  final List<CategoryModel> categories;
  final List<CategoryModel> allCategories;
  final StoreController storeController;

  @override
  State<_StoreTabShell> createState() => _StoreTabShellState();
}

class _StoreTabShellState extends State<_StoreTabShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _precachedInitialTab = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.categories.length,
      vsync: this,
    );
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.categories.isEmpty) return;
      _loadAndPrecacheTab(0);
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final idx = _tabController.index;
    if (idx < 0 || idx >= widget.categories.length) return;
    widget.storeController.loadCategoryTab(
      widget.categories[idx].id,
      allCategories: widget.allCategories,
    );
  }

  Future<void> _loadAndPrecacheTab(int index) async {
    final categoryId = widget.categories[index].id;
    await widget.storeController.loadCategoryTab(
      categoryId,
      allCategories: widget.allCategories,
    );
    if (!mounted || _precachedInitialTab) return;
    _precachedInitialTab = true;
    final state = widget.storeController.stateForTab(categoryId);
    for (final showcase in state.showcases.take(1)) {
      for (final url in showcase.previewImages.take(3)) {
        if (url.startsWith('http')) {
          precacheImage(CachedNetworkImageProvider(url), context);
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    final dark = THelperFunction.isDarkMode(context);
    final surfaceBg = dark ? AppColors.darkSurface : AppColors.surface;

    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final tabHeight =
        (TDeviceUtils.getAppBarHeight() + ((textScale - 1.0) * 18.0))
            .clamp(52.0, 68.0);

    return Scaffold(
      appBar: _StoreAppBar(
        title: cfg.storeTitle,
        storeController: widget.storeController,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (innerContext, _) {
          return [
            // Intrinsic-height Sliver header -> zero rigid expandedHeight: 420 overflow!
            SliverToBoxAdapter(
              child: ColoredBox(
                color: surfaceBg,
                child: _StoreHeaderSection(
                  storeController: widget.storeController,
                ),
              ),
            ),
            // Pinned Tab Bar with Overlap Absorber
            SliverOverlapAbsorber(
              handle:
                  NestedScrollView.sliverOverlapAbsorberHandleFor(innerContext),
              sliver: SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedStoreTabBarDelegate(
                  height: tabHeight,
                  tabBar: TTabBar(
                    controller: _tabController,
                    tabs: [
                      for (final category in widget.categories)
                        Tab(text: category.name),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            for (final category in widget.categories)
              TCategoryTab(
                key: ValueKey('store_cat_tab_${category.id}'),
                category: category,
              ),
          ],
        ),
      ),
    );
  }
}

class _StoreHeaderSection extends StatelessWidget {
  const _StoreHeaderSection({required this.storeController});

  final StoreController storeController;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TSizes.defaultSpace,
        TSizes.spaceBtwItems,
        TSizes.defaultSpace,
        TSizes.spaceBtwItems,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: TSizes.xs),
          _StoreSearchField(hintText: cfg.searchOverlayHint),
          const SizedBox(height: TSizes.spaceBtwSections),
          TSectionHeading(
            title: cfg.featuredBrandsTitle,
            onPressed: () {
              if (!storeController.allowNavigationTap('view_all_brands')) {
                return;
              }
              Get.to(() => const AllBrandsScreen());
            },
          ),
          const SizedBox(height: TSizes.spaceBtwItems / 1.5),
          _FeaturedBrandsGrid(storeController: storeController),
        ],
      ),
    );
  }
}

class _StoreSearchField extends StatelessWidget {
  const _StoreSearchField({required this.hintText});

  final String hintText;

  @override
  Widget build(BuildContext context) {
    return TSearchContainer(
      text: hintText,
      icon: Icons.search_rounded,
      showBorder: true,
      showBackground: false,
      padding: EdgeInsets.zero,
    );
  }
}

class _FeaturedBrandsGrid extends StatelessWidget {
  const _FeaturedBrandsGrid({required this.storeController});

  final StoreController storeController;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;

    return Obx(() {
      final brands = storeController.featuredBrands;
      if (storeController.featuredLoading.value && brands.isEmpty) {
        return const _FeaturedBrandsShimmer();
      }
      if (storeController.featuredError.value && brands.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  storeController.featuredErrorMessage.value.isNotEmpty
                      ? storeController.featuredErrorMessage.value
                      : cfg.errorGenericSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () =>
                    storeController.loadFeaturedBrands(forceRefresh: true),
                child: Text(cfg.retryLabel),
              ),
            ],
          ),
        );
      }
      if (brands.isEmpty) {
        return SizedBox(
          height: 76,
          child: Center(child: Text(cfg.noBrandsText)),
        );
      }

      final visible = brands.take(4).toList(growable: false);
      return Column(
        key: const Key('store_featured_brands_grid'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < visible.length; i += 2) ...[
            if (i > 0) const SizedBox(height: TSizes.md),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _FeaturedBrandTile(
                      brand: visible[i],
                      storeController: storeController,
                    ),
                  ),
                  const SizedBox(width: TSizes.md),
                  Expanded(
                    child: i + 1 < visible.length
                        ? _FeaturedBrandTile(
                            brand: visible[i + 1],
                            storeController: storeController,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}

class _FeaturedBrandTile extends StatelessWidget {
  const _FeaturedBrandTile({
    required this.brand,
    required this.storeController,
  });

  final BrandModel brand;
  final StoreController storeController;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TBrandCard(
        showBorder: true,
        compact: true,
        brand: brand,
        onTap: () {
          if (!storeController.allowNavigationTap('featured_${brand.id}')) {
            return;
          }
          Get.to(() => BrandProducts(brand: brand));
        },
      ),
    );
  }
}

class _FeaturedBrandsShimmer extends StatelessWidget {
  const _FeaturedBrandsShimmer();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Expanded(
                child: TShimmerEffect(
                  width: double.infinity,
                  height: 76,
                  radius: 16,
                ),
              ),
              SizedBox(width: TSizes.md),
              Expanded(
                child: TShimmerEffect(
                  width: double.infinity,
                  height: 76,
                  radius: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: TSizes.md),
          Row(
            children: const [
              Expanded(
                child: TShimmerEffect(
                  width: double.infinity,
                  height: 76,
                  radius: 16,
                ),
              ),
              SizedBox(width: TSizes.md),
              Expanded(
                child: TShimmerEffect(
                  width: double.infinity,
                  height: 76,
                  radius: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PinnedStoreTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedStoreTabBarDelegate({
    required this.height,
    required this.tabBar,
  });

  final double height;
  final TTabBar tabBar;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: RepaintBoundary(child: tabBar));
  }

  @override
  bool shouldRebuild(covariant _PinnedStoreTabBarDelegate oldDelegate) =>
      oldDelegate.height != height || oldDelegate.tabBar != tabBar;
}
