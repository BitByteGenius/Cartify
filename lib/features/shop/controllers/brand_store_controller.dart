import 'dart:async';

import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/brand_repository.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _CachedBrandQuery {
  const _CachedBrandQuery({
    required this.result,
    required this.cachedAt,
  });

  final BrandProductsPageResult result;
  final DateTime cachedAt;
}

/// GetX controller powering the Flagship Brand Storefront (`BrandProducts`):
/// - Strict brand-id isolation (`card.brandId == activeBrandId`)
/// - Instant shell rendering + parallel `Future.wait` hydration
/// - 2-minute in-memory TTL cache keyed by `(brandId, aisle, sort, filter, chips, q)`
/// - 300ms debounced in-brand search + sequence/CancelToken cancellation
/// - Deduplicated cursor/page pagination & optimistic Follow toggle
class BrandStoreController extends GetxController {
  BrandStoreController({
    required this.seedBrand,
    BrandRepository? repository,
    this.cacheTtl = const Duration(minutes: 2),
    this.pageSize = 10,
  }) : _repository = repository ?? BrandRepositoryProvider.create();

  final BrandModel seedBrand;
  final BrandRepository _repository;
  final Duration cacheTtl;
  final int pageSize;

  final Rxn<BrandStorefrontModel> storefront = Rxn<BrandStorefrontModel>();
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  final RxBool isFollowing = false.obs;
  final RxString selectedAisleId = 'all'.obs;
  final RxString activeSortKey = 'popular'.obs;
  final Rx<FilterState> filterState = FilterState.empty.obs;
  final RxSet<String> activeQuickChips = <String>{}.obs;
  final RxBool isGridView = true.obs;

  final RxBool isSearchExpanded = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  final RxList<BrandProductCardModel> products = <BrandProductCardModel>[].obs;
  final RxBool productsLoading = false.obs;
  final RxBool productsError = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = false.obs;
  final RxInt totalCount = 0.obs;

  final Map<String, _CachedBrandQuery> _queryCache = {};
  Timer? _searchDebounce;
  CancelToken? _storefrontToken;
  CancelToken? _productsToken;
  int _currentPage = 1;
  int _querySequence = 0;

  String get activeBrandId =>
      seedBrand.id.isNotEmpty ? seedBrand.id : 'farmtobucket';

  bool get isUnfilteredAllView =>
      selectedAisleId.value == 'all' &&
      searchQuery.value.trim().isEmpty &&
      activeQuickChips.isEmpty &&
      filterState.value.isDefault;

  int get activeFilterCount {
    var count = filterState.value.activeFilterCount;
    count += activeQuickChips.length;
    return count;
  }

  @override
  void onInit() {
    super.onInit();
    final syncShell = _repository.getCachedStorefrontSync(
      activeBrandId,
      seedBrand: seedBrand,
    );
    if (syncShell != null) {
      storefront.value = syncShell;
      isFollowing.value = syncShell.profile.isFollowing;
      isLoading.value = false;
    }
    loadInitial();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    if (_storefrontToken != null && !_storefrontToken!.isCancelled) {
      _storefrontToken!.cancel('BrandStoreController closed');
    }
    if (_productsToken != null && !_productsToken!.isCancelled) {
      _productsToken!.cancel('BrandStoreController closed');
    }
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  Future<void> loadInitial({bool forceRefresh = false}) async {
    if (_storefrontToken != null && !_storefrontToken!.isCancelled) {
      _storefrontToken!.cancel('Superseded storefront load');
    }
    final token = CancelToken();
    _storefrontToken = token;

    isLoading.value = storefront.value == null;
    hasError.value = false;
    errorMessage.value = '';

    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchStorefront(
          activeBrandId,
          seedBrand: seedBrand,
          forceRefresh: forceRefresh,
          cancelToken: token,
        ),
        _repository.fetchBrandProducts(
          brandId: activeBrandId,
          seedBrand: seedBrand,
          aisleId: selectedAisleId.value,
          sortKey: activeSortKey.value,
          filters: filterState.value,
          quickChipKeys: activeQuickChips.toSet(),
          searchQuery: searchQuery.value,
          page: 1,
          limit: pageSize,
          cancelToken: token,
        ),
      ]);
      if (token.isCancelled || isClosed) return;

