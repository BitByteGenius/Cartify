import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/product_detail_repository.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Production GetX controller powering the Next-Gen Dynamic Product Details Page.
class ProductDetailController extends GetxController {
  ProductDetailController({
    required this.seedProduct,
    this.initialVariantId,
    ProductDetailRepository? repository,
  }) : _repository = repository ?? ProductDetailRepositoryProvider.create();

  final ProductModel seedProduct;
  final String? initialVariantId;
  final ProductDetailRepository _repository;

  final Rxn<ProductDetailModel> detail = Rxn<ProductDetailModel>();
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<VariantUnitMode> selectedUnitMode = Rxn<VariantUnitMode>();
  final Rxn<ProductVariantModel> selectedVariant = Rxn<ProductVariantModel>();
  final RxDouble customQuantityMultiplier = 1.0.obs;
  final RxInt activeGalleryIndex = 0.obs;

  final RxBool recsLoading = false.obs;
  final RxList<ProductModel> topInCategoryProducts = <ProductModel>[].obs;
  final RxList<ProductModel> peopleAlsoBoughtProducts = <ProductModel>[].obs;

  final RxBool reviewsLoading = false.obs;
  final RxString reviewsError = ''.obs;
  final Rx<ProductReviewsSummary> reviewsSummary =
      ProductReviewsSummary.empty.obs;
  final RxString activeReviewFilter = 'all'.obs;
  final RxString activeReviewSort = 'helpful'.obs;
  final RxnInt selectedStarFilter = RxnInt();
  final RxBool isSubmittingReview = false.obs;

  final RxSet<String> notifiedVariantIds = <String>{}.obs;

  CancelToken? _mainToken;
  CancelToken? _reviewsToken;

  @override
  void onInit() {
    super.onInit();
    final syncSnapshot = _repository.getCachedDetailSync(
      seedProduct.id,
      seedProduct: seedProduct,
    );
    if (syncSnapshot != null) {
      _applyDetail(syncSnapshot);
      isLoading.value = false;
      _loadRecommendations(seedProduct.id);
      _loadReviews(seedProduct.id);
    } else {
      loadProduct();
    }
  }

  CancelToken _resetMainToken() {
    if (_mainToken != null && !(_mainToken!.isCancelled)) {
      _mainToken!.cancel('Superseded by newer PDP request');
    }
    _mainToken = CancelToken();
    return _mainToken!;
  }

  Future<void> loadProduct({bool forceRefresh = false}) async {
    final token = _resetMainToken();
    isLoading.value = detail.value == null;
    hasError.value = false;
    errorMessage.value = '';

    try {
      final fetched = await _repository.fetchProductDetail(
        seedProduct.id,
        variantId: initialVariantId,
        seedProduct: seedProduct,
        forceRefresh: forceRefresh,
        cancelToken: token,
      );
      if (token.isCancelled) return;
      _applyDetail(fetched);
      await Future.wait([
        _loadRecommendations(seedProduct.id, cancelToken: token),
        _loadReviews(seedProduct.id),
      ]);
    } catch (e) {
      if (token.isCancelled) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (!token.isCancelled) {
        isLoading.value = false;
      }
    }
  }

  void _applyDetail(ProductDetailModel model) {
    detail.value = model;
    if (model.ratingSummary.reviews.isNotEmpty ||
        model.ratingSummary.totalRatings > 0) {
      reviewsSummary.value = model.ratingSummary;
    }

    if (model.variants.isNotEmpty) {
      ProductVariantModel chosen = model.variants.firstWhere(
        (v) => v.isBestValue && v.inStock,
        orElse: () => model.variants.firstWhere(
          (v) => v.inStock,
          orElse: () => model.variants.first,
        ),
      );
      if (initialVariantId != null && initialVariantId!.isNotEmpty) {
        final matched = model.variants.firstWhereOrNull(
          (v) => v.variantId == initialVariantId,
        );
        if (matched != null) chosen = matched;
      } else {
        final seedMatched = model.variants.firstWhereOrNull(
          (v) => v.variantId == seedProduct.id,
        );
        if (seedMatched != null) chosen = seedMatched;
      }
      selectedUnitMode.value = chosen.unitMode;
      selectedVariant.value = chosen;
      customQuantityMultiplier.value = chosen.allowCustomStep
          ? chosen.minQty
          : 1.0;
    }
  }

