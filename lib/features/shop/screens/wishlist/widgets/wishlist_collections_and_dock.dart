import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_sheets.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Horizontal Custom Shopping Lists / Collection Pills (`All Saved`,
/// `Weekly Staples`, `Breakfast`, etc.).
/// Long-pressing a non-system collection opens Rename / Share / Delete actions.
class WishlistCollectionsRail extends StatelessWidget {
  const WishlistCollectionsRail({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cols = controller.collections.toList(growable: false);
      final selectedId = controller.selectedCollectionId.value;
      if (cols.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          itemCount: cols.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, idx) {
            final col = cols[idx];
            final selected = col.id == selectedId;
            return GestureDetector(
              key: Key('wishlist_col_chip_${col.id}'),
              onTap: () {
                HapticFeedback.selectionClick();
                controller.selectCollection(col.id);
              },
              onLongPress: col.isSystem
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      showCollectionActionsSheet(
                        context,
                        controller: controller,
                        tokens: tokens,
                        collection: col,
                      );
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 170),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: selected ? tokens.accent : tokens.softSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? tokens.accent : tokens.hairline,
                    width: 0.9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      resolveAppIconKey(col.iconKey),
                      size: 14.5,
                      color: selected ? tokens.onAccent : col.accentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${col.name} (${col.itemCount})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? tokens.onAccent : tokens.heading,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

/// Smart Savings & Bulk Action Strip (`Add All` + `Select` mode toggle).
class WishlistSavingsAndBulkStrip extends StatelessWidget {
  const WishlistSavingsAndBulkStrip({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sum = controller.summary.value;
      final labels = controller.uiLabels.value;
      final selecting = controller.isSelectMode.value;
      if (controller.items.isEmpty) return const SizedBox.shrink();

      final headline = sum.priceDroppedCount > 0
          ? '${sum.priceDroppedCount} ${labels.priceDroppedBannerSuffix} • ${labels.saveMorePrefix}${sum.formattedDropSavings}'
          : '${sum.inStockCount} ${labels.readySuffix} • ${sum.formattedSubtotal}';
      final subline = sum.totalMrpSavings > 0
          ? '${sum.formattedMrpSavings} ${labels.offMrpSuffix}'
          : '${sum.totalItems} ${labels.savedSuffix}';

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.tintWash,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: tokens.accent.withValues(alpha: 0.25),
              width: 0.9,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tokens.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  sum.priceDroppedCount > 0
                      ? Icons.trending_down_rounded
                      : Icons.shopping_bag_outlined,
                  size: 17,
                  color: tokens.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.heading,
                      ),
                    ),
                    Text(
                      subline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tokens.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                key: const Key('wishlist_select_mode_btn'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.toggleSelectMode();
                },
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: selecting ? tokens.heading : tokens.cardSurface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: tokens.hairline, width: 0.9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    selecting ? labels.cancelSelectLabel : labels.selectLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: selecting ? tokens.canvas : tokens.heading,
                    ),
                  ),
                ),
              ),
              if (!selecting) ...[
                const SizedBox(width: 6),
                ElevatedButton(
                  key: const Key('wishlist_add_all_btn'),
                  onPressed: sum.inStockCount > 0
                      ? () {
                          HapticFeedback.lightImpact();
                          controller.bulkAddToCart();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accent,
                    foregroundColor: tokens.onAccent,
                    elevation: 0,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: Text(
                    labels.addAllLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

/// Pinned Filter, Sort & Grid<->Checklist toggle bar.
class WishlistControlDockDelegate extends SliverPersistentHeaderDelegate {
  WishlistControlDockDelegate({
    required this.controller,
    required this.tokens,
    required this.textScale,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final double textScale;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  double get _height =>
      (50.0 + ((textScale - 1.0).clamp(0.0, 0.5) * 10.0)).clamp(50.0, 56.0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: tokens.canvas,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: tokens.hairline, width: 0.7),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Obx(() {
                final activeSort = controller.activeSortKey.value;
                final activeFilters = controller.activeFilterKeys.toSet();
                final activeCat = controller.activeCategoryId.value;
                final labels = controller.uiLabels.value;
                final cats = controller.availableCategories;
                final sortOpt = controller.sortOptions
                    .firstWhereOrNull((o) => o.key == activeSort);
                final sortActive = activeSort != 'recent';

                return ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  children: [
                    _FilterDockChip(
                      key: const Key('wishlist_sort_btn'),
                      label: sortActive && sortOpt != null
                          ? sortOpt.label
                          : labels.sortLabel,
                      trailingIcon: Icons.keyboard_arrow_down_rounded,
                      active: sortActive,
                      tokens: tokens,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showWishlistSortSheet(
                          context,
                          controller: controller,
                          tokens: tokens,
                        );
                      },
                    ),
                    const SizedBox(width: 7),
                    _FilterDockChip(
                      key: const Key('wishlist_filter_in_stock'),
                      label: labels.inStockFilterLabel,
                      active: activeFilters.contains('in_stock'),
                      tokens: tokens,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.toggleFilterKey('in_stock');
                      },
                    ),
                    const SizedBox(width: 7),
                    _FilterDockChip(
                      key: const Key('wishlist_filter_price_dropped'),
                      label: labels.priceDroppedFilterLabel,
                      active: activeFilters.contains('price_dropped'),
                      tokens: tokens,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.toggleFilterKey('price_dropped');
                      },
                    ),
                    const SizedBox(width: 7),
                    _FilterDockChip(
                      key: const Key('wishlist_filter_offers'),
                      label: labels.offersFilterLabel,
                      active: activeFilters.contains('offers'),
                      tokens: tokens,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.toggleFilterKey('offers');
                      },
                    ),
                    if (cats.length > 1)
                      for (final cat in cats) ...[
                        const SizedBox(width: 7),
                        _FilterDockChip(
                          key: Key('wishlist_filter_cat_${cat.categoryId}'),
                          label: cat.label,
                          active: activeCat == cat.categoryId,
                          tokens: tokens,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            controller.selectCategory(cat.categoryId);
                          },
                        ),
                      ],
                  ],
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14, left: 4),
              child: Obx(() {
                final isGrid = controller.isGridView.value;
                return GestureDetector(
                  key: const Key('wishlist_view_toggle_btn'),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller.toggleViewMode();
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tokens.softSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: tokens.hairline, width: 0.9),
                    ),
                    child: Icon(
                      isGrid
                          ? Icons.view_agenda_outlined
                          : Icons.grid_view_rounded,
                      size: 18,
                      color: tokens.heading,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant WishlistControlDockDelegate oldDelegate) =>
      oldDelegate.tokens != tokens || oldDelegate.textScale != textScale;
}

class _FilterDockChip extends StatelessWidget {
  const _FilterDockChip({
    super.key,
    required this.label,
    required this.active,
    required this.tokens,
    required this.onTap,
    this.trailingIcon,
  });

  final String label;
  final bool active;
  final WishlistThemeTokens tokens;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? tokens.tintWash : tokens.cardSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? tokens.accent : tokens.hairline,
            width: active ? 1.2 : 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? tokens.accent : tokens.heading,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 2),
              Icon(
                trailingIcon,
                size: 16,
                color: active ? tokens.accent : tokens.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
