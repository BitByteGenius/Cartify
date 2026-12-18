import 'package:cartify/data/repositories/store_repository.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Immutable per-tab state stored in [StoreController]'s TTL cache so tab
/// switching renders instantaneously and tracks independent loading/error/pagination.
class StoreCategoryTabState {
  const StoreCategoryTabState({
    this.showcases = const [],
    this.products = const [],
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasError = false,
    this.errorMessage = '',
    this.fetchedAt,
  });

  final List<StoreBrandShowcaseItem> showcases;
  final List<ProductModel> products;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final String errorMessage;
  final DateTime? fetchedAt;

  bool get hasContent => showcases.isNotEmpty || products.isNotEmpty;

  bool isFresh(Duration ttl) {
    if (fetchedAt == null) return false;
    return DateTime.now().difference(fetchedAt!) < ttl;
  }

  StoreCategoryTabState copyWith({
    List<StoreBrandShowcaseItem>? showcases,
    List<ProductModel>? products,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    String? errorMessage,
    DateTime? fetchedAt,
  }) {
    return StoreCategoryTabState(
      showcases: showcases ?? this.showcases,
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }
}

/// High-performance GetX controller powering StoreScreen:
/// - Independent section states (`Featured Brands` vs per-category tabs)
/// - Stale-while-revalidate per-tab TTL cache (`3 min`)
/// - Cursor/page pagination with `_isLoadingMore` guard
/// - `CancelToken` cancellation on rapid tab switching & clean disposal
/// - Navigation tap debounce (`320ms`) preventing double-push glitches
class StoreController extends GetxController {
  StoreController({
    StoreRepository? repository,
    this.tabTtl = const Duration(minutes: 3),
    this.pageSize = 6,
  }) : _repository = repository ?? StoreRepositoryProvider.create();

  static StoreController get instance => Get.find();

  final StoreRepository _repository;
  final Duration tabTtl;
  final int pageSize;

  final RxList<BrandModel> featuredBrands = <BrandModel>[].obs;
  final RxBool featuredLoading = false.obs;
  final RxBool featuredError = false.obs;
  final RxString featuredErrorMessage = ''.obs;

  final RxMap<String, StoreCategoryTabState> _tabStates =
      <String, StoreCategoryTabState>{}.obs;

  final Map<String, CancelToken> _tabCancelTokens = <String, CancelToken>{};
  final Map<String, DateTime> _tapTimestamps = <String, DateTime>{};
  CancelToken? _featuredToken;

  @override
  void onInit() {
    super.onInit();
    loadFeaturedBrands();
  }

  @override
  void onClose() {
    _featuredToken?.cancel('StoreController closed');
    for (final token in _tabCancelTokens.values) {
      if (!token.isCancelled) token.cancel('StoreController closed');
    }
    _tabCancelTokens.clear();
    super.onClose();
  }

  /// Guards against rapid repeated taps on `View all`, brand cards, or Cart.
  bool allowNavigationTap([String actionKey = 'nav']) {
    final now = DateTime.now();
    final prev = _tapTimestamps[actionKey];
    if (prev != null &&
        now.difference(prev) < const Duration(milliseconds: 320)) {
      return false;
    }
    _tapTimestamps[actionKey] = now;
    return true;
  }

  StoreCategoryTabState stateForTab(String categoryId) {
    return _tabStates[categoryId] ?? const StoreCategoryTabState(isLoading: true);
  }

  Future<void> loadFeaturedBrands({bool forceRefresh = false}) async {
    if (!forceRefresh && featuredBrands.isNotEmpty) return;
    _featuredToken?.cancel('Superseded featured brands request');
    final token = CancelToken();
    _featuredToken = token;

    featuredLoading.value = featuredBrands.isEmpty;
    featuredError.value = false;
    featuredErrorMessage.value = '';

    try {
      final result = await _repository.fetchFeaturedBrands(
        forceRefresh: forceRefresh,
        cancelToken: token,
      );
      if (token.isCancelled || isClosed) return;
      featuredBrands.assignAll(result);
    } catch (e) {
      if (token.isCancelled || isClosed) return;
      featuredError.value = true;
      featuredErrorMessage.value = e.toString();
    } finally {
      if (!token.isCancelled && !isClosed) {
        featuredLoading.value = false;
      }
    }
  }

  /// Loads page 1 for [categoryId] with stale-while-revalidate TTL caching.
  Future<void> loadCategoryTab(
    String categoryId, {
    List<CategoryModel> allCategories = const [],
    bool forceRefresh = false,
  }) async {
    if (categoryId.isEmpty) return;
    final existing = _tabStates[categoryId];
    if (!forceRefresh &&
        existing != null &&
        existing.hasContent &&
        existing.isFresh(tabTtl)) {
      return;
    }

    _tabCancelTokens[categoryId]?.cancel('Superseded by newer tab request');
    final token = CancelToken();
    _tabCancelTokens[categoryId] = token;

    // Stale-while-revalidate: keep showing existing content without shimmer
    // flash while refreshing silently in the background.
    _tabStates[categoryId] = (existing ?? const StoreCategoryTabState()).copyWith(
      isLoading: existing == null || !existing.hasContent,
      hasError: false,
      errorMessage: '',
    );

    try {
      final pageResult = await _repository.fetchCategoryTabPage(
        categoryId: categoryId,
        allCategories: allCategories,
        page: 1,
        limit: pageSize,
        forceRefresh: forceRefresh,
        cancelToken: token,
      );
      if (token.isCancelled || isClosed) return;

      _tabStates[categoryId] = StoreCategoryTabState(
        showcases: pageResult.showcases,
        products: pageResult.products,
        currentPage: pageResult.page,
        hasMore: pageResult.hasMore,
        isLoading: false,
        isLoadingMore: false,
        hasError: false,
        fetchedAt: DateTime.now(),
      );
    } catch (e) {
      if (token.isCancelled || isClosed) return;
      final latest = _tabStates[categoryId] ?? const StoreCategoryTabState();
      _tabStates[categoryId] = latest.copyWith(
        isLoading: false,
        hasError: !latest.hasContent,
        errorMessage: e.toString(),
      );
    }
  }

  /// Loads the next product page for [categoryId] near scroll bottom.
  Future<void> loadMoreForTab(
    String categoryId, {
    List<CategoryModel> allCategories = const [],
  }) async {
    final current = _tabStates[categoryId];
    if (current == null ||
        current.isLoading ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    _tabStates[categoryId] = current.copyWith(isLoadingMore: true);
    final nextPage = current.currentPage + 1;
    final token = _tabCancelTokens[categoryId];

    try {
      final nextResult = await _repository.fetchCategoryTabPage(
        categoryId: categoryId,
        allCategories: allCategories,
        page: nextPage,
        limit: pageSize,
        cancelToken: token,
      );
      if (token?.isCancelled == true || isClosed) return;

      final latest = _tabStates[categoryId] ?? current;
      final existingIds = latest.products.map((e) => e.id).toSet();
      final appended = [
        ...latest.products,
        ...nextResult.products.where((p) => existingIds.add(p.id)),
      ];

      _tabStates[categoryId] = latest.copyWith(
        products: appended,
        currentPage: nextResult.page,
        hasMore: nextResult.hasMore,
        isLoadingMore: false,
        fetchedAt: DateTime.now(),
      );
    } catch (_) {
      if (isClosed) return;
      final latest = _tabStates[categoryId] ?? current;
      _tabStates[categoryId] = latest.copyWith(isLoadingMore: false);
    }
  }
}
