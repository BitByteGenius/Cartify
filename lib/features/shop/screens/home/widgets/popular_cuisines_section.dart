import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

/// Horizontal "Popular Cuisines" circular top-down plate carousel.
class PopularCuisinesSection extends StatelessWidget {
  const PopularCuisinesSection({
    super.key,
    this.items = HomeShowcaseData.popularCuisines,
  });

  final List<PopularCuisineItem> items;

  static const Color _titleColor = Color(0xFF111827);
  static const Color _labelColor = Color(0xFF4B5563);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Popular Cuisines',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _titleColor,
                letterSpacing: -0.3,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 102,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final item = items[index];
                return _CuisinePlateItem(item: item);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CuisinePlateItem extends StatelessWidget {
  const _CuisinePlateItem({required this.item});

  final PopularCuisineItem item;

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
              width: 70,
              height: 70,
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
            const SizedBox(height: 8),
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