  Future<void> _loadRecommendations(
    String productId, {
    CancelToken? cancelToken,
  }) async {
    recsLoading.value = true;
    try {
      final topFuture = _repository.fetchRecommendations(
        productId,
        type: 'top_in_category',
        limit: 10,
        cancelToken: cancelToken,
      );
      final alsoFuture = _repository.fetchRecommendations(
        productId,
        type: 'people_also_bought',
        limit: 10,
        cancelToken: cancelToken,
      );
      final results = await Future.wait([topFuture, alsoFuture]);
      if (cancelToken?.isCancelled == true) return;
      topInCategoryProducts.assignAll(results[0]);
      peopleAlsoBoughtProducts.assignAll(results[1]);
    } catch (_) {
      // Independent sub-endpoint failure never blocks Buy Box.
    } finally {
      if (cancelToken?.isCancelled != true) {
        recsLoading.value = false;
      }
    }
  }

  Future<void> _loadReviews(
    String productId, {
    bool forceRefresh = false,
  }) async {
    if (_reviewsToken != null && !(_reviewsToken!.isCancelled)) {
      _reviewsToken!.cancel('Superseded by newer review filter');
    }
    final token = CancelToken();
    _reviewsToken = token;
    reviewsLoading.value = true;
    reviewsError.value = '';

    try {
      final fetched = await _repository.fetchReviews(
        productId,
        filter: activeReviewFilter.value,
        rating: selectedStarFilter.value,
        sort: activeReviewSort.value,
        forceRefresh: forceRefresh,
        cancelToken: token,
      );
      if (token.isCancelled) return;
      reviewsSummary.value = fetched;
    } catch (e) {
      if (token.isCancelled) return;
      reviewsError.value = e.toString();
    } finally {
      if (!token.isCancelled) {
        reviewsLoading.value = false;
      }
    }
  }

  List<VariantUnitMode> get availableUnitModes {
    final variants = detail.value?.variants ?? const [];
    final seen = <VariantUnitMode>{};
    final ordered = <VariantUnitMode>[];
    for (final v in variants) {
      if (seen.add(v.unitMode)) {
        ordered.add(v.unitMode);
      }
    }
    return ordered;
  }

  List<ProductVariantModel> get visibleVariants {
    final variants = detail.value?.variants ?? const [];
    final modes = availableUnitModes;
    if (modes.length <= 1 || selectedUnitMode.value == null) {
      return variants;
    }
    return variants
        .where((v) => v.unitMode == selectedUnitMode.value)
        .toList(growable: false);
  }

  List<ProductMediaItem> get activeMediaGallery {
    final variant = selectedVariant.value;
    final base = detail.value?.mediaGallery ?? const <ProductMediaItem>[];
    if (variant != null && variant.variantImages.isNotEmpty) {
      return [
        for (var i = 0; i < variant.variantImages.length; i++)
          ProductMediaItem(
            url: variant.variantImages[i],
            label: i < base.length ? base[i].label : '',
          ),
      ];
    }
    return base;
  }

  void selectUnitMode(VariantUnitMode mode) {
    if (selectedUnitMode.value == mode) return;
    selectedUnitMode.value = mode;
    final candidates = visibleVariants;
    if (candidates.isNotEmpty) {
      selectVariant(
        candidates.firstWhere(
          (v) => v.inStock,
          orElse: () => candidates.first,
        ),
      );
    }
  }

