import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/search_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final searchController = Get.isRegistered<TSearchController>()
        ? TSearchController.instance
        : Get.put(TSearchController());
    final categoryController = Get.isRegistered<CategoryController>()
        ? CategoryController.instance
        : Get.put(CategoryController());
    final dark = THelperFunction.isDarkMode(context);

    const sortOptions = [
      'Popularity',
      'Lower Price',
      'Higher Price',
      'Sale',
      'Name',
    ];

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'Search Groceries',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live search input
            TextField(
              controller: searchController.searchTextController,
              textInputAction: TextInputAction.search,
              onChanged: (_) => searchController.performSearch(),
              onSubmitted: (_) => searchController.performSearch(),
              decoration: InputDecoration(
                hintText: 'Search apples, milk, rice, coffee...',
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: Obx(
                  () => searchController.searchQuery.value.isNotEmpty ||
                          searchController.selectedCategoryId.value.isNotEmpty
                      ? IconButton(
                          onPressed: searchController.clearSearch,
                          icon: const Icon(Iconsax.close_circle),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwItems),

            // Category Filter Chips
            Obx(() {
              final cats = categoryController.featuredCategories;
              if (cats.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  separatorBuilder: (_, _) => const SizedBox(width: TSizes.sm),
                  itemBuilder: (_, index) {
                    final cat = cats[index];
                    return Obx(() {
                      final isSelected =
                          searchController.selectedCategoryId.value == cat.id;
                      return ChoiceChip(
                        label: Text(cat.name),
                        selected: isSelected,
                        onSelected: (_) =>
                            searchController.selectCategory(cat.id),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.onPrimary
                              : (dark ? AppColors.darkHeading : AppColors.heading),
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      );
                    });
                  },
                ),
              );
            }),
            const SizedBox(height: TSizes.sm),

            // Sort Dropdown & Result Count
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Text(
                    '${searchController.searchResults.length} items found',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Obx(
                  () => DropdownButton<String>(
                    value: searchController.selectedSort.value,
                    underline: const SizedBox.shrink(),
                    icon: const Icon(Iconsax.sort, size: 18),
                    items: sortOptions
                        .map(
                          (opt) => DropdownMenuItem(
                            value: opt,
                            child: Text(opt),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) searchController.selectSort(value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: TSizes.sm),

            // Results Grid
            Expanded(
              child: Obx(() {
                if (searchController.isLoading.value) {
                  return const SingleChildScrollView(
                    child: TVerticalProductShimmer(),
                  );
                }

                if (searchController.searchResults.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Iconsax.search_status,
                          size: 56,
                          color: AppColors.hint,
                        ),
                        const SizedBox(height: TSizes.sm),
                        Text(
                          'No groceries matched your search',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: TSizes.xs),
                        TextButton(
                          onPressed: searchController.clearSearch,
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: TGridLayout(
                    itemCount: searchController.searchResults.length,
                    itemBuilder: (_, index) => TProductCardVertical(
                      product: searchController.searchResults[index],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
