import 'package:cartify/data/repositories/category_product_repository.dart';
import 'package:cartify/data/repositories/home_promo_repository.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:get/get.dart';

/// Controller managing the dynamic OjiKart top promo header:
/// - Top horizontal category icon tabs (dynamically linked to [CategoryController])
/// - Dynamic hero greeting & container theme ([HeroSectionConfig])
/// - Asymmetric 2-column Bento promo banners ([PromoBannerModel])
class HomePromoController extends GetxController {
  HomePromoController({HomePromoRepository? repository})
      : _repository = repository ?? HomePromoRepositoryProvider.create();

  static HomePromoController get instance => Get.find();

  final HomePromoRepository _repository;

  final RxBool isLoading = false.obs;
  final RxInt selectedTabIndex = 0.obs;
  final RxList<HeaderTabModel> tabs = <HeaderTabModel>[
    ...MockHomePromoRepository.defaultTabs,
  ].obs;
  final Rx<HeroSectionConfig> heroConfig =
      MockHomePromoRepository.defaultHeroConfig.obs;
  final RxList<PromoBannerModel> bentoBanners = <PromoBannerModel>[
    ...MockHomePromoRepository.defaultBentoBanners,
  ].obs;

  List<HeaderTabModel> _repoTabs = MockHomePromoRepository.defaultTabs;
  Worker? _categoryWorker;

  HeaderTabModel? get selectedTab {
    if (tabs.isEmpty) return null;
    final idx = selectedTabIndex.value.clamp(0, tabs.length - 1);
    return tabs[idx];
  }

