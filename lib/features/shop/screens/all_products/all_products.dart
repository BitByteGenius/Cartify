import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:flutter/material.dart';

class AllProducts extends StatelessWidget {
  const AllProducts({
    super.key,
    this.title,
    this.products,
  });

  final String? title;
  final List<ProductModel>? products;

  @override
  Widget build(BuildContext context) {
    final resolvedTitle =
        title ?? AppConfigController.orRegister.config.value.browseGroceriesLabel;
    return Scaffold(
      appBar: TAppBar(
        title: Text(
          resolvedTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: TShortableProducts(products: products),
    );
  }
}
