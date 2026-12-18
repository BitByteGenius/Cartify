import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_horizontal.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoriesScreen extends StatelessWidget {
  const SubCategoriesScreen({super.key, this.category});

  final CategoryModel? category;

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final bannerController = Get.isRegistered<BannerController>()
        ? BannerController.instance
        : Get.put(BannerController());

    final resolvedCategory = category ??
        (categoryController.featuredCategories.isNotEmpty
            ? categoryController.featuredCategories.first
            : CategoryModel.empty());
    final subCategories = resolvedCategory.id.isNotEmpty
        ? categoryController.getSubCategories(resolvedCategory.id)
        : <CategoryModel>[];
    final categoryProducts = resolvedCategory.id.isNotEmpty
        ? productController.getProductsForCategory(
            resolvedCategory.id,
            allCategories: categoryController.allCategories,
          )
        : productController.catalogPool;

    final bannerUrl = bannerController.banners.isNotEmpty
        ? bannerController.banners.first.imageUrl
        : TImage.promoBanner4;

    return Scaffold(
      appBar: TAppBar(
        title: Text(
          resolvedCategory.name.isNotEmpty
              ? resolvedCategory.name
              : 'Groceries',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              TRoundedImage(
                imageUrl: bannerUrl,
                isNetworkImage: bannerUrl.startsWith('http'),
                applyImageRadius: true,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
              if (subCategories.isNotEmpty)
                for (final sub in subCategories) ...[
                  Column(
                    children: [
                      TSectionHeading(
                        title: sub.name,
                        onPressed: () => Get.to(
                          () => AllProducts(
                            title: sub.name,
                            products: categoryProducts,
                          ),
                        ),
                      ),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      SizedBox(
                        height: 122,
                        child: ListView.separated(
                          itemCount: categoryProducts.length,
                          scrollDirection: Axis.horizontal,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: TSizes.spaceBtwItems),
                          itemBuilder: (_, index) => TProductCardHorizontal(
                            product: categoryProducts[index],
                          ),
                        ),
                      ),
                      const SizedBox(height: TSizes.spaceBtwSections),
                    ],
                  ),
                ]
              else
                Column(
                  children: [
                    TSectionHeading(
                      title: resolvedCategory.name,
                      onPressed: () => Get.to(
                        () => AllProducts(
                          title: resolvedCategory.name,
                          products: categoryProducts,
                        ),
                      ),
                    ),
                    const SizedBox(height: TSizes.spaceBtwItems),
                    SizedBox(
                      height: 122,
                      child: ListView.separated(
                        itemCount: categoryProducts.length,
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: TSizes.spaceBtwItems),
                        itemBuilder: (_, index) => TProductCardHorizontal(
                          product: categoryProducts[index],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
