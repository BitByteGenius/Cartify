import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

class BestsellersSection extends StatelessWidget {
  const BestsellersSection({
    super.key,
    this.onItemTap,
  });

  final ValueChanged<BestsellerCollageItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    const items = HomeShowcaseData.bestsellers;

    return Padding(
      key: const Key('bestsellers_section'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bestsellers',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < items.length; row += 3) ...[
            if (row > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: 10),
                  Expanded(
                    child: (row + col) < items.length
                        ? _BestsellerCollageCard(
                            item: items[row + col],
                            onTap: () {
                              final item = items[row + col];
                              if (onItemTap != null) {
                                onItemTap!(item);
                              } else {
                                HomeShowcaseData.navigateForSectionItem(
                                  item.title,
                                );
                              }
                            },
                          )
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

class _BestsellerCollageCard extends StatelessWidget {
  const _BestsellerCollageCard({
    required this.item,
    required this.onTap,
  });

  final BestsellerCollageItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3F4F6),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('bestseller_card_${item.title}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(child: _MiniTile(item.images[0], item.fallbackIcon)),
                          const SizedBox(width: 5),
                          Expanded(child: _MiniTile(item.images[1], item.fallbackIcon)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(child: _MiniTile(item.images[2], item.fallbackIcon)),
                          const SizedBox(width: 5),
                          Expanded(child: _MiniTile(item.images[3], item.fallbackIcon)),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: -9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                          width: 0.8,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 4,
                            offset: Offset(0, 1.5),
                          ),
                        ],
                      ),
                      child: Text(
                        item.moreLabel,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4B5563),
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 31,
                child: Center(
                  child: Text(
                    item.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  const _MiniTile(this.imageUrl, this.fallbackIcon);

  final String imageUrl;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(9),
        ),
        clipBehavior: Clip.antiAlias,
        child: ShowcaseCachedImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          fallbackIcon: fallbackIcon,
          memCacheWidth: 200,
        ),
      ),
    );
  }
}