      final model = results[0] as BrandStorefrontModel;
      final pageRes = results[1] as BrandProductsPageResult;
      storefront.value = model;
      isFollowing.value = model.profile.isFollowing;
      _applyPageResult(pageRes, reset: true);
    } catch (e) {
      if (token.isCancelled || isClosed) return;
      if (storefront.value == null) {
        hasError.value = true;
        errorMessage.value = e.toString();
      }
    } finally {
      if (!token.isCancelled && !isClosed) {
        isLoading.value = false;
      }
    }
  }

  String _buildQueryCacheKey() {
    final chips = activeQuickChips.toList()..sort();
    final f = filterState.value;
    final filterHash =
        '${f.sortBy.name}:${f.quantities.join(",")}:${f.priceRanges.join(",")}';
    return '$activeBrandId|${selectedAisleId.value}|${activeSortKey.value}|$filterHash|${chips.join(",")}|${searchQuery.value.trim()}';
  }

  Future<void> _reloadProducts({bool bypassCache = false}) async {
    final seq = ++_querySequence;
    final cacheKey = _buildQueryCacheKey();
    final cached = _queryCache[cacheKey];
    if (!bypassCache &&
        cached != null &&
        DateTime.now().difference(cached.cachedAt) < cacheTtl) {
      _applyPageResult(cached.result, reset: true);
      return;
    }

    if (_productsToken != null && !_productsToken!.isCancelled) {
      _productsToken!.cancel('Superseded brand products query');
    }
    final token = CancelToken();
    _productsToken = token;

    productsLoading.value = true;
    productsError.value = false;

    try {
      final res = await _repository.fetchBrandProducts(
        brandId: activeBrandId,
        seedBrand: seedBrand,
        aisleId: selectedAisleId.value,
        sortKey: activeSortKey.value,
        filters: filterState.value,
        quickChipKeys: activeQuickChips.toSet(),
        searchQuery: searchQuery.value,
        page: 1,
        limit: pageSize,
        cancelToken: token,
      );
      if (token.isCancelled || seq != _querySequence || isClosed) return;
      _queryCache[cacheKey] = _CachedBrandQuery(
        result: res,
        cachedAt: DateTime.now(),
      );
      _applyPageResult(res, reset: true);
    } catch (_) {
      if (token.isCancelled || seq != _querySequence || isClosed) return;
      productsError.value = true;
    } finally {
      if (!token.isCancelled && seq == _querySequence && !isClosed) {
        productsLoading.value = false;
      }
    }
  }

  Future<void> loadMoreProducts() async {
    if (isLoadingMore.value || productsLoading.value || !hasMore.value) return;
    isLoadingMore.value = true;
    final nextPage = _currentPage + 1;
    final seq = _querySequence;

    try {
      final res = await _repository.fetchBrandProducts(
        brandId: activeBrandId,
        seedBrand: seedBrand,
        aisleId: selectedAisleId.value,
        sortKey: activeSortKey.value,
        filters: filterState.value,
        quickChipKeys: activeQuickChips.toSet(),
        searchQuery: searchQuery.value,
        page: nextPage,
        limit: pageSize,
        cancelToken: _productsToken,
      );
      if (seq != _querySequence || isClosed) return;
      _applyPageResult(res, reset: false);
    } catch (_) {
      // Keep already-loaded rows visible on transient pagination failure.
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }

  void _applyPageResult(
    BrandProductsPageResult res, {
    required bool reset,
  }) {
    // Enforce strict brand isolation even on optimistic/mocked paths.
    final isolated = res.products
        .where((c) => c.brandId.isEmpty || c.brandId == activeBrandId)
        .toList(growable: false);
    if (reset) {
      _currentPage = res.page;
      products.assignAll(isolated);
    } else {
      _currentPage = res.page;
      final existingIds = products.map((e) => e.product.id).toSet();
      products.addAll(
        isolated.where((c) => existingIds.add(c.product.id)),
      );
    }
    hasMore.value = res.hasMore;
    totalCount.value = res.totalCount;
  }

  void selectAisle(String aisleId) {
    if (selectedAisleId.value == aisleId) return;
    selectedAisleId.value = aisleId;
    _reloadProducts();
  }

  void selectSortKey(String sortKey) {
    if (activeSortKey.value == sortKey) return;
    activeSortKey.value = sortKey;
    _reloadProducts();
  }

  void applyFilterState(FilterState next) {
    filterState.value = next;
    _reloadProducts();
  }

  void toggleQuickChip(String key) {
    if (activeQuickChips.contains(key)) {
      activeQuickChips.remove(key);
    } else {
      activeQuickChips.add(key);
    }
    _reloadProducts();
  }

  void applyDealBucket(String key) {
    selectedAisleId.value = 'all';
    if (!activeQuickChips.contains(key)) {
      activeQuickChips.add(key);
    }
    _reloadProducts();
  }

  void toggleSearchBar() {
    final next = !isSearchExpanded.value;
    isSearchExpanded.value = next;
    if (next) {
      searchFocusNode.requestFocus();
    } else {
      searchTextController.clear();
      if (searchQuery.value.isNotEmpty) {
        searchQuery.value = '';
        _reloadProducts();
      }
      searchFocusNode.unfocus();
    }
  }

  void onSearchChanged(String raw) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (isClosed) return;
      final trimmed = raw.trim();
      if (searchQuery.value == trimmed) return;
      searchQuery.value = trimmed;
      _reloadProducts();
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchTextController.clear();
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
      _reloadProducts();
    }
  }

  void clearAllFilters() {
    _searchDebounce?.cancel();
    searchTextController.clear();
    searchQuery.value = '';
    selectedAisleId.value = 'all';
    activeSortKey.value = 'popular';
    filterState.value = FilterState.empty;
    activeQuickChips.clear();
    _reloadProducts(bypassCache: true);
  }

  void toggleViewMode() {
    isGridView.value = !isGridView.value;
  }

  Future<void> toggleFollow() async {
    final previous = isFollowing.value;
    final next = !previous;
    isFollowing.value = next;
    try {
      final confirmed = await _repository.toggleFollowBrand(
        activeBrandId,
        follow: next,
      );
      if (!isClosed) isFollowing.value = confirmed;
    } catch (_) {
      if (!isClosed) isFollowing.value = previous;
    }
  }

  void addComboToCart(BrandComboKit combo) {
    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    for (final item in combo.items) {
      if ((item.brand?.id ?? activeBrandId) == activeBrandId ||
          (item.brand?.id ?? '').isEmpty) {
        cart.addToCart(item, quantity: 1, showToast: false);
      }
    }
    TLoaders.customToast(message: '${combo.title} added');
  }

  void addProductVariantToCart(
    ProductModel product, {
    String variationId = '',
    Map<String, dynamic>? selectedVariation,
    double? overridePrice,
    String? image,
  }) {
    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    cart.addToCart(
      product,
      quantity: 1,
      variationId: variationId,
      selectedVariation: selectedVariation,
      overridePrice: overridePrice,
      image: image,
      showToast: false,
    );
  }
}
