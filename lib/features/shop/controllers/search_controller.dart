import 'dart:async';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/repositories/search_repository.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TSearchController extends GetxController {
  TSearchController({SearchRepository? repository})
      : _repository = repository ?? SearchRepositoryProvider.create();

  static TSearchController get instance => Get.find();

  final SearchRepository _repository;

  final TextEditingController searchTextController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxString selectedSort = 'Popularity'.obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = false.obs;
  final RxInt currentPage = 1.obs;
  final RxList<ProductModel> searchResults = <ProductModel>[].obs;
  final RxList<String> recentSearches = <String>[].obs;

  static const int _pageSize = 20;

  static const String _recentSearchesKey = 'RECENT_GROCERY_SEARCHES';
  Timer? _debounce;
  CancelToken? _activeCancelToken;
  int _searchSeq = 0;

  @override
  void onInit() {
    super.onInit();
    _loadRecentSearches();
    performSearch();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _activeCancelToken?.cancel('TSearchController closed');
    searchTextController.dispose();
    super.onClose();
  }

  void _loadRecentSearches() {
    try {
      final stored = GetStorage().read(_recentSearchesKey);
      if (stored is List) {
        recentSearches.assignAll(stored.map((e) => e.toString()).toList());
      }
    } catch (_) {}
  }

  void _saveRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    recentSearches.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    recentSearches.insert(0, trimmed);
    if (recentSearches.length > 6) {
      recentSearches.removeRange(6, recentSearches.length);
    }
    try {
      GetStorage().write(_recentSearchesKey, recentSearches.toList());
    } catch (_) {}
  }

  String? _mapSortParam(String sortLabel) {
    switch (sortLabel) {
      case 'Lower Price':
        return 'price_asc';
      case 'Higher Price':
        return 'price_desc';
      case 'Name':
        return 'name';
      case 'Sale':
        return 'sale';
      default:
        return 'popular';
    }
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppEnv.searchDebounce, () {
      performSearch(value);
    });
  }

  Future<void> performSearch([String? overrideQuery]) async {
    if (overrideQuery != null && searchTextController.text != overrideQuery) {
      searchTextController.text = overrideQuery;
    }

    final query = searchTextController.text.trim();
    searchQuery.value = query;
    if (query.isNotEmpty) {
      _saveRecentSearch(query);
    }

    _activeCancelToken?.cancel('Superseded by newer search');
    final token = CancelToken();
    _activeCancelToken = token;
    final requestSeq = ++_searchSeq;
    currentPage.value = 1;
    hasError.value = false;
    errorMessage.value = '';

    try {
      isLoading.value = true;
      final results = await _repository.searchProducts(
        query: query,
        categoryId: selectedCategoryId.value.isEmpty
            ? null
            : selectedCategoryId.value,
        sort: _mapSortParam(selectedSort.value),
        page: 1,
        limit: _pageSize,
        cancelToken: token,
      );
      if (!token.isCancelled && requestSeq == _searchSeq) {
        searchResults.assignAll(results);
        hasMore.value = results.length >= _pageSize;
      }
    } catch (e) {
      if (!token.isCancelled && requestSeq == _searchSeq) {
        hasError.value = true;
        errorMessage.value = e.toString();
      }
    } finally {
      if (!token.isCancelled && requestSeq == _searchSeq) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadNextPage() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      final results = await _repository.searchProducts(
        query: searchQuery.value,
        categoryId: selectedCategoryId.value.isEmpty
            ? null
            : selectedCategoryId.value,
        sort: _mapSortParam(selectedSort.value),
        page: nextPage,
        limit: _pageSize,
        cancelToken: _activeCancelToken,
      );
      currentPage.value = nextPage;
      searchResults.addAll(results);
      hasMore.value = results.length >= _pageSize;
    } catch (_) {
      // Preserve loaded items on transient pagination error.
    } finally {
      isLoadingMore.value = false;
    }
  }

  void selectCategory(String categoryId) {
    selectedCategoryId.value =
        selectedCategoryId.value == categoryId ? '' : categoryId;
    performSearch();
  }

  void selectSort(String sortLabel) {
    selectedSort.value = sortLabel;
    performSearch();
  }

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
    selectedCategoryId.value = '';
    performSearch();
  }
}
