import 'package:cartify/common_widget/widgets/brands/brand_show_case.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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

      return ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              children: [
                for (final brand in showcaseBrands)
                  TBrandShowcase(
                    brand: brand,
                    images: productController.getBrandPreviewImages(brand),
                  ),
                const SizedBox(height: TSizes.spaceBtwItems),
                TSectionHeading(
                  title: 'You Might Like',
                  onPressed: () => Get.to(
                    () => AllProducts(
                      title: category.name,
                      products: categoryProducts,
                    ),
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwItems),
                TGridLayout(
                  itemCount: categoryProducts.length,
                  itemBuilder: (_, index) => TProductCardVertical(
                    product: categoryProducts[index],
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwSections),
              ],
            ),
          ),
        ],
      );
    });
  }
}