  void selectVariant(ProductVariantModel variant) {
    selectedVariant.value = variant;
    selectedUnitMode.value = variant.unitMode;
    customQuantityMultiplier.value =
        variant.allowCustomStep ? variant.minQty : 1.0;
    activeGalleryIndex.value = 0;
  }

  void incrementCustomStep() {
    final v = selectedVariant.value;
    if (v == null || !v.allowCustomStep) return;
    final next = (customQuantityMultiplier.value + v.qtyStep)
        .clamp(v.minQty, v.maxQty);
    customQuantityMultiplier.value = double.parse(next.toStringAsFixed(2));
  }

  void decrementCustomStep() {
    final v = selectedVariant.value;
    if (v == null || !v.allowCustomStep) return;
    final next = (customQuantityMultiplier.value - v.qtyStep)
        .clamp(v.minQty, v.maxQty);
    customQuantityMultiplier.value = double.parse(next.toStringAsFixed(2));
  }

  double get effectiveUnitPrice {
    final v = selectedVariant.value;
    if (v == null) {
      return (seedProduct.salePrice ?? 0) > 0
          ? seedProduct.salePrice!
          : seedProduct.price;
    }
    if (v.allowCustomStep && v.minQty > 0) {
      return double.parse(
        (v.price * (customQuantityMultiplier.value / v.minQty)).toStringAsFixed(0),
      );
    }
    return v.price;
  }

  double get effectiveMrpPrice {
    final v = selectedVariant.value;
    if (v == null) return seedProduct.price;
    if (v.allowCustomStep && v.minQty > 0) {
      return double.parse(
        (v.mrp * (customQuantityMultiplier.value / v.minQty)).toStringAsFixed(0),
      );
    }
    return v.mrp;
  }

  int get effectiveDiscountPercent {
    final sell = effectiveUnitPrice;
    final mrp = effectiveMrpPrice;
    if (mrp > sell && mrp > 0) {
      return (((mrp - sell) / mrp) * 100).round();
    }
    return selectedVariant.value?.discountPercent ?? 0;
  }

  String effectiveUnitComparisonLabel(String currencySymbol) {
    final v = selectedVariant.value;
    if (v == null) return '';
    return v.resolvedUnitPriceLabel(currencySymbol: currencySymbol);
  }

  String get effectiveHeroBadgeText {
    final d = effectiveDiscountPercent;
    final labels = detail.value?.uiLabels;
    if (d > 0) {
      return '$d${labels?.offSuffix ?? '% OFF'}';
    }
    return detail.value?.heroBadgeText ?? '';
  }

  String get effectiveVariantId => selectedVariant.value?.variantId ?? '';

  String get effectiveVariantLabel {
    final v = selectedVariant.value;
    if (v == null) return '';
    if (v.allowCustomStep) {
      final qtyStr = customQuantityMultiplier.value % 1 == 0
          ? customQuantityMultiplier.value.toInt().toString()
          : customQuantityMultiplier.value.toStringAsFixed(2);
      return '$qtyStr ${v.netQuantityUnit}';
    }
    return v.displayLabel;
  }

  void addSelectedToCart() {
    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    final v = selectedVariant.value;
    final label = effectiveVariantLabel;
    cart.addToCart(
      seedProduct,
      quantity: 1,
      variationId: v?.variantId ?? '',
      selectedVariation: label.isNotEmpty ? {'Pack': label} : null,
      image: activeMediaGallery.isNotEmpty
          ? activeMediaGallery.first.url
          : seedProduct.thumbnail,
      overridePrice: effectiveUnitPrice,
      showToast: false,
    );
  }

  void decrementSelectedFromCart() {
    if (!Get.isRegistered<CartController>()) return;
    CartController.instance.decrementVariantQuantity(
      seedProduct.id,
      effectiveVariantId,
    );
  }

  void addBundleToCart(ProductBundleOffer bundle) {
    final cart = Get.isRegistered<CartController>()
        ? CartController.instance
        : Get.put(CartController());
    for (final item in bundle.items) {
      cart.addToCart(item, quantity: 1, showToast: false);
    }
    TLoaders.customToast(message: '${bundle.title} added');
  }

