import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

/// Cream-tinted horizontal "Shop by brands" strip inserted inline after the first
/// 2 product rows in [CategoryProductListingScreen].
class ShopByBrandsStrip extends StatelessWidget {
  const ShopByBrandsStrip({
    super.key,
    required this.brands,
    required this.selectedBrands,
    required this.onBrandTap,
  });

  final List<CategoryBrandModel> brands;
  final Set<String> selectedBrands;
  final ValueChanged<CategoryBrandModel> onBrandTap;

  @override
  Widget build(BuildContext context) {
    if (brands.isEmpty) return const SizedBox.shrink();
    final title =
        AppConfigController.orRegister.config.value.shopByBrandsTitle;

    return Container(
      key: const Key('shop_by_brands_strip'),
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
      color: const Color(0xFFF6F7F0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 98,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.only(right: 12),
              itemCount: brands.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final brand = brands[index];
                final cleanName = brand.name.replaceAll('\n', ' ').trim();
                final isSelected = selectedBrands.contains(cleanName);
                return GestureDetector(
                  key: Key('shop_brand_item_$cleanName'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onBrandTap(brand),
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: brand.backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF0C831F)
                                  : const Color(0xFFE5E7EB),
                              width: isSelected ? 2.0 : 0.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0A000000),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: brand.logoImageUrl.isNotEmpty
                                ? ShowcaseCachedImage(
                                    imageUrl: brand.logoImageUrl,
                                    fit: BoxFit.contain,
                                    memCacheWidth: 160,
                                  )
                                : Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Text(
                                        brand.shortTag,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: brand.accentColor,
                                          letterSpacing: -0.2,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          brand.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF0C831F)
                                : const Color(0xFF1F2937),
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
