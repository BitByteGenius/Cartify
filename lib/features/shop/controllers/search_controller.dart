import 'package:cartify/data/repositories/product_repository.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TSearchController extends GetxController {
  static TSearchController get instance => Get.find();

  final TextEditingController searchTextController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxString selectedSort = 'Popularity'.obs;
  final RxBool isLoading = false.obs;
  final RxList<ProductModel> searchResults = <ProductModel>[].obs;
  final RxList<String> recentSearches = <String>[].obs;

  static const String _recentSearchesKey = 'RECENT_GROCERY_SEARCHES';

  @override
  void onInit() {
    super.onInit();
    _loadRecentSearches();
    performSearch();
  }

  @override
  void onClose() {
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
    recentSearches.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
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

  Future<void> performSearch([String? overrideQuery]) async {
    if (overrideQuery != null) {
      searchTextController.text = overrideQuery;
      searchQuery.value = overrideQuery;
    }

    final query = searchTextController.text.trim();
    searchQuery.value = query;
    if (query.isNotEmpty) {
      _saveRecentSearch(query);
    }

    try {
      isLoading.value = true;
      final repo = Get.isRegistered<ProductRepository>()
          ? ProductRepository.instance
          : Get.put(ProductRepository());

      final results = await repo.getAllProducts(
        search: query.isEmpty ? null : query,
        categoryId: selectedCategoryId.value.isEmpty
            ? null
            : selectedCategoryId.value,
        sort: _mapSortParam(selectedSort.value),
        limit: 50,
      );
      searchResults.assignAll(results);
    } finally {
      isLoading.value = false;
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
