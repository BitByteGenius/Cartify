import 'dart:async';

import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/wishlist_repository.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WishlistCategoryChip {
  const WishlistCategoryChip({
    required this.categoryId,
    required this.label,
  });

  final String categoryId;
  final String label;
}

class WishlistController extends GetxController {
  WishlistController({WishlistRepository? repository})
      : _repository = repository ?? WishlistRepositoryProvider.create();

  static WishlistController get instance => Get.find();

  final WishlistRepository _repository;

  /// Legacy reactive favorites map kept synced so existing heart icons across
  /// Home, Category Listing, PDP & BrandScreen continue working seamlessly.
  final RxMap<String, bool> favorites = <String, bool>{}.obs;

  // Smart Lists Hub reactive state (read strictly in fine-grained Obx leaves)
  final RxList<WishlistCollectionModel> collections =
      <WishlistCollectionModel>[].obs;
  final RxList<WishlistItemModel> items = <WishlistItemModel>[].obs;
  final RxList<WishlistItemModel> buyAgainItems = <WishlistItemModel>[].obs;
  final RxList<WishlistItemModel> pairedItems = <WishlistItemModel>[].obs;
  final Rx<WishlistSummaryModel> summary = const WishlistSummaryModel().obs;
  final Rx<WishlistUiLabels> uiLabels = const WishlistUiLabels().obs;
  final RxList<WishlistSortOption> sortOptions = <WishlistSortOption>[].obs;

  final RxString selectedCollectionId = 'all'.obs;
  final RxSet<String> activeFilterKeys = <String>{}.obs;
  final RxString activeCategoryId = ''.obs;
  final RxString activeSortKey = 'recent'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchExpanded = false.obs;
  final RxBool isGridView = true.obs;
  final RxBool isSelectMode = false.obs;
  final RxSet<String> selectedProductIds = <String>{}.obs;
  final RxSet<String> notifiedProductIds = <String>{}.obs;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshingItems = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = false.obs;

  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  String _nextCursor = '';
  int _querySeq = 0;
  Timer? _searchDebounce;
  CancelToken? _activeCancelToken;
  DateTime? _lastLoadedAt;
  bool _hubInitialized = false;

  static const Duration _hubCacheTtl = Duration(seconds: 90);

  @override
  void onInit() {
    super.onInit();
    _loadSavedIdsFromStorage();
    loadHub();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _activeCancelToken?.cancel('controller_disposed');
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  void _loadSavedIdsFromStorage() {
    final savedIds = THiveStorage.getWishlist();
    for (final id in savedIds) {
      if (id.isNotEmpty) {
        favorites[id] = true;
      }
    }
  }

  Future<void> ensureHubLoaded() async {
    final now = DateTime.now();
    if (_hubInitialized &&
        _lastLoadedAt != null &&
        now.difference(_lastLoadedAt!) < _hubCacheTtl) {
      return;
    }
    await loadHub();
  }

  Future<void> loadHub({bool forceRefresh = false}) async {
    final seq = ++_querySeq;
    _activeCancelToken?.cancel('superseded');
    final token = CancelToken();
    _activeCancelToken = token;

    if (!_hubInitialized || items.isEmpty) {
      isLoading.value = true;
    } else {
      isRefreshingItems.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final res = await _repository.fetchHubFeed(
        collectionId: selectedCollectionId.value,
        filterKeys: Set<String>.from(activeFilterKeys),
        sortKey: activeSortKey.value,
        categoryId: activeCategoryId.value,
        query: searchQuery.value,
        limit: 20,
        forceRefresh: forceRefresh,
        cancelToken: token,
      );
      if (seq != _querySeq || isClosed) return;

      collections.assignAll(res.collections);
      items.assignAll(res.items);
      summary.value = res.summary;
      uiLabels.value = res.uiLabels;
      sortOptions.assignAll(res.sortOptions);
      buyAgainItems.assignAll(res.buyAgain);
      pairedItems.assignAll(res.pairedWithSaved);
      _nextCursor = res.nextCursor;
      hasMore.value = res.hasMore;
      _syncFavoritesFromHub(res.items);

      _hubInitialized = true;
      _lastLoadedAt = DateTime.now();
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel || seq != _querySeq || isClosed) {
        return;
      }
      hasError.value = true;
      errorMessage.value = e.message ?? 'Unable to load wishlist';
    } catch (e) {
      if (seq != _querySeq || isClosed) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (seq == _querySeq && !isClosed) {
        isLoading.value = false;
        isRefreshingItems.value = false;
      }
    }
  }

