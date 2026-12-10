import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/appbar/tabbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/container/search_container.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/features/shop/screens/brand/all_brands.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/store/category_tab.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final dark = THelperFunction.isDarkMode(context);

    return Obx(() {
      final categories = categoryController.featuredCategories;

      if (categories.isEmpty) {
        return Scaffold(
          appBar: TAppBar(
            title: Text(
              'Store',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            action: [
              TCartCounterIcon(
                onPressed: () => Get.to(() => const CartScreen()),
              ),
            ],
          ),
          body: categoryController.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : const Center(child: Text('No categories found')),
        );
      }

      return DefaultTabController(
        length: categories.length,
        child: Scaffold(
          appBar: TAppBar(
            title: Text(
              'Store',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            action: [
              TCartCounterIcon(
                onPressed: () => Get.to(() => const CartScreen()),
              ),
            ],
          ),
          body: NestedScrollView(
            headerSliverBuilder: (_, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  automaticallyImplyLeading: false,
                  pinned: true,
                  floating: true,
                  expandedHeight: 420,
                  backgroundColor:
                      dark ? AppColors.darkSurface : AppColors.surface,
                  flexibleSpace: Padding(
                    padding: const EdgeInsets.all(TSizes.defaultSpace),
                    child: ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: TSizes.spaceBtwItems),
                        const TSearchContainer(
                          text: 'Search groceries, staples...',
                          showBorder: true,
                          showBackground: false,
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: TSizes.spaceBtwSections),
                        TSectionHeading(
                          title: 'Featured Brands',
                          onPressed: () =>
                              Get.to(() => const AllBrandsScreen()),
                        ),
                        const SizedBox(height: TSizes.spaceBtwItems / 1.5),
                        Obx(() {
                          final featuredBrands =
                              productController.brands.take(4).toList();
                          if (featuredBrands.isEmpty) {
                            return const SizedBox(
                              height: 80,
                              child: Center(child: Text('Loading brands...')),
                            );
                          }
                          return TGridLayout(
                            itemCount: featuredBrands.length,
                            mainAxisExtent: 80,
                            itemBuilder: (_, index) {
                              final brand = featuredBrands[index];
                              return TBrandCard(
                                showBorder: true,
                                brand: brand,
                                onTap: () => Get.to(
                                  () => BrandProducts(brand: brand),
                                ),
                              );
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                  bottom: TTabBar(
                    tabs: categories
                        .map((category) => Tab(text: category.name))
                        .toList(),
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: categories
                  .map((category) => TCategoryTab(category: category))
                  .toList(),
            ),
          ),
        ),
      );
    });
  }
}
