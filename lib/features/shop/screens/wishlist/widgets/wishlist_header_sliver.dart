import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Pinned adaptive header with live saved summary subtitle, In-Wishlist
/// Search toggle, and the unified reusable Cart Bag icon.
class WishlistHeaderSliver extends StatelessWidget {
  const WishlistHeaderSliver({
    super.key,
    required this.controller,
    required this.tokens,
    required this.scrollOffsetNotifier,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;
  final ValueNotifier<double> scrollOffsetNotifier;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: tokens.canvas,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 62,
      titleSpacing: 16,
      title: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() {
                  final labels = controller.uiLabels.value;
                  return Text(
                    labels.screenTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: tokens.heading,
                      letterSpacing: -0.4,
                      height: 1.1,
                    ),
                  );
                }),
                const SizedBox(height: 2),
                Obx(() {
                  final sum = controller.summary.value;
                  final labels = controller.uiLabels.value;
                  final colId = controller.selectedCollectionId.value;
                  final activeCol = controller.collections
                      .firstWhereOrNull((c) => c.id == colId);
                  final count = sum.totalItems;
                  final subtitleText = (colId != 'all' && activeCol != null)
                      ? '${activeCol.name} • $count ${labels.savedSuffix}'
                      : (sum.totalMrpSavings > 0
                          ? '$count ${labels.savedSuffix} • ${sum.formattedMrpSavings} ${labels.offMrpSuffix}'
                          : '$count ${labels.savedSuffix}');
                  return Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Obx(() {
            final labels = controller.uiLabels.value;
            final active = controller.isSearchExpanded.value;
            return _HeaderCircleButton(
              key: const Key('wishlist_search_btn'),
              icon: active ? Icons.close_rounded : Icons.search_rounded,
              tooltip: labels.searchHint,
              tokens: tokens,
              highlighted: active,
              onTap: () {
                HapticFeedback.selectionClick();
                controller.toggleSearchBar();
              },
            );
          }),
          const SizedBox(width: 4),
          TCartCounterIcon(
            key: const Key('wishlist_cart_bag_btn'),
            circularWrapper: true,
            circleDiameter: 38,
            backgroundColor: tokens.softSurface,
            borderColor: tokens.hairline,
            badgeBorderColor: tokens.canvas,
            iconColor: tokens.heading,
            counterBgColor: tokens.accent,
            counterTextColor: tokens.onAccent,
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.7),
        child: ValueListenableBuilder<double>(
          valueListenable: scrollOffsetNotifier,
          builder: (_, offset, _) {
            final alpha = (offset / 18.0).clamp(0.0, 1.0);
            return Container(
              height: 0.7,
              color: tokens.hairline.withValues(alpha: alpha),
            );
          },
        ),
      ),
    );
  }
}

/// Sleek collapsible rounded Search bar placed cleanly beneath the Wishlist header.
class WishlistInlineSearchBar extends StatelessWidget {
  const WishlistInlineSearchBar({
    super.key,
    required this.controller,
    required this.tokens,
  });

  final WishlistController controller;
  final WishlistThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final expanded = controller.isSearchExpanded.value;
      final labels = controller.uiLabels.value;
      final query = controller.searchQuery.value;
      if (!expanded) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: tokens.softSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tokens.hairline, width: 0.9),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, size: 19, color: tokens.muted),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('wishlist_search_input'),
                  controller: controller.searchTextController,
                  focusNode: controller.searchFocusNode,
                  onChanged: controller.onSearchChanged,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: tokens.heading,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    fillColor: Colors.transparent,
                    hintText: labels.searchHint,
                    hintStyle: TextStyle(fontSize: 13, color: tokens.muted),
                  ),
                ),
              ),
              if (query.isNotEmpty)
                IconButton(
                  key: const Key('wishlist_search_clear_btn'),
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    controller.searchTextController.clear();
                    controller.onSearchChanged('');
                  },
                  icon: Icon(Icons.close_rounded, size: 18, color: tokens.muted),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.tokens,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String tooltip;
  final WishlistThemeTokens tokens;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkResponse(
          onTap: onTap,
          radius: 23,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: highlighted ? tokens.tintWash : tokens.softSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlighted ? tokens.accent : tokens.hairline,
                    width: 0.9,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: highlighted ? tokens.accent : tokens.heading,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
