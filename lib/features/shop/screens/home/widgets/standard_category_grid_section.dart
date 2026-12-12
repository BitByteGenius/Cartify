import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

/// Reusable 4-column category grid used across Grocery & Kitchen, Snacks & Drinks,
/// Beauty & Personal Care, and Household Essentials on the Home Screen.
class StandardCategoryGridSection extends StatelessWidget {
  const StandardCategoryGridSection({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<HomeShowcaseCategoryItem> items;

  static const Color _tileTint = Color(0xFFEAF5F6);
  static const Color _titleColor = Color(0xFF111827);
  static const Color _labelColor = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    final rows = <List<HomeShowcaseCategoryItem>>[];
    for (var i = 0; i < items.length; i += 4) {
      rows.add(items.sublist(i, (i + 4).clamp(0, items.length)));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _titleColor,
              letterSpacing: -0.3,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < 4; c++) ...[
                  if (c > 0) const SizedBox(width: 10),
                  Expanded(
                    child: c < rows[r].length
                        ? _StandardCategoryTile(item: rows[r][c])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StandardCategoryTile extends StatelessWidget {
  const _StandardCategoryTile({required this.item});

  final HomeShowcaseCategoryItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => HomeShowcaseData.navigateForSectionItem(item.title),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 1.0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: StandardCategoryGridSection._tileTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ShowcaseCachedImage(
                  imageUrl: item.imageUrl,
                  fallbackIcon: item.fallbackIcon,
                  fit: BoxFit.cover,
                  memCacheWidth: 260,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: StandardCategoryGridSection._labelColor,
              height: 1.2,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}
