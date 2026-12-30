import 'package:cartify/data/repositories/wishlist_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_collections_and_dock.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_header_sliver.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_item_cards.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_suggestions_and_empty.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Next-Gen Wishlist & Smart Shopping Lists Hub:
/// - Adaptive header with live saved summary, `+` New List, Search & Cart Bag
/// - Custom Shopping Lists / Collections rail with long-press Rename/Share/Delete
/// - Smart Savings & Bulk Action strip (`Add All`, `Select` mode)
/// - Pinned Sort/Filter/Grid<->Checklist control dock
/// - Uniform-height cards with quick variant picker, price-drop badges & Undo
/// - "Buy Again" & "Pairs With Your Wishlist" shelves + Floating View Cart bar
class FavouriteScreen extends StatefulWidget {
  const FavouriteScreen({
    super.key,
    this.repository,
  });

  final WishlistRepository? repository;

  @override
  State<FavouriteScreen> createState() => _FavouriteScreenState();
}

class _FavouriteScreenState extends State<FavouriteScreen> {
  late final WishlistController _controller;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) {
      if (Get.isRegistered<WishlistController>()) {
        Get.delete<WishlistController>();
      }
      _controller = Get.put(WishlistController(repository: widget.repository));
    } else {
      _controller = Get.isRegistered<WishlistController>()
          ? WishlistController.instance
          : Get.put(WishlistController());
      _controller.ensureHubLoaded();
    }
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final nextOffset = pos.pixels.clamp(0.0, 60.0);
    if ((_scrollOffsetNotifier.value - nextOffset).abs() > 0.5) {
      _scrollOffsetNotifier.value = nextOffset;
    }
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 260) {
      _controller.loadMoreItems();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    super.dispose();
  }

  Future<void> _handleRemoveWithUndo(WishlistItemModel item) async {
    await _controller.removeItemOptimistic(item);
    if (!mounted) return;
    final labels = _controller.uiLabels.value;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('${labels.removedMessage}: ${item.title}'),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: labels.undoLabel,
          onPressed: () {
            _controller.restoreRemovedItem(item);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = WishlistThemeTokens.of(context);
    final cfg = AppConfigController.orRegister.config.value;
    final currency = cfg.currencySymbol.isNotEmpty ? cfg.currencySymbol : '₹';
    final screenW = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final textScale =
        (MediaQuery.textScalerOf(context).scale(14.0) / 14.0).clamp(1.0, 1.5);
    final gridCardW = ((screenW - 32.0 - 12.0) / 2.0).clamp(140.0, 220.0);
    final gridImgH = (gridCardW - 18.0) / 1.04;
    final gridCardExtent =
        (gridImgH + 162.0 + ((textScale - 1.0) * 62.0)).ceilToDouble();

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Stack(
        children: [
          CustomScrollView(
            key: const Key('wishlist_custom_scroll_view'),
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // 1. Adaptive Header
              WishlistHeaderSliver(
                controller: _controller,
                tokens: tokens,
                scrollOffsetNotifier: _scrollOffsetNotifier,
              ),

              // 2. Collapsible In-Wishlist Search Bar
              SliverToBoxAdapter(
                child: WishlistInlineSearchBar(
                  controller: _controller,
                  tokens: tokens,
                ),
              ),

              // 3. Loading Shimmer vs Error vs Hub Content
              Obx(() {
                final loading = _controller.isLoading.value;
                final hasErr = _controller.hasError.value;
                final list = _controller.items;
                final labels = _controller.uiLabels.value;

                if (loading && list.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: WishlistShimmerSkeleton(),
                  );
                }

                if (hasErr && list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 46,
                            color: tokens.muted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _controller.errorMessage.value.isNotEmpty
                                ? _controller.errorMessage.value
                                : cfg.errorGenericSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: tokens.body),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            key: const Key('wishlist_retry_btn'),
                            onPressed: () =>
                                _controller.loadHub(forceRefresh: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: tokens.accent,
                              foregroundColor: tokens.onAccent,
                            ),
                            child: Text(labels.retryLabel),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }),

              // 4. Custom Collections Rail
              SliverToBoxAdapter(
                child: WishlistCollectionsRail(
                  controller: _controller,
                  tokens: tokens,
                ),
              ),

              // 5. Smart Savings & Bulk Action Strip
              SliverToBoxAdapter(
                child: WishlistSavingsAndBulkStrip(
                  controller: _controller,
                  tokens: tokens,
                ),
              ),

              // 6. Pinned Filter, Sort & Grid<->Checklist Dock
              SliverPersistentHeader(
                pinned: true,
                delegate: WishlistControlDockDelegate(
                  controller: _controller,
                  tokens: tokens,
                  textScale: textScale,
                ),
              ),

              // 7. Wishlist Items Grid / Compact Checklist / Empty State
              Obx(() {
                final loading = _controller.isLoading.value;
                final list = _controller.items;
                final isGrid = _controller.isGridView.value;
                final colId = _controller.selectedCollectionId.value;
                final isFiltered = _controller.hasActiveFiltersOrSearch;

                if (loading && list.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }

                if (list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: WishlistEmptyState(
                      controller: _controller,
                      tokens: tokens,
                      isFiltered: isFiltered,
                      isCustomCollection: colId != 'all',
                    ),
                  );
                }

                if (isGrid) {
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    sliver: SliverGrid.builder(
                      itemCount: list.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: gridCardExtent,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemBuilder: (_, idx) => WishlistGridItemCard(
                        item: list[idx],
                        controller: _controller,
                        tokens: tokens,
                        onRemoveWithUndo: _handleRemoveWithUndo,
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  sliver: SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) => WishlistCompactListCard(
                      item: list[idx],
                      controller: _controller,
                      tokens: tokens,
                      onRemoveWithUndo: _handleRemoveWithUndo,
                    ),
                  ),
                );
              }),

              // 8. Pagination Footer
              Obx(() {
                final loadingMore = _controller.isLoadingMore.value;
                if (!loadingMore) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    ),
                  ),
                );
              }),

              // 9. "Buy Again" & "Pairs With Your Wishlist" Shelves
              Obx(() {
                final buyAgain = _controller.buyAgainItems.toList(growable: false);
                final paired = _controller.pairedItems.toList(growable: false);
                final labels = _controller.uiLabels.value;
                final hasItems = _controller.items.isNotEmpty;

                return SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (buyAgain.isNotEmpty)
                        WishlistSuggestionRail(
                          title: labels.buyAgainTitle,
                          items: buyAgain,
                          controller: _controller,
                          tokens: tokens,
                        ),
                      if (hasItems && paired.isNotEmpty)
                        WishlistSuggestionRail(
                          title: labels.pairedTitle,
                          items: paired,
                          controller: _controller,
                          tokens: tokens,
                        ),
                    ],
                  ),
                );
              }),

              // 10. Safe Clearance above Floating View Cart Bar & Bottom Nav
              SliverToBoxAdapter(
                child: SizedBox(height: 92 + bottomInset),
              ),
            ],
          ),

          // Docked Floating `View Cart ->` Capsule / Multi-Select Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: WishlistFloatingBottomBar(
                controller: _controller,
                tokens: tokens,
                currencySymbol: currency,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
