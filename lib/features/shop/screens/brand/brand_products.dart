import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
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
    final cfg = AppConfigController.orRegister.config.value;

    return Scaffold(
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          resolvedBrand.name.isNotEmpty ? resolvedBrand.name : cfg.brandsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Obx(() {
        final items = resolvedBrand.id.isNotEmpty
            ? controller.getProductsForBrand(resolvedBrand.id)
            : controller.catalogPool;
        return TShortableProducts(
          header: TBrandCard(showBorder: true, brand: resolvedBrand),
          products: items,
        );
      }),
    );
  }
}
