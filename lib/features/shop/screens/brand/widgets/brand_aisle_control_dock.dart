import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/controllers/brand_store_controller.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:cartify/features/shop/screens/category_listing/widgets/filters_sort_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Pinned sticky control dock hosting:
/// 1. Visual Aisle Story Pills (`28dp` circular thumb + label + count)
/// 2. Sleek Action Bar (`Filters`, `Sort` bottom sheet, quick toggle chips +
///    Grid <-> Magazine Spotlight toggle button) — completely replacing the boxy dropdown.
class BrandAisleControlDockDelegate extends SliverPersistentHeaderDelegate {
  BrandAisleControlDockDelegate({
    required this.controller,
    required this.storefront,
    required this.palette,
    required this.textScale,
  });

  final BrandStoreController controller;
  final BrandStorefrontModel storefront;
  final BrandPalette palette;
  final double textScale;

  @override
  double get minExtent => _computedHeight;

  @override
  double get maxExtent => _computedHeight;

  double get _computedHeight =>
      (102.0 + ((textScale - 1.0).clamp(0.0, 0.5) * 18.0)).clamp(102.0, 120.0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final aisles = storefront.aisles;
    final labels = storefront.uiLabels;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final thumbCachePx = (28 * dpr).round().clamp(48, 112);

    return Material(
      color: palette.cardSurface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: palette.hairline, width: 0.7),
          ),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Row 1: Visual Aisle Story Pills
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: aisles.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final aisle = aisles[idx];
                  return Obx(() {
                    final selected =
                        controller.selectedAisleId.value == aisle.id;
                    return GestureDetector(
                      key: Key('brand_aisle_${aisle.id}'),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.selectAisle(aisle.id);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        padding: const EdgeInsets.fromLTRB(5, 4, 12, 4),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.accent
                              : palette.softSurface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: selected ? palette.accent : palette.hairline,
                            width: 0.9,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: palette.cardSurface,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: aisle.thumbnailUrl.startsWith('http')
                                  ? CachedNetworkImage(
                                      imageUrl: aisle.thumbnailUrl,
                                      fit: BoxFit.cover,
                                      memCacheWidth: thumbCachePx,
                                      memCacheHeight: thumbCachePx,
                                      fadeInDuration: Duration.zero,
                                      placeholder: (_, _) => ColoredBox(
                                        color: palette.softSurface,
                                      ),
                                      errorWidget: (_, _, _) => Icon(
                                        Icons.eco_rounded,
                                        size: 14,
                                        color: palette.accent,
                                      ),
                                    )
                                  : Icon(
                                      Icons.eco_rounded,
                                      size: 14,
                                      color: palette.accent,
                                    ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              aisle.itemCount > 0 && aisle.id != 'all'
                                  ? '${aisle.label} (${aisle.itemCount})'
                                  : aisle.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected
                                    ? palette.onAccent
                                    : palette.heading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                },
              ),
            ),

            // Row 2: Sleek Action Bar (`Filters`, `Sort`, Quick Chips, View Switcher)
            SizedBox(
              height: 36,
              child: Row(
                children: [
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(left: 14, right: 8),
                      children: [
                        // Filters button with live badge -> reusable 2-pane FiltersSortBottomSheet
                        Obx(() {
                          final filterCount = controller.activeFilterCount;
                          final active = filterCount > 0;
                          return _DockChipButton(
                            key: const Key('brand_filters_btn'),
                            icon: Icons.tune_rounded,
                            label: active
                                ? '${labels.filtersLabel} ($filterCount)'
                                : labels.filtersLabel,
                            active: active,
                            palette: palette,
                            onTap: () async {
                              HapticFeedback.selectionClick();
                              final next = await FiltersSortBottomSheet.show(
                                context,
                                initialState: controller.filterState.value,
                                metadata: storefront.filtersMetadata,
                                brandMode: true,
                              );
                              if (next != null) {
                                controller.applyFilterState(next);
                              }
                            },
                          );
                        }),
                        const SizedBox(width: 8),
                        // Sort pill -> sleek bottom sheet with modern sort options
                        Obx(() {
                          final activeKey = controller.activeSortKey.value;
                          final activeOpt =
                              storefront.sortOptions.firstWhereOrNull(
                            (o) => o.key == activeKey,
                          );
                          final isCustom = activeKey != 'popular';
                          return _DockChipButton(
                            key: const Key('brand_sort_btn'),
                            label: isCustom && activeOpt != null
                                ? activeOpt.label
                                : labels.sortLabel,
                            trailingIcon: Icons.keyboard_arrow_down_rounded,
                            active: isCustom,
                            palette: palette,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _showBrandSortSheet(
                                context,
                                options: storefront.sortOptions,
                                activeKey: activeKey,
                                title: labels.sortLabel,
                                palette: palette,
                                onSelect: controller.selectSortKey,
                              );
                            },
                          );
                        }),
                        for (final chip in storefront.quickChips) ...[
                          const SizedBox(width: 8),
                          Obx(() {
                            final active = controller.activeQuickChips
                                .contains(chip.key);
                            return _DockChipButton(
                              key: Key('brand_chip_${chip.key}'),
                              label: chip.label,
                              active: active,
                              palette: palette,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                controller.toggleQuickChip(chip.key);
                              },
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                  // Pinned Grid <-> Magazine View Mode Switcher
                  Padding(
                    padding: const EdgeInsets.only(right: 12, left: 4),
                    child: Obx(() {
                      final isGrid = controller.isGridView.value;
                      return GestureDetector(
                        key: const Key('brand_view_toggle_btn'),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.toggleViewMode();
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: palette.hairline,
                              width: 0.9,
                            ),
                          ),
                          child: Icon(
                            isGrid
                                ? Icons.view_agenda_outlined
                                : Icons.grid_view_rounded,
                            size: 18,
                            color: palette.heading,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant BrandAisleControlDockDelegate oldDelegate) =>
      oldDelegate.storefront != storefront ||
      oldDelegate.palette != palette ||
      oldDelegate.textScale != textScale;
}

class _DockChipButton extends StatelessWidget {
  const _DockChipButton({
    super.key,
    this.icon,
    required this.label,
    this.trailingIcon,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final IconData? trailingIcon;
  final bool active;
  final BrandPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? palette.tintWash : palette.cardSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? palette.accent : palette.hairline,
            width: active ? 1.2 : 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14.5,
                color: active ? palette.accent : palette.heading,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? palette.accent : palette.heading,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 2),
              Icon(
                trailingIcon,
                size: 16,
                color: active ? palette.accent : palette.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

void _showBrandSortSheet(
  BuildContext context, {
  required List<BrandSortOptionItem> options,
  required String activeKey,
  required String title,
  required BrandPalette palette,
  required ValueChanged<String> onSelect,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: palette.heading,
                ),
              ),
              const SizedBox(height: 8),
              for (final opt in options)
                InkWell(
                  key: Key('brand_sort_opt_${opt.key}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    onSelect(opt.key);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _iconForKey(opt.iconKey),
                          size: 19,
                          color: opt.key == activeKey
                              ? palette.accent
                              : palette.muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: opt.key == activeKey
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: opt.key == activeKey
                                      ? palette.accent
                                      : palette.heading,
                                ),
                              ),
                              if (opt.subtitle.isNotEmpty)
                                Text(
                                  opt.subtitle,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          opt.key == activeKey
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 20,
                          color: opt.key == activeKey
                              ? palette.accent
                              : palette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

IconData _iconForKey(String key) {
  switch (key) {
    case 'arrow_up':
      return Icons.north_rounded;
    case 'arrow_down':
      return Icons.south_rounded;
    case 'percent':
      return Icons.percent_rounded;
    case 'verified':
      return Icons.verified_outlined;
    case 'trending':
      return Icons.trending_down_rounded;
    default:
      return Icons.star_outline_rounded;
  }
}
