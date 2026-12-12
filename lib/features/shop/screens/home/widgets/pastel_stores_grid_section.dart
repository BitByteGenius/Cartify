import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

/// Reusable 4-column pastel portrait store grid used for "Stores in spotlight"
/// and "Picks for your lifestyle".
class PastelStoresGridSection extends StatelessWidget {
  const PastelStoresGridSection({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<PastelStoreItem> items;

  static const Color _titleColor = Color(0xFF111827);
  static const Color _cardTitleColor = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    final rows = <List<PastelStoreItem>>[];
    for (var i = 0; i < items.length; i += 4) {
      rows.add(items.sublist(i, (i + 4).clamp(0, items.length)));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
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
            if (r > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < 4; c++) ...[
                  if (c > 0) const SizedBox(width: 10),
                  Expanded(
                    child: c < rows[r].length
                        ? _PastelPortraitCard(item: rows[r][c])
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

class _PastelPortraitCard extends StatelessWidget {
  const _PastelPortraitCard({required this.item});

  final PastelStoreItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => HomeShowcaseData.navigateForSectionItem(item.title),
      child: AspectRatio(
        aspectRatio: 0.74,
        child: Container(
          decoration: BoxDecoration(
            color: item.backgroundColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Top-left 2-line title
                Positioned(
                  top: 9,
                  left: 9,
                  right: 6,
                  child: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: PastelStoresGridSection._cardTitleColor,
                      height: 1.15,
                      letterSpacing: -0.15,
                    ),
                  ),
                ),

                // Bottom-anchored clipped store visual
                Positioned(
                  left: 4,
                  right: 4,
                  bottom: 0,
                  top: 42,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(10),
                        bottom: Radius.circular(12),
                      ),
                      child: SizedBox.expand(
                        child: ShowcaseCachedImage(
                          imageUrl: item.imageUrl,
                          fallbackIcon: item.fallbackIcon,
                          fit: BoxFit.cover,
                          memCacheWidth: 260,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
