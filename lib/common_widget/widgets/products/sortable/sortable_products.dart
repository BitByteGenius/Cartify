import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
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
  });

  final List<ProductModel>? products;

  @override
  State<TShortableProducts> createState() => _TShortableProductsState();
}

class _TShortableProductsState extends State<TShortableProducts> {
  String _selectedSort = 'Popularity';

  static const _sortOptions = [
    'Name',
    'Higher Price',
    'Lower Price',
    'Sale',
    'Newest',
    'Popularity',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());

    return Obx(() {
      if (widget.products == null &&
          controller.allProductsLoading.value &&
          controller.catalogPool.isEmpty) {
        return const TVerticalProductShimmer();
      }

      final baseList = widget.products ?? controller.catalogPool;
      final sorted = controller.sortProductsList(_selectedSort, baseList);

      return Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedSort,
            decoration: const InputDecoration(prefixIcon: Icon(Iconsax.sort)),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedSort = value);
              }
            },
            items: _sortOptions
                .map(
                  (option) =>
                      DropdownMenuItem(value: option, child: Text(option)),
                )
                .toList(),
          ),
          const SizedBox(height: TSizes.spaceBtwSections),
          if (sorted.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwSections),
              child: Text(
                'No products found',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            TGridLayout(
              itemCount: sorted.length,
              itemBuilder: (_, index) =>
                  TProductCardVertical(product: sorted[index]),
            ),
        ],
      );
    });
  }
}
