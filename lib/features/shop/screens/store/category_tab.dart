import 'package:cartify/common_widget/widgets/brands/brand_show_case.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lazy sliver-backed category tab view for StoreScreen (zero shrinkWrap).
class TCategoryTab extends StatelessWidget {
  const TCategoryTab({super.key, required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());

    return Obx(() {
      final categoryProducts = productController.getProductsForCategory(
        category.id,
        allCategories: categoryController.allCategories,
      );
      final showcaseBrands = productController.brands.take(2).toList();

      return CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              TSizes.defaultSpace,
              TSizes.defaultSpace,
              TSizes.defaultSpace,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final brand in showcaseBrands)
                    TBrandShowcase(
                      brand: brand,
                      images: productController.getBrandPreviewImages(brand),
                    ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  TSectionHeading(
                    title: AppConfigController
                        .orRegister.config.value.youMightLikeTitle,
                    onPressed: () => Get.to(
                      () => AllProducts(
                        title: category.name,
                        products: categoryProducts,
                      ),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              TSizes.defaultSpace,
              0,
              TSizes.defaultSpace,
              TSizes.spaceBtwSections,
            ),
            sliver: SliverGrid.builder(
              itemCount: categoryProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 266,
                mainAxisSpacing: TSizes.gridViewSpacing,
                crossAxisSpacing: TSizes.gridViewSpacing,
              ),
              itemBuilder: (_, index) => RepaintBoundary(
                child: TProductCardVertical(
                  product: categoryProducts[index],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
