import 'package:cartify/common_widget/widgets/shimmers/category_shimers.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/home/widgets/category_portrait_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class THomeCategories extends StatelessWidget {
  const THomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());

    return Obx(() {
      if (categoryController.isLoading.value) {
        return const TCategoryShimmer();
      }

      if (categoryController.featuredCategories.isEmpty) {
        return SizedBox(
          height: 100,
          child: Center(
            child: Text(
              'No categories available',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .apply(color: AppColors.onPrimary),
            ),
          ),
        );
      }

      return SizedBox(
        height: 100,
        child: ListView.separated(
          key: const Key('home_categories_list'),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 16),
          itemCount: categoryController.featuredCategories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, index) {
            final category = categoryController.featuredCategories[index];
            return CategoryPortraitCard(
              image: category.image,
              title: category.name,
              onTap: () => Get.to(
                () => CategoryProductListingScreen(
                  categoryId: category.id,
                  categoryName: category.name,
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
