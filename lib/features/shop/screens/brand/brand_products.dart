import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/common_widget/widgets/shimmers/vertical_product_shimmmer.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BrandProducts extends StatelessWidget {
  const BrandProducts({super.key, this.brand});

  final BrandModel? brand;

  BrandModel _resolveBrand(ProductController controller) {
    if (brand != null) return brand!;
    return controller.brands.isNotEmpty
        ? controller.brands.first
        : BrandModel.empty();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final cfg = AppConfigController.orRegister.config.value;

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: brand != null
            ? Text(
                brand!.name.isNotEmpty ? brand!.name : cfg.brandsTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              )
            : Obx(() {
                final resolved = _resolveBrand(controller);
                return Text(
                  resolved.name.isNotEmpty ? resolved.name : cfg.brandsTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                );
              }),
      ),
      body: Obx(() {
        final resolvedBrand = _resolveBrand(controller);
        final isLoading = controller.allProductsLoading.value;
        final error = controller.allProductsError.value;
        final items = resolvedBrand.id.isNotEmpty
            ? controller.getProductsForBrand(resolvedBrand.id)
            : controller.catalogPool;

        if (isLoading && items.isEmpty) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(TSizes.defaultSpace),
            child: TVerticalProductShimmer(),
          );
        }

        if (error.isNotEmpty && items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error, textAlign: TextAlign.center),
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

        return TShortableProducts(
          header: TBrandCard(showBorder: true, brand: resolvedBrand),
          products: items,
        );
      }),
    );
  }
}
