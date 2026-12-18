import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dynamic filtered feed shown right below [OjiKartPromoHeaderSection]
/// whenever a specific category tab (other than `All`) is selected.
class CategoryTabFeedSection extends StatelessWidget {
  const CategoryTabFeedSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomePromoController>()) {
      return const SizedBox.shrink();
    }
    final promoCtrl = HomePromoController.instance;
    final productCtrl = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : null;
    final categoryCtrl = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : null;

    return Obx(() {
      final activeTab = promoCtrl.selectedTab;
      if (activeTab == null || activeTab.isAllTab) {
        return const SizedBox.shrink();
      }

      final allProducts = productCtrl?.allProducts.toList() ?? <ProductModel>[];
      final filtered = promoCtrl.filterProducts(allProducts);
      final subCategories =
          (activeTab.categoryId != null && categoryCtrl != null)
              ? categoryCtrl.getSubCategories(activeTab.categoryId!)
              : const [];

      return Container(
        key: Key('category_tab_feed_${activeTab.id}'),
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    activeTab.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                TextButton(
                  key: Key('category_tab_explore_${activeTab.id}'),
                  onPressed: () {
                    Get.to(
                      () => CategoryProductListingScreen(
                        categoryId: activeTab.categoryId ?? activeTab.id,
                        categoryName: activeTab.title,
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFD11157),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppConfigController.orRegister.config.value.viewAllLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 12),
                    ],
                  ),
                ),
              ],
            ),
            if (subCategories.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: subCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final sub = subCategories[index];
                    return ActionChip(
                      label: Text(
                        sub.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: const Color(0xFFFDF2F6),
                      side: const BorderSide(color: Color(0xFFF7C9D9)),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      onPressed: () {
                        Get.to(
                          () => CategoryProductListingScreen(
                            categoryId: activeTab.categoryId ?? activeTab.id,
                            categoryName: sub.name,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF2F6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF7C9D9)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_mall_outlined,
                      color: Color(0xFFD11157),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${activeTab.title} — ${AppConfigController.orRegister.config.value.emptyCategorySubtitle}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 164,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    return _MiniFilteredProductCard(product: product);
                  },
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _MiniFilteredProductCard extends StatelessWidget {
  const _MiniFilteredProductCard({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final salePrice = product.salePrice ?? 0.0;
    final displayPrice = salePrice > 0 ? salePrice : product.price;

    return GestureDetector(
      onTap: () => ProductPreviewPopup.show(context, product: product),
      child: Container(
        width: 124,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 86,
              width: double.infinity,
              child: product.thumbnail.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                      memCacheWidth: 240,
                      errorWidget: (_, _, _) => const Center(
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.primary,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConfigController.orRegister.formatPrice(displayPrice),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