  Future<void> _reloadFilteredItems() async {
    final seq = ++_querySeq;
    _activeCancelToken?.cancel('superseded');
    final token = CancelToken();
    _activeCancelToken = token;

    isRefreshingItems.value = true;
    hasError.value = false;

    try {
      final page = await _repository.fetchItemsPage(
        collectionId: selectedCollectionId.value,
        filterKeys: Set<String>.from(activeFilterKeys),
        sortKey: activeSortKey.value,
        categoryId: activeCategoryId.value,
        query: searchQuery.value,
        limit: 20,
        cancelToken: token,
      );
      if (seq != _querySeq || isClosed) return;

      items.assignAll(page.items);
      summary.value = page.summary;
      _nextCursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel || seq != _querySeq || isClosed) {
        return;
      }
      hasError.value = true;
      errorMessage.value = e.message ?? 'Unable to filter wishlist';
    } catch (e) {
      if (seq != _querySeq || isClosed) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (seq == _querySeq && !isClosed) {
        isRefreshingItems.value = false;
      }
    }
  }

  Future<void> loadMoreItems() async {
    if (isLoadingMore.value || !hasMore.value || _nextCursor.isEmpty) return;
    isLoadingMore.value = true;
    try {
      final page = await _repository.fetchItemsPage(
        collectionId: selectedCollectionId.value,
        filterKeys: Set<String>.from(activeFilterKeys),
        sortKey: activeSortKey.value,
        categoryId: activeCategoryId.value,
        query: searchQuery.value,
        cursor: _nextCursor,
        limit: 20,
      );
      if (isClosed) return;
      if (page.items.isNotEmpty) {
        items.addAll(page.items);
      }
      _nextCursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } catch (_) {
      // Non-fatal pagination failure; user can scroll to retry.
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }

  void _syncFavoritesFromHub(List<WishlistItemModel> hubItems) {
    if (selectedCollectionId.value != 'all' ||
        activeFilterKeys.isNotEmpty ||
        activeCategoryId.value.isNotEmpty ||
        searchQuery.value.isNotEmpty) {
      return;
    }
    for (final it in hubItems) {
      favorites[it.productId] = true;
    }
  }

  bool isFavourite(String productId) => favorites[productId] ?? false;

  Future<void> toggleFavorite(
    String productId, {
    WishlistItemModel? seedItem,
    bool showToast = true,
  }) async {
    if (productId.isEmpty) return;
    final wasSaved = isFavourite(productId);
    final nextSaved = !wasSaved;

    WishlistItemModel? removedBackup;
    int removedIndex = -1;

    if (wasSaved) {
      favorites.remove(productId);
      removedIndex = items.indexWhere((e) => e.productId == productId);
      if (removedIndex >= 0) {
        removedBackup = items.removeAt(removedIndex);
        summary.value = WishlistSummaryModel.fromItems(items);
      }
      selectedProductIds.remove(productId);
    } else {
      favorites[productId] = true;
      final resolvedSeed = seedItem ?? _buildSeedFromCatalog(productId);
      if (resolvedSeed != null &&
          !items.any((e) => e.productId == productId)) {
        items.insert(0, resolvedSeed);
        summary.value = WishlistSummaryModel.fromItems(items);
      }
    }

    await _persistWishlist();

    try {
      await _repository.toggleWishlist(
        productId,
        save: nextSaved,
        seedItem: seedItem ?? _buildSeedFromCatalog(productId),
      );
      await _refreshCollectionsSilent();
      if (showToast) {
        TLoaders.customToast(
          message: nextSaved
              ? 'Saved to your wishlist.'
              : 'Removed from your wishlist.',
        );
      }
    } catch (_) {
      // Optimistic rollback on network error.
      if (wasSaved) {
        favorites[productId] = true;
        if (removedBackup != null &&
            !items.any((e) => e.productId == productId)) {
          final safeIdx = removedIndex.clamp(0, items.length);
          items.insert(safeIdx, removedBackup);
          summary.value = WishlistSummaryModel.fromItems(items);
        }
      } else {
        favorites.remove(productId);
        items.removeWhere((e) => e.productId == productId);
        summary.value = WishlistSummaryModel.fromItems(items);
      }
      await _persistWishlist();
      TLoaders.warningSnackBar(
        title: 'Wishlist Sync',
        message: 'Could not update wishlist. Reverted.',
      );
    }
  }

  /// Removes [item] optimistically and returns an undo closure that restores
  /// both local state and backend repository cleanly.
  Future<void> removeItemOptimistic(WishlistItemModel item) async {
    await toggleFavorite(item.productId, showToast: false);
  }

  Future<void> restoreRemovedItem(WishlistItemModel item) async {
    if (isFavourite(item.productId)) return;
    await toggleFavorite(item.productId, seedItem: item, showToast: false);
  }

  WishlistItemModel? _buildSeedFromCatalog(String productId) {
    final fromSuggestions = [...buyAgainItems, ...pairedItems]
        .where((e) => e.productId == productId)
        .firstOrNull;
    if (fromSuggestions != null) return fromSuggestions;

    if (!Get.isRegistered<ProductController>()) return null;
    final pc = ProductController.instance;
    final match = [...pc.featuredProducts, ...pc.allProducts]
        .where((p) => p.id == productId)
        .firstOrNull;
    if (match == null) return null;

    final firstVar = (match.productVariations ?? []).isNotEmpty
        ? match.productVariations!.first
        : null;
    final price = firstVar != null
        ? (firstVar.salePrice > 0 ? firstVar.salePrice : firstVar.price)
        : ((match.salePrice ?? 0) > 0 ? match.salePrice! : match.price);
    final mrp = firstVar != null ? firstVar.price : match.price;
    final effectiveMrp = mrp >= price ? mrp : price;
    final disc = effectiveMrp > price && effectiveMrp > 0
        ? (((effectiveMrp - price) / effectiveMrp) * 100).round()
        : 0;
    final label = firstVar != null && firstVar.attributeValues.isNotEmpty
        ? firstVar.attributeValues.values.first
        : '1 pack';

    return WishlistItemModel(
      productId: match.id,
      brandId: match.brand?.id ?? 'farmtobucket',
      brandName: match.brand?.name ?? 'FarmToBucket Fresh',
      brandVerified: true,
      brandLogoUrl: match.brand?.image ?? '',
      title: match.title,
      categoryId: match.categoryId ?? '',
      categoryLabel: '',
      imageUrl: match.thumbnail,
      savedAt: DateTime.now(),
      savedAtPrice: price,
      selectedVariant: WishlistVariantModel(
        variantId: firstVar?.id ?? '${match.id}_def',
        label: label,
        price: price,
        mrp: effectiveMrp,
        discountPercent: disc,
        unitSalePriceLabel: '',
        stockCount: match.stock,
        inStock: match.stock > 0,
        imageUrl: match.thumbnail,
        formattedPrice: formatWishlistCurrency(price),
        formattedMrp: formatWishlistCurrency(effectiveMrp),
      ),
      collectionIds: const ['all'],
    );
  }

  Future<void> _refreshCollectionsSilent() async {
    try {
      final updated = await _repository.fetchCollections(forceRefresh: true);
      if (!isClosed) {
        collections.assignAll(updated);
      }
    } catch (_) {}
  }

  void selectCollection(String collectionId) {
    if (selectedCollectionId.value == collectionId) return;
    selectedCollectionId.value = collectionId;
    _reloadFilteredItems();
  }

  void toggleFilterKey(String key) {
    if (activeFilterKeys.contains(key)) {
      activeFilterKeys.remove(key);
    } else {
      activeFilterKeys.add(key);
    }
    _reloadFilteredItems();
  }

  void selectCategory(String categoryId) {
    activeCategoryId.value =
        activeCategoryId.value == categoryId ? '' : categoryId;
    _reloadFilteredItems();
  }

  void selectSortKey(String sortKey) {
    if (activeSortKey.value == sortKey) return;
    activeSortKey.value = sortKey;
    _reloadFilteredItems();
  }

  void toggleSearchBar() {
    final next = !isSearchExpanded.value;
    isSearchExpanded.value = next;
    if (next) {
      Future.microtask(() {
        if (!isClosed) searchFocusNode.requestFocus();
      });
    } else {
      searchTextController.clear();
      if (searchQuery.value.isNotEmpty) {
        searchQuery.value = '';
        _reloadFilteredItems();
      }
      searchFocusNode.unfocus();
    }
  }

  void onSearchChanged(String raw) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      if (isClosed) return;
      final trimmed = raw.trim();
      if (searchQuery.value == trimmed) return;
      searchQuery.value = trimmed;
      _reloadFilteredItems();
    });
  }

  void clearFiltersAndSearch() {
    activeFilterKeys.clear();
    activeCategoryId.value = '';
    searchTextController.clear();
    searchQuery.value = '';
    _reloadFilteredItems();
  }

  void toggleViewMode() {
    isGridView.value = !isGridView.value;
  }

  void toggleSelectMode([bool? explicit]) {
    final next = explicit ?? !isSelectMode.value;
    isSelectMode.value = next;
    if (!next) {
      selectedProductIds.clear();
    }
  }

  void toggleItemSelected(String productId) {
    if (selectedProductIds.contains(productId)) {
      selectedProductIds.remove(productId);
    } else {
      selectedProductIds.add(productId);
    }
  }

  void switchItemVariant(String productId, WishlistVariantModel variant) {
    final idx = items.indexWhere((e) => e.productId == productId);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(selectedVariant: variant);
    summary.value = WishlistSummaryModel.fromItems(items);
  }

  void updateItemNote(String productId, String note) {
    final idx = items.indexWhere((e) => e.productId == productId);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(optionalNote: note.trim());
  }

  Future<void> createCollection({
    required String name,
    required String iconKey,
    required Color accentColor,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final created = await _repository.createCollection(
      name: trimmed,
      iconKey: iconKey,
      accentColor: accentColor,
    );
    collections.add(created);
    selectedCollectionId.value = created.id;
    _reloadFilteredItems();
  }

  Future<void> renameCollection({
    required String collectionId,
    required String name,
    String? iconKey,
    Color? accentColor,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final updated = await _repository.renameCollection(
      collectionId: collectionId,
      name: trimmed,
      iconKey: iconKey,
      accentColor: accentColor,
    );
    final idx = collections.indexWhere((c) => c.id == collectionId);
    if (idx >= 0) collections[idx] = updated;
  }

  Future<void> deleteCollection(String collectionId) async {
    await _repository.deleteCollection(collectionId);
    collections.removeWhere((c) => c.id == collectionId && !c.isSystem);
    if (selectedCollectionId.value == collectionId) {
      selectedCollectionId.value = 'all';
    }
    await _reloadFilteredItems();
  }

  Future<void> moveItemsToCollections({
    required List<String> productIds,
    required List<String> targetCollectionIds,
  }) async {
    await _repository.moveItemsToCollections(
      productIds: productIds,
      targetCollectionIds: targetCollectionIds,
    );
    final nextCols = <String>{'all', ...targetCollectionIds}.toList();
    final idSet = productIds.toSet();
    for (var i = 0; i < items.length; i++) {
      if (idSet.contains(items[i].productId)) {
        items[i] = items[i].copyWith(collectionIds: nextCols);
      }
    }
    await _refreshCollectionsSilent();
    toggleSelectMode(false);
    await _reloadFilteredItems();
  }

  Future<int> bulkAddToCart({bool selectedOnly = false}) async {
    final targets = selectedOnly
        ? items
            .where((e) => selectedProductIds.contains(e.productId))
            .toList(growable: false)
        : items.toList(growable: false);

    final inStockTargets =
        targets.where((e) => e.isInStock).toList(growable: false);
    if (inStockTargets.isEmpty) {
      TLoaders.customToast(message: 'No in-stock items to add right now.');
      return 0;
    }

    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());

    for (final item in inStockTargets) {
      cart.addToCart(
        item.toProductModel(),
        quantity: 1,
        variationId: item.selectedVariant.variantId,
        selectedVariation: {'Pack': item.selectedVariant.label},
        image: item.activeImage,
        overridePrice: item.selectedVariant.price,
        showToast: false,
      );
    }

    await _repository.bulkAddToCart(
      productIds: inStockTargets.map((e) => e.productId).toList(growable: false),
    );

    if (selectedOnly) {
      toggleSelectMode(false);
    }

    final skipped = targets.length - inStockTargets.length;
    final msg = skipped > 0
        ? 'Added ${inStockTargets.length} items to cart ($skipped out of stock skipped)'
        : 'Added ${inStockTargets.length} items to cart';
    TLoaders.customToast(message: msg);
    return inStockTargets.length;
  }

  Future<void> removeSelectedItems() async {
    final ids = selectedProductIds.toList(growable: false);
    for (final id in ids) {
      await toggleFavorite(id, showToast: false);
    }
    toggleSelectMode(false);
    TLoaders.customToast(message: '${ids.length} items removed from wishlist');
  }

  Future<void> notifyBackInStock(String productId) async {
    notifiedProductIds.add(productId);
    try {
      await _repository.notifyBackInStock(productId);
      TLoaders.customToast(message: "We'll alert you once back in stock!");
    } catch (_) {
      notifiedProductIds.remove(productId);
    }
  }

  Future<List<WishlistItemModel>> loadSwapAlternatives(
    WishlistItemModel item,
  ) =>
      _repository.fetchSwapAlternatives(item);

  Future<void> swapOutOfStockItem({
    required WishlistItemModel oldItem,
    required WishlistItemModel replacement,
  }) async {
    await toggleFavorite(oldItem.productId, showToast: false);
    await toggleFavorite(
      replacement.productId,
      seedItem: replacement.copyWith(collectionIds: oldItem.collectionIds),
      showToast: false,
    );
    TLoaders.customToast(message: 'Swapped with ${replacement.title}');
  }

  bool get hasActiveFiltersOrSearch =>
      activeFilterKeys.isNotEmpty ||
      activeCategoryId.value.isNotEmpty ||
      searchQuery.value.trim().isNotEmpty;

  List<WishlistCategoryChip> get availableCategories {
    final seen = <String, String>{};
    for (final item in items) {
      if (item.categoryId.isNotEmpty && item.categoryLabel.isNotEmpty) {
        seen.putIfAbsent(item.categoryId, () => item.categoryLabel);
      }
    }
    return seen.entries
        .map((e) => WishlistCategoryChip(categoryId: e.key, label: e.value))
        .toList(growable: false);
  }

  Future<void> _persistWishlist() async {
    final activeIds = favorites.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    await THiveStorage.saveWishlist(activeIds);
  }

  List<ProductModel> get favoriteProducts {
    final activeIds = favorites.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toSet();
    if (activeIds.isEmpty) return const [];

    if (items.isNotEmpty) {
      final matched = items
          .where((e) => activeIds.contains(e.productId))
          .map((e) => e.toProductModel())
          .toList();
      if (matched.isNotEmpty) return matched;
    }

    if (!Get.isRegistered<ProductController>()) return const [];
    final productController = ProductController.instance;
    final pool = <String, ProductModel>{};
    for (final p in productController.featuredProducts) {
      if (p.id.isNotEmpty) pool[p.id] = p;
    }
    for (final p in productController.allProducts) {
      if (p.id.isNotEmpty) pool[p.id] = p;
    }
    return activeIds
        .map((id) => pool[id])
        .whereType<ProductModel>()
        .toList();
  }
}
