import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TShortableProducts extends StatefulWidget {
  const TShortableProducts({
    super.key,
    this.products,
    this.header,
  });

  final List<ProductModel>? products;
  final Widget? header;

  @override
  State<TShortableProducts> createState() => _TShortableProductsState();
}

class _TShortableProductsState extends State<TShortableProducts> {
  String? _selectedSort;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final cfg = AppConfigController.orRegister.config.value;
    final sortOptions = cfg.catalogSortOptions;
    final activeSort =
        (_selectedSort != null && sortOptions.contains(_selectedSort))
            ? _selectedSort!
            : (sortOptions.isNotEmpty ? sortOptions.first : 'Popularity');

    return Obx(() {
      if (widget.products == null &&
          controller.allProductsLoading.value &&
          controller.catalogPool.isEmpty) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(TSizes.defaultSpace),
          child: TVerticalProductShimmer(),
        );
      }

      if (widget.products == null &&
          controller.allProductsError.value.isNotEmpty &&
          controller.catalogPool.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.allProductsError.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: TSizes.sm),
                ElevatedButton(
                  onPressed: controller.fetchAllProducts,
                  child: Text(cfg.retryLabel),
                ),
              ],
            ),
          ),
        );
      }

      final baseList = widget.products ?? controller.catalogPool;
      final sorted = controller.sortProductsList(activeSort, baseList);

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
                  if (widget.header != null) ...[
                    widget.header!,
                    const SizedBox(height: TSizes.spaceBtwSections),
                  ],
                  if (sortOptions.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: activeSort,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Iconsax.sort),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSort = value);
                        }
                      },
                      items: sortOptions
                          .map(
                            (option) => DropdownMenuItem(
                              value: option,
                              child: Text(option),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: TSizes.spaceBtwSections),
                ],
              ),
            ),
          ),
          if (sorted.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: TSizes.spaceBtwSections,
                ),
                child: Center(
                  child: Text(
                    cfg.emptyCategoryTitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                TSizes.defaultSpace,
                0,
                TSizes.defaultSpace,
                TSizes.defaultSpace,
              ),
              sliver: TSliverGridLayout(
                itemCount: sorted.length,
                itemBuilder: (_, index) => RepaintBoundary(
                  child: TProductCardVertical(product: sorted[index]),
                ),
              ),
            ),
        ],
      );
    });
  }
}
