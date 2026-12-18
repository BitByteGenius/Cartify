import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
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
    final cfg = AppConfigController.orRegister.config.value;
    final sortOptions = cfg.catalogSortOptions;
    final dark = THelperFunction.isDarkMode(context);

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          cfg.searchScreenTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live search input (300ms debounced + cancels stale requests)
            TextField(
              controller: searchController.searchTextController,
              textInputAction: TextInputAction.search,
              onChanged: searchController.onSearchChanged,
              onSubmitted: (_) => searchController.performSearch(),
              decoration: InputDecoration(
                hintText: cfg.searchScreenHint,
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
                    '${searchController.searchResults.length}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (sortOptions.isNotEmpty)
                  Obx(() {
                    final currentSort = sortOptions.contains(
                      searchController.selectedSort.value,
                    )
                        ? searchController.selectedSort.value
                        : sortOptions.first;
                    return DropdownButton<String>(
                      value: currentSort,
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
                    );
                  }),
              ],
            ),
            const SizedBox(height: TSizes.sm),

            // Lazy Paginated Results Grid with Loading / Empty / Error States
            Expanded(
              child: Obx(() {
                if (searchController.isLoading.value &&
                    searchController.searchResults.isEmpty) {
                  return const SingleChildScrollView(
                    child: TVerticalProductShimmer(),
                  );
                }

                if (searchController.hasError.value &&
                    searchController.searchResults.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 52,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: TSizes.sm),
                        Text(
                          searchController.errorMessage.value.isNotEmpty
                              ? searchController.errorMessage.value
                              : cfg.errorGenericSubtitle,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: TSizes.sm),
                        ElevatedButton(
                          onPressed: () => searchController.performSearch(),
                          child: Text(cfg.retryLabel),
                        ),
                      ],
                    ),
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
                          cfg.noSearchResultsPrefix,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: TSizes.xs),
                        TextButton(
                          onPressed: searchController.clearSearch,
                          child: Text(cfg.resetFiltersLabel),
                        ),
                      ],
                    ),
                  );
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 200) {
                      searchController.loadNextPage();
                    }
                    return false;
                  },
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    slivers: [
                      TSliverGridLayout(
                        itemCount: searchController.searchResults.length,
                        itemBuilder: (_, index) => RepaintBoundary(
                          child: TProductCardVertical(
                            product: searchController.searchResults[index],
                          ),
                        ),
                      ),
                      if (searchController.isLoadingMore.value)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ),
                        ),
                    ],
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
