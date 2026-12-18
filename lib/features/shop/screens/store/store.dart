import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/appbar/tabbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/container/search_container.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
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
    final cfg = AppConfigController.orRegister.config.value;
    final dark = THelperFunction.isDarkMode(context);

    return Obx(() {
      final categories = categoryController.featuredCategories;

      if (categories.isEmpty) {
        return Scaffold(
          appBar: TAppBar(
            title: Text(
              cfg.storeTitle,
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
              : categoryController.hasError.value
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(TSizes.defaultSpace),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              categoryController.errorMessage.value,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: TSizes.sm),
                            ElevatedButton(
                              onPressed: () =>
                                  categoryController.fetchCategories(
                                forceRefresh: true,
                              ),
                              child: Text(cfg.retryLabel),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Center(child: Text(cfg.noCategoriesText)),
        );
      }

      return DefaultTabController(
        length: categories.length,
        child: Scaffold(
          appBar: TAppBar(
            title: Text(
              cfg.storeTitle,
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
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        TSizes.defaultSpace,
                        TSizes.defaultSpace,
                        TSizes.defaultSpace,
                        60,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwItems),
                          TSearchContainer(
                            text: cfg.searchOverlayHint,
                            showBorder: true,
                            showBackground: false,
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: TSizes.spaceBtwSections),
                          TSectionHeading(
                            title: cfg.featuredBrandsTitle,
                            onPressed: () =>
                                Get.to(() => const AllBrandsScreen()),
                          ),
                          const SizedBox(height: TSizes.spaceBtwItems / 1.5),
                          Obx(() {
                            final featuredBrands =
                                productController.brands.take(4).toList();
                            if (featuredBrands.isEmpty) {
                              return SizedBox(
                                height: 80,
                                child: Center(
                                  child: Text(
                                    productController.brandsLoading.value
                                        ? cfg.sendingLabel
                                        : cfg.noBrandsText,
                                  ),
                                ),
                              );
                            }
                            return SizedBox(
                              height: 176,
                              child: GridView.builder(
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: featuredBrands.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: 80,
                                  mainAxisSpacing: TSizes.gridViewSpacing,
                                  crossAxisSpacing: TSizes.gridViewSpacing,
                                ),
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
                              ),
                            );
                          }),
                        ],
                      ),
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