  Future<void> toggleWishlist() async {
    final wishlistCtrl = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final currentlyFav = wishlistCtrl.isFavourite(seedProduct.id);
    final nextState = !currentlyFav;

    await wishlistCtrl.toggleFavorite(seedProduct.id);
    try {
      await _repository.toggleWishlist(
        productId: seedProduct.id,
        targetWishlisted: nextState,
      );
    } catch (e) {
      // Roll back optimistic state on API error
      if (wishlistCtrl.isFavourite(seedProduct.id) == nextState) {
        await wishlistCtrl.toggleFavorite(seedProduct.id);
      }
      TLoaders.warningSnackBar(title: 'Wishlist', message: e.toString());
    }
  }

  Future<void> requestNotifyMe() async {
    final variantId = effectiveVariantId;
    if (variantId.isEmpty) return;
    notifiedVariantIds.add(variantId);
    try {
      await _repository.requestNotifyMe(
        productId: seedProduct.id,
        variantId: variantId,
      );
    } catch (e) {
      notifiedVariantIds.remove(variantId);
      TLoaders.warningSnackBar(title: 'Notify Me', message: e.toString());
    }
  }

  void selectReviewChip(ReviewFilterChipOption chip) {
    if (chip.filterType == 'sort') {
      activeReviewSort.value = chip.key;
    } else if (chip.filterType == 'rating') {
      final star = int.tryParse(chip.key.replaceAll('star_', ''));
      selectedStarFilter.value =
          selectedStarFilter.value == star ? null : star;
    } else {
      activeReviewFilter.value = chip.key;
      if (chip.key == 'all') {
        selectedStarFilter.value = null;
      }
    }
    _loadReviews(seedProduct.id, forceRefresh: true);
  }

  Future<void> toggleHelpfulVote(ProductReviewModel review) async {
    final prevHelpful = review.isHelpfulByMe;
    final currentReviews = reviewsSummary.value.reviews.toList();
    final idx = currentReviews.indexWhere((r) => r.id == review.id);
    if (idx < 0) return;

    final optimisticCount =
        (review.helpfulCount + (prevHelpful ? -1 : 1)).clamp(0, 99999);
    currentReviews[idx] = review.copyWith(
      isHelpfulByMe: !prevHelpful,
      helpfulCount: optimisticCount,
    );
    reviewsSummary.value = reviewsSummary.value.copyWith(reviews: currentReviews);

    try {
      await _repository.toggleHelpfulVote(
        review.id,
        currentlyHelpful: prevHelpful,
      );
    } catch (_) {
      final rollback = reviewsSummary.value.reviews.toList();
      final rbIdx = rollback.indexWhere((r) => r.id == review.id);
      if (rbIdx >= 0) {
        rollback[rbIdx] = review;
        reviewsSummary.value = reviewsSummary.value.copyWith(reviews: rollback);
      }
    }
  }

  Future<bool> submitReview({
    required double rating,
    required String comment,
    List<String> mediaPaths = const [],
  }) async {
    if (isSubmittingReview.value) return false;
    isSubmittingReview.value = true;
    try {
      await _repository.submitReview(
        productId: seedProduct.id,
        rating: rating,
        comment: comment,
        mediaPaths: mediaPaths,
        boughtVariantLabel: effectiveVariantLabel,
      );
      await _loadReviews(seedProduct.id, forceRefresh: true);
      return true;
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Review', message: e.toString());
      return false;
    } finally {
      isSubmittingReview.value = false;
    }
  }

  @override
  void onClose() {
    if (_mainToken != null && !(_mainToken!.isCancelled)) {
      _mainToken!.cancel('ProductDetailController disposed');
    }
    if (_reviewsToken != null && !(_reviewsToken!.isCancelled)) {
      _reviewsToken!.cancel('ProductDetailController disposed');
    }
    super.onClose();
  }
}