  bool get isAllSelected => selectedTab?.isAllTab ?? true;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<CategoryController>()) {
      final catCtrl = CategoryController.instance;
      _categoryWorker = ever<List<CategoryModel>>(
        catCtrl.featuredCategories,
        (_) => _syncTabsWithPopularCategories(),
      );
      if (catCtrl.featuredCategories.isNotEmpty) {
        _syncTabsWithPopularCategories();
      }
    }
    loadPromoData();
  }

  @override
  void onClose() {
    _categoryWorker?.dispose();
    super.onClose();
  }

  /// Fetches dynamic tabs, hero config, and Bento banners from [HomePromoRepository]
  /// and synchronizes category tabs with [CategoryController.featuredCategories].
  Future<void> loadPromoData() async {
    try {
      isLoading.value = true;
      final config = await _repository.fetchHomePromoConfig();
      if (config.tabs.isNotEmpty) {
        _repoTabs = config.tabs;
      }
      heroConfig.value = config.heroConfig;
      if (config.bentoBanners.isNotEmpty) {
        bentoBanners.assignAll(config.bentoBanners);
      }
      _syncTabsWithPopularCategories();
    } finally {
      isLoading.value = false;
    }
  }

  /// Dynamically maps Popular Categories from [CategoryController] into [tabs]
  /// while preserving the leading `All` tab and any backend tab customizations.
  void _syncTabsWithPopularCategories() {
    final previousSelectedId = selectedTab?.id ?? 'all';
    final List<CategoryModel> popularCategories =
        Get.isRegistered<CategoryController>()
            ? CategoryController.instance.featuredCategories
            : const <CategoryModel>[];

    if (popularCategories.isEmpty) {
      tabs.assignAll(_repoTabs);
      _restoreSelection(previousSelectedId);
      return;
    }

    final allTab = _repoTabs.firstWhere(
      (t) => t.isAllTab,
      orElse: () => MockHomePromoRepository.defaultTabs.first,
    );

    final Map<String, HeaderTabModel> repoByCategoryId = {
      for (final t in _repoTabs)
        if (!t.isAllTab && (t.categoryId?.isNotEmpty ?? false))
          t.categoryId!: t,
    };

    final List<HeaderTabModel> merged = [allTab];
    final Set<String> addedCategoryIds = {};

    for (var i = 0; i < popularCategories.length; i++) {
      final cat = popularCategories[i];
      if (!cat.isActive) continue;
      addedCategoryIds.add(cat.id);

      final repoMatch = repoByCategoryId[cat.id];
      if (repoMatch != null) {
        merged.add(
          repoMatch.copyWith(
            categoryId: cat.id,
            sortOrder: i + 1,
          ),
        );
      } else {
        merged.add(
          HeaderTabModel.fromCategory(
            cat,
            sortOrder: i + 1,
          ),
        );
      }
    }

    // Also include any extra backend-only tabs (e.g., promotional tabs like Offers)
    // that are not tied to an already-added category ID.
    for (final t in _repoTabs) {
      if (t.isAllTab) continue;
      final catId = t.categoryId;
      if (catId == null || catId.isEmpty || !addedCategoryIds.contains(catId)) {
        if (t.targetRoute != null && t.targetRoute!.isNotEmpty) {
          merged.add(t);
        }
      }
    }

    tabs.assignAll(merged);
    _restoreSelection(previousSelectedId);
  }

  void _restoreSelection(String previousSelectedId) {
    final nextIdx = tabs.indexWhere((t) => t.id == previousSelectedId);
    selectedTabIndex.value = nextIdx >= 0 ? nextIdx : 0;
  }

  void selectTab(int index) {
    if (index < 0 || index >= tabs.length) return;
    final tab = tabs[index];
    if (tab.isAllTab) {
      selectedTabIndex.value = index;
      return;
    }

    if (tab.targetRoute != null &&
        tab.targetRoute!.isNotEmpty &&
        (tab.categoryId == null || tab.categoryId!.isEmpty)) {
      Get.toNamed(
        tab.targetRoute!,
        arguments: {'title': tab.title, 'tabId': tab.id},
      );
      return;
    }

    Get.to(
      () => CategoryProductListingScreen(
        categoryId: (tab.categoryId != null && tab.categoryId!.isNotEmpty)
            ? tab.categoryId!
            : tab.id,
        categoryName: tab.title,
      ),
    );
  }

  void selectTabById(String id) {
    final index = tabs.indexWhere((t) => t.id == id);
    if (index >= 0) {
      selectTab(index);
    }
  }

  /// Filters [source] products for the currently active category tab.
  List<ProductModel> filterProducts(List<ProductModel> source) {
    final tab = selectedTab;
    if (tab == null || tab.isAllTab) return source;

    final catId = (tab.categoryId ?? tab.id).toLowerCase();
    final tabKey = MockCategoryProductRepository.normalizeCategoryKey(
      catId,
      tab.title,
    );
    final tokens = tab.title
        .toLowerCase()
        .split(RegExp(r'[\s&,/]+'))
        .where((w) => w.length >= 3)
        .toList();

    return source.where((product) {
      final pCat = (product.categoryId ?? '').toLowerCase();
      if (pCat.isNotEmpty && pCat == catId) return true;
      if (pCat.isNotEmpty &&
          MockCategoryProductRepository.normalizeCategoryKey(pCat) == tabKey) {
        return true;
      }
      final titleLower = product.title.toLowerCase();
      return tokens.any(titleLower.contains);
    }).toList();
  }

  /// Handles navigation when a Bento promo card is tapped.
  void handleBannerTap(PromoBannerModel banner) {
    if (banner.categoryId != null && banner.categoryId!.isNotEmpty) {
      Get.to(
        () => CategoryProductListingScreen(
          categoryId: banner.categoryId!,
          categoryName: banner.title,
        ),
      );
      return;
    }

    if (banner.targetRoute != null && banner.targetRoute!.isNotEmpty) {
      Get.toNamed(
        banner.targetRoute!,
        arguments: {
          if (banner.offerId != null) 'offerId': banner.offerId,
          if (banner.categoryId != null) 'categoryId': banner.categoryId,
          'title': banner.title,
        },
      );
      return;
    }

    Get.to(() => AllProducts(title: banner.title));
  }
}
