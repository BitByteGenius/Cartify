import 'dart:ui' show lerpDouble;
import 'package:cartify/features/shop/controllers/home_feed_controller.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Horizontal "Popular Cuisines" circular top-down plate carousel.
/// Supports smooth collapse (`compactProgress` 0→1) when pinned in a double sticky header.
class PopularCuisinesSection extends StatelessWidget {
  const PopularCuisinesSection({
    super.key,
    this.title,
    this.items,
    this.padding = const EdgeInsets.only(top: 22, bottom: 4),
    this.titleSpacing = 14.0,
    this.compactProgress = 0.0,
  });

  final String? title;
  final List<PopularCuisineItem>? items;
  final EdgeInsetsGeometry padding;
  final double titleSpacing;
  final double compactProgress;

  static const Color _titleColor = Color(0xFF111827);
  static const Color _labelColor = Color(0xFF4B5563);

  @override
  Widget build(BuildContext context) {
    if (items != null) {
      final resolvedTitle = title ??
          (Get.isRegistered<HomeFeedController>()
              ? HomeFeedController.instance.feed.value.popularCuisinesTitle
              : '');
      return _buildContent(
        resolvedTitle,
        items!,
      );
    }

    final feedCtrl = Get.isRegistered<HomeFeedController>()
        ? HomeFeedController.instance
        : Get.put(HomeFeedController());

    return Obx(() {
      final feed = feedCtrl.feed.value;
      return _buildContent(
        title ?? feed.popularCuisinesTitle,
        feed.popularCuisines,
      );
    });
  }

  Widget _buildContent(
    String sectionTitle,
    List<PopularCuisineItem> resolvedItems,
  ) {
    if (resolvedItems.isEmpty) {
      return const SizedBox.shrink();
    }
    final t = compactProgress.clamp(0.0, 1.0);
    final titleOpacity = (1.0 - t * 1.8).clamp(0.0, 1.0);
    final titleBlockHeight =
        lerpDouble(22.0 + titleSpacing, 0.0, (t * 1.4).clamp(0.0, 1.0)) ?? 0.0;
    final plateSize = lerpDouble(70.0, 64.0, t) ?? 70.0;
    final labelGap = lerpDouble(8.0, 6.0, t) ?? 8.0;
    final listHeight = lerpDouble(102.0, 94.0, t) ?? 102.0;

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleBlockHeight > 0.5)
            SizedBox(
              height: titleBlockHeight,
              child: ClipRect(
                child: Opacity(
                  opacity: titleOpacity,
                  child: OverflowBox(
                    maxHeight: 24.0 + titleSpacing,
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            sectionTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _titleColor,
                              letterSpacing: -0.3,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: titleSpacing),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          SizedBox(
            height: listHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: resolvedItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final item = resolvedItems[index];
                return _CuisinePlateItem(
                  item: item,
                  plateSize: plateSize,
                  labelGap: labelGap,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CuisinePlateItem extends StatelessWidget {
  const _CuisinePlateItem({
    required this.item,
    required this.plateSize,
    required this.labelGap,
  });

  final PopularCuisineItem item;
  final double plateSize;
  final double labelGap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => HomeShowcaseData.navigateForSectionItem(item.title),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: plateSize,
              height: plateSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF9FAFB),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipOval(
                child: ShowcaseCachedImage(
                  imageUrl: item.imageUrl,
                  fallbackIcon: Icons.restaurant_outlined,
                  fit: BoxFit.cover,
                  memCacheWidth: 220,
                ),
              ),
            ),
            SizedBox(height: labelGap),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: PopularCuisinesSection._labelColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
