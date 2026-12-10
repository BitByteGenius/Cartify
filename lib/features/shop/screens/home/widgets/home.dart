import 'package:cartify/common_widget/widgets/custom_shapes/container/primary_header_container.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/container/search_container.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_appbar.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_categories.dart';
import 'package:cartify/features/shop/screens/home/widgets/promo_slider.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductController());

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header --
            TPrimaryHeaderContainer(
              child: Column(
                children: [
                  // Appbar----
                  THomeAppBar(),
                  const SizedBox(height: TSizes.spaceBtwSections),
                  // -----SearchBar
                  TSearchContainer(text: 'Search groceries, fruits, dairy...'),
                  SizedBox(height: TSizes.spaceBtwSections),

                  //-------CAtegories------
                  Padding(
                    padding: const EdgeInsets.only(left: TSizes.defaultSpace),
                    child: Column(
                      children: [
                        //Heading---------------
                        TSectionHeading(
                          title: 'Popular Categories',
                          showActionButton: false,
                          textColor: AppColors.onPrimary,
                        ),
                        const SizedBox(height: TSizes.spaceBtwItems),

                        // Categories-------
                        THomeCategories(),
                      ],
                    ),
                  ),
                  SizedBox(height: TSizes.spaceBtwSections),
                ],
              ),
            ),

            // Banner Body----
            Padding(
              padding: const EdgeInsetsGeometry.all(TSizes.defaultSpace),
              child: Column(
                children: [
                  const TPromoSlider(),
                  const SizedBox(height: TSizes.spaceBtwSections),

                  // Heading-----
                  TSectionHeading(
                    title: 'Popular Products',
                    onPressed: () => Get.to(() => const AllProducts()),
                  ),
                  SizedBox(height: TSizes.spaceBtwItems),

                  //---------Popular product----------
                  Obx(() {
                     if (controller.isLoading.value) {
    return const TVerticalProductShimmer();
  }

  if (controller.featuredProducts.isEmpty) {
    return Center(
      child: Text(
        'No products found',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
                    return TGridLayout(
                      itemCount: controller.featuredProducts.length,
                      itemBuilder: (_, index) => TProductCardVertical(
                        product: controller.featuredProducts[index],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
