import 'package:cartify/data/repositories/category_product_repository.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Production GetX state controller for [CategoryProductListingScreen].
/// Coordinates left sub-category rail selection, horizontal quick filter chips,
/// full Filters & Sort modal state, inline brand strip filtering, skeleton loading,
/// error/retry recovery, and infinite-scroll pagination.
class CategoryListingController extends GetxController {
  CategoryListingController({
    CategoryProductRepository? repository,
    this.pageSize = 8,
  }) : _repository = repository ?? CategoryProductRepositoryProvider.create();

  final CategoryProductRepository _repository;
  final int pageSize;

  final RxString categoryId = ''.obs;
  final RxString categoryName = ''.obs;

  final RxList<SubCategoryModel> subCategories = <SubCategoryModel>[].obs;
  final RxString selectedSubCategoryId = ''.obs;

  final RxList<CategoryBrandModel> shopByBrands = <CategoryBrandModel>[].obs;
  final Rx<CategoryFiltersMetadata> filtersMetadata =
      const CategoryFiltersMetadata(
    availableTabs: FilterCategoryTab.values,
    quantities: [],
    brands: [],
    priceRanges: [],
    cutTypes: [],
    boneContents: [],
    skinContents: [],
    pricePer100gRanges: [],
    types: [],
  ).obs;

  final Rx<FilterState> filterState = FilterState.empty.obs;
  final RxList<CategoryProductItem> products = <CategoryProductItem>[].obs;

  final RxBool isInitialLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = false.obs;
  final RxInt currentPage = 1.obs;

  CancelToken? _activeToken;

  CancelToken _resetActiveToken() {
    if (_activeToken != null && !(_activeToken!.isCancelled)) {
      _activeToken!.cancel('Superseded by newer category filter/sub-category request');
    }
    _activeToken = CancelToken();
    return _activeToken!;
  }

  @override
  void onClose() {
    if (_activeToken != null && !(_activeToken!.isCancelled)) {
      _activeToken!.cancel('CategoryListingController closed');
    }
    super.onClose();
  }

  Future<void> loadCategory({
    required String categoryId,
    required String categoryName,
  }) async {
    final token = _resetActiveToken();
    this.categoryId.value = categoryId;
    this.categoryName.value = categoryName;
    filterState.value = FilterState.empty;
    isInitialLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    currentPage.value = 1;

    try {
      final subsFuture = _repository.fetchSubCategories(categoryId);
      final brandsFuture = _repository.fetchShopByBrands(categoryId);
      final subs = await subsFuture;
      final brands = await brandsFuture;
      if (token.isCancelled) return;

      subCategories.assignAll(subs);
      shopByBrands.assignAll(brands);

      final defaultSubId = subs.isNotEmpty ? subs.first.id : '';
      selectedSubCategoryId.value = defaultSubId;

      final metaFuture = _repository.fetchFiltersMetadata(
        categoryId,
        subCategoryId: defaultSubId,
      );
      final productsFuture = _repository.fetchCategoryProducts(
        categoryId: categoryId,
        categoryName: categoryName,
        subCategoryId: defaultSubId,
        filters: filterState.value,
        page: 1,
        limit: pageSize,
        cancelToken: token,
      );

      filtersMetadata.value = await metaFuture;
      final pageResponse = await productsFuture;
      if (token.isCancelled) return;
      products.assignAll(pageResponse.items);
      hasMore.value = pageResponse.hasMore;
    } catch (e) {
      if (token.isCancelled) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (!token.isCancelled) {
        isInitialLoading.value = false;
      }
    }
  }

  Future<void> selectSubCategory(String subCategoryId) async {
    if (selectedSubCategoryId.value == subCategoryId && !hasError.value) {
      return;
    }
    selectedSubCategoryId.value = subCategoryId;
    await _reloadFilteredProducts(refreshMetadata: true);
  }

  Future<void> applyFilters(FilterState nextState) async {
    filterState.value = nextState;
    await _reloadFilteredProducts();
  }

  Future<void> toggleBrandQuickFilter(String brandName) async {
    final normalized = brandName.replaceAll('\n', ' ').trim();
    final updated = filterState.value.withToggledOption(
      FilterCategoryTab.brand,
      normalized,
    );
    filterState.value = updated;
    await _reloadFilteredProducts();
  }

  Future<void> clearAllFilters() async {
    filterState.value = FilterState.empty;
    await _reloadFilteredProducts();
  }

  Future<void> loadNextPage() async {
    if (isInitialLoading.value || isLoadingMore.value || !hasMore.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      final response = await _repository.fetchCategoryProducts(
        categoryId: categoryId.value,
        categoryName: categoryName.value,
        subCategoryId: selectedSubCategoryId.value,
        filters: filterState.value,
        page: nextPage,
        limit: pageSize,
      );
      currentPage.value = nextPage;
      products.addAll(response.items);
      hasMore.value = response.hasMore;
    } catch (_) {
      // Preserve loaded products smoothly on transient load-more failures.
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> retry() async {
    if (subCategories.isEmpty) {
      await loadCategory(
        categoryId: categoryId.value,
        categoryName: categoryName.value,
      );
      return;
    }
    await _reloadFilteredProducts();
  }

  Future<void> _reloadFilteredProducts({bool refreshMetadata = false}) async {
    final token = _resetActiveToken();
    isInitialLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    currentPage.value = 1;

    try {
      if (refreshMetadata) {
        filtersMetadata.value = await _repository.fetchFiltersMetadata(
          categoryId.value,
          subCategoryId: selectedSubCategoryId.value,
        );
        if (token.isCancelled) return;
      }
      final pageResponse = await _repository.fetchCategoryProducts(
        categoryId: categoryId.value,
        categoryName: categoryName.value,
        subCategoryId: selectedSubCategoryId.value,
        filters: filterState.value,
        page: 1,
        limit: pageSize,
        cancelToken: token,
      );
      if (token.isCancelled) return;
      products.assignAll(pageResponse.items);
      hasMore.value = pageResponse.hasMore;
    } catch (e) {
      if (token.isCancelled) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (!token.isCancelled) {
        isInitialLoading.value = false;
      }
    }
  }
}
