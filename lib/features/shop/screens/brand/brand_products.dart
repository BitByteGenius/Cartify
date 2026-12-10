import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BrandProducts extends StatelessWidget {
  const BrandProducts({super.key, this.brand});

  final BrandModel? brand;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final resolvedBrand = brand ??
        (controller.brands.isNotEmpty
            ? controller.brands.first
            : BrandModel.empty());

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          resolvedBrand.name.isNotEmpty ? resolvedBrand.name : 'Brand Products',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              TBrandCard(showBorder: true, brand: resolvedBrand),
              const SizedBox(height: TSizes.spaceBtwSections),
              Obx(() {
                final items = resolvedBrand.id.isNotEmpty
                    ? controller.getProductsForBrand(resolvedBrand.id)
                    : controller.catalogPool;
                return TShortableProducts(products: items);
              }),
            ],
          ),
        ),
      ),
    );
  }
}
