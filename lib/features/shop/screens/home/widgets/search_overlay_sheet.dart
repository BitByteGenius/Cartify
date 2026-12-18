import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/search_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/voice_search_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/sub_category/sub_categories.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class SearchOverlaySheet extends StatefulWidget {
  const SearchOverlaySheet({
    super.key,
    this.onProductTap,
    this.onCategoryTap,
    this.startVoiceImmediately = false,
  });

  final ValueChanged<ProductModel>? onProductTap;
  final ValueChanged<CategoryModel>? onCategoryTap;
  final bool startVoiceImmediately;

  static Future<void> show(
    BuildContext context, {
    ValueChanged<ProductModel>? onProductTap,
    ValueChanged<CategoryModel>? onCategoryTap,
    bool startVoiceImmediately = false,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close search',
      barrierColor: Colors.black.withValues(alpha: 0.25),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, _) => Align(
        alignment: Alignment.topCenter,
        child: Material(
          color: Colors.transparent,
          child: SearchOverlaySheet(
            onProductTap: onProductTap,
            onCategoryTap: onCategoryTap,
            startVoiceImmediately: startVoiceImmediately,
          ),
        ),
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.14),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  @override
  State<SearchOverlaySheet> createState() => _SearchOverlaySheetState();
}

class _SearchOverlaySheetState extends State<SearchOverlaySheet> {
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final VoiceSearchController _voiceController;
  late final SearchRepository _searchRepository;
  Timer? _debounce;
  CancelToken? _activeSearchToken;

  String _query = '';
  bool _isLoading = false;
  bool _isFocused = true;
  List<ProductModel> _matchedProducts = const [];
  List<CategoryModel> _matchedCategories = const [];
  List<String> _popularSuggestions = const [];

  @override
  void initState() {
    super.initState();
    _searchRepository = SearchRepositoryProvider.create();
    _voiceController = Get.isRegistered<VoiceSearchController>()
        ? VoiceSearchController.instance
        : Get.put(VoiceSearchController());
    if (Get.isRegistered<AppConfigController>()) {
      _popularSuggestions =
          AppConfigController.instance.config.value.popularSearchQueries;
    }
    _loadSuggestions();
    _focusNode.addListener(_onFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      if (widget.startVoiceImmediately) {
        _toggleVoiceSearch();
      }
    });
  }

  Future<void> _loadSuggestions() async {
    try {
      final payload = await _searchRepository.fetchSuggestions();
      if (mounted && payload.popularQueries.isNotEmpty) {
        setState(() => _popularSuggestions = payload.popularQueries);
      }
    } catch (_) {}
  }

  void _onFocusChanged() {
    if (mounted && _isFocused != _focusNode.hasFocus) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _activeSearchToken?.cancel('SearchOverlaySheet disposed');
    _voiceController.stopListening();
    _focusNode.removeListener(_onFocusChanged);
    _queryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_voiceController.isListening.value) {
      await _voiceController.stopListening();
      return;
    }
    await _voiceController.startListening(
      onResult: (spokenText) {
        if (!mounted) return;
        _queryController.text = spokenText;
        _queryController.selection = TextSelection.collapsed(
          offset: spokenText.length,
        );
        _onQueryChanged(spokenText);
      },
    );
  }

  void _onQueryChanged(String value) {
    final trimmed = value.trim();
    setState(() => _query = trimmed);
    _debounce?.cancel();

    if (trimmed.isEmpty) {
      setState(() {
        _isLoading = false;
        _matchedProducts = const [];
        _matchedCategories = const [];
      });
      return;
    }

    _updateLocalMatches(trimmed);
    _debounce = Timer(AppEnv.searchDebounce, () {
      _fetchRemoteMatches(trimmed);
    });
  }

  void _updateLocalMatches(String query) {
    final lower = query.toLowerCase();

    final cats = Get.isRegistered<CategoryController>()
        ? CategoryController.instance.allCategories
            .where((c) => c.name.toLowerCase().contains(lower))
            .take(5)
            .toList()
        : <CategoryModel>[];

    final products = Get.isRegistered<ProductController>()
        ? ProductController.instance.catalogPool
            .where(
              (p) =>
                  p.title.toLowerCase().contains(lower) ||
                  (p.brand?.name.toLowerCase().contains(lower) ?? false) ||
                  (p.description?.toLowerCase().contains(lower) ?? false),
            )
            .take(15)
            .toList()
        : <ProductModel>[];

    setState(() {
      _matchedCategories = cats;
      _matchedProducts = products;
      _isLoading = products.isEmpty;
    });
  }

  Future<void> _fetchRemoteMatches(String query) async {
    _activeSearchToken?.cancel('Superseded by newer search query');
    final cancelToken = CancelToken();
    _activeSearchToken = cancelToken;

    try {
      if (!mounted) return;
      setState(() => _isLoading = true);
      final remote = await _searchRepository.searchProducts(
        query: query,
        limit: 20,
        cancelToken: cancelToken,
      );
      if (!mounted || cancelToken.isCancelled || _query != query) return;
      final lower = query.toLowerCase();
      final filteredRemote = remote.where(
        (p) =>
            p.title.toLowerCase().contains(lower) ||
            (p.brand?.name.toLowerCase().contains(lower) ?? false) ||
            (p.description?.toLowerCase().contains(lower) ?? false),
      );
      final mergedById = <String, ProductModel>{
        for (final p in _matchedProducts) p.id: p,
      };
      for (final p in filteredRemote) {
        mergedById.putIfAbsent(p.id, () => p);
      }
      if (mergedById.isNotEmpty || _matchedProducts.isEmpty) {
        setState(() => _matchedProducts = mergedById.values.take(20).toList());
      }
    } catch (_) {
      // Keep local matches cleanly when offline/test environment
    } finally {
      if (mounted && !cancelToken.isCancelled) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleCategorySelected(CategoryModel category) {
    Navigator.of(context).pop();
    if (widget.onCategoryTap != null) {
      widget.onCategoryTap!(category);
    } else {
      Get.to(() => SubCategoriesScreen(category: category));
    }
  }

  void _handleProductSelected(ProductModel product) {
    Navigator.of(context).pop();
    if (widget.onProductTap != null) {
      widget.onProductTap!(product);
    } else {
      Get.to(() => ProductDetailScreen(product: product));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : const Color(0xFFFFFFFF);
    final fieldFill =
        isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF4F5F7);
    final restingBorder = isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB);
    final focusedBorder =
        isDark ? AppColors.primaryLight : const Color(0xFFCBD5E1);
    final dividerColor = isDark ? AppColors.darkDivider : const Color(0xFFF0F0F0);
    final micDividerColor =
        isDark ? AppColors.darkBorder : const Color(0xFFE2E5EA);
    final appConfig = AppConfigController.orRegister.config.value;
    final hintText = appConfig.searchOverlayHint;
    final listeningText = appConfig.voiceListeningText;
    final popularTitle = appConfig.popularSearchesTitle;
    final maxResultsHeight = MediaQuery.of(context).size.height * 0.56;
    final hasQuery = _query.isNotEmpty;

    return Container(
      key: const Key('search_popup_overlay'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _CircularHeaderBackButton(
                          key: const Key('search_overlay_back_btn'),
                          isDark: isDark,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AnimatedContainer(
                            key: const Key('search_overlay_input_container'),
                            duration: const Duration(milliseconds: 160),
                            height: 46,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: fieldFill,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    _isFocused ? focusedBorder : restingBorder,
                                width: 1.0,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 14),
                                Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.darkBody
                                      : const Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      inputDecorationTheme:
                                          const InputDecorationTheme(
                                        filled: false,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                                    child: TextField(
                                      key: const Key('search_overlay_input'),
                                      controller: _queryController,
                                      focusNode: _focusNode,
                                      autofocus: true,
                                      maxLines: 1,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      textInputAction: TextInputAction.search,
                                      onChanged: _onQueryChanged,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w400,
                                            color: isDark
                                                ? AppColors.darkHeading
                                                : const Color(0xFF111827),
                                          ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        isCollapsed: true,
                                        filled: false,
                                        fillColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        hintText: hintText,
                                        hintStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: isDark
                                                  ? AppColors.darkHint
                                                  : const Color(0xFF8A94A6),
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w400,
                                            ),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        errorBorder: InputBorder.none,
                                        disabledBorder: InputBorder.none,
                                        focusedErrorBorder: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (hasQuery)
                                  SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: IconButton(
                                      key: const Key('search_overlay_clear_btn'),
                                      padding: EdgeInsets.zero,
                                      splashRadius: 18,
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: isDark
                                            ? AppColors.darkBody
                                            : const Color(0xFF6B7280),
                                      ),
                                      onPressed: () {
                                        _queryController.clear();
                                        _onQueryChanged('');
                                      },
                                    ),
                                  )
                                else ...[
                                  Container(
                                    key: const Key('search_overlay_mic_divider'),
                                    width: 1,
                                    height: 20,
                                    color: micDividerColor,
                                  ),
                                  Obx(() {
                                    final listening =
                                        _voiceController.isListening.value;
                                    return Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        key: const Key('search_overlay_mic_btn'),
                                        customBorder: const CircleBorder(),
                                        onTap: _toggleVoiceSearch,
                                        child: SizedBox(
                                          width: 40,
                                          height: 40,
                                          child: Center(
                                            child: Icon(
                                              listening
                                                  ? Icons.mic_rounded
                                                  : Icons.mic_none_rounded,
                                              size: 20,
                                              color: listening
                                                  ? AppColors.primary
                                                  : (isDark
                                                      ? AppColors.darkBody
                                                      : const Color(
                                                          0xFF4B5563,
                                                        )),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Subtle Voice Listening Feedback Banner
                    Obx(() {
                      final listening = _voiceController.isListening.value;
                      final feedback = _voiceController.feedbackMessage.value;
                      if (!listening && feedback.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
                          key: const Key('search_voice_feedback'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: listening
                                ? AppColors.primary.withValues(alpha: 0.08)
                                : fieldFill,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                listening
                                    ? Icons.graphic_eq_rounded
                                    : Icons.info_outline_rounded,
                                size: 17,
                                color: listening
                                    ? AppColors.primary
                                    : const Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  listening
                                      ? listeningText
                                      : feedback,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: listening
                                            ? AppColors.primary
                                            : (isDark
                                                ? AppColors.darkBody
                                                : const Color(0xFF4B5563)),
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                              if (listening)
                                InkWell(
                                  onTap: _voiceController.stopListening,
                                  child: Text(
                                    'Stop',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (hasQuery) ...[
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxResultsHeight),
                        child: _buildResultsContent(
                          context,
                          isDark,
                          dividerColor,
                          maxResultsHeight,
                        ),
                      ),
                    ] else if (_popularSuggestions.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        popularTitle,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isDark
                                  ? AppColors.darkHint
                                  : const Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildMinimalSuggestions(context, isDark, dividerColor),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimalSuggestions(
    BuildContext context,
    bool isDark,
    Color dividerColor,
  ) {
    final suggestions = _popularSuggestions;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < suggestions.length; i++) ...[
          InkWell(
            onTap: () {
              _queryController.text = suggestions[i];
              _onQueryChanged(suggestions[i]);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: Row(
                children: [
                  Icon(
                    Iconsax.search_normal,
                    size: 15,
                    color: isDark ? AppColors.darkHint : const Color(0xFF9CA3AF),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      suggestions[i],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            color: isDark
                                ? AppColors.darkHeading
                                : const Color(0xFF1F2937),
                          ),
                    ),
                  ),
                  Icon(
                    Icons.north_west_rounded,
                    size: 15,
                    color: isDark ? AppColors.darkHint : const Color(0xFF9CA3AF),
                  ),
                ],
              ),
            ),
          ),
          if (i < suggestions.length - 1)
            Divider(height: 1, thickness: 0.5, color: dividerColor),
        ],
      ],
    );
  }

  Widget _buildResultsContent(
    BuildContext context,
    bool isDark,
    Color dividerColor,
    double maxResultsHeight,
  ) {
    if (_isLoading && _matchedProducts.isEmpty && _matchedCategories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 26),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      );
    }

    if (_matchedCategories.isEmpty && _matchedProducts.isEmpty) {
      final cfg = AppConfigController.orRegister.config.value;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Center(
          child: Text(
            '${cfg.noSearchResultsPrefix} "$_query".',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkBody : const Color(0xFF6B7280),
                ),
          ),
        ),
      );
    }

    final rows = <_SearchResultRowItem>[
      ..._matchedCategories.map((c) => _SearchResultRowItem.category(c)),
      ..._matchedProducts.map((p) => _SearchResultRowItem.product(p)),
    ];

    final estimatedHeight =
        (rows.length * 64.0).clamp(64.0, maxResultsHeight);

    return SizedBox(
      height: estimatedHeight,
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: rows.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          thickness: 0.5,
          color: dividerColor,
        ),
      itemBuilder: (_, index) {
        final item = rows[index];
        if (item.category != null) {
          final cat = item.category!;
          return InkWell(
            onTap: () => _handleCategorySelected(cat),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Iconsax.category,
                      size: 17,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                        ),
                        Text(
                          'Category',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.darkHint
                                        : const Color(0xFF9CA3AF),
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: isDark ? AppColors.darkHint : const Color(0xFF9CA3AF),
                  ),
                ],
              ),
            ),
          );
        }

        final product = item.product!;
        final isNet = product.thumbnail.startsWith('http');
        final price =
            (product.salePrice ?? 0) > 0 ? product.salePrice! : product.price;
        return InkWell(
          onTap: () => _handleProductSelected(product),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 40,
                    height: 40,
                    color: isDark
                        ? AppColors.darkSurfaceVariant
                        : const Color(0xFFF5F6F8),
                    child: isNet
                        ? CachedNetworkImage(
                            imageUrl: product.thumbnail,
                            fit: BoxFit.cover,
                            memCacheWidth: 160,
                            errorWidget: (_, _, _) =>
                                const Icon(Iconsax.box, size: 18),
                          )
                        : product.thumbnail.isNotEmpty
                            ? Image.asset(product.thumbnail, fit: BoxFit.cover)
                            : const Icon(Iconsax.box, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        AppConfigController.orRegister.formatPrice(price),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.north_west_rounded,
                  size: 16,
                  color: isDark ? AppColors.darkHint : const Color(0xFF9CA3AF),
                ),
              ],
            ),
          ),
        );
      },
    ),
    );
  }
}

class _SearchResultRowItem {
  const _SearchResultRowItem._({this.category, this.product});

  factory _SearchResultRowItem.category(CategoryModel c) =>
      _SearchResultRowItem._(category: c);

  factory _SearchResultRowItem.product(ProductModel p) =>
      _SearchResultRowItem._(product: p);

  final CategoryModel? category;
  final ProductModel? product;
}

class _CircularHeaderBackButton extends StatelessWidget {
  const _CircularHeaderBackButton({
    super.key,
    required this.isDark,
    required this.onTap,
  });

  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB);
    final bgColor =
        isDark ? AppColors.darkSurfaceVariant : const Color(0xFFFFFFFF);

    return Material(
      color: bgColor,
      shape: CircleBorder(
        side: BorderSide(color: borderColor, width: 1.0),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 45,
          height: 45,
          child: Center(
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: isDark ? AppColors.darkHeading : const Color(0xFF1F2937),
            ),
          ),
        ),
      ),
    );
  }
}
