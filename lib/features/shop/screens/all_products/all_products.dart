import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/cart/floating_view_cart_capsule.dart';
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
      body: Stack(
        children: [
          TShortableProducts(products: products),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: FloatingViewCartCapsule(
                pillKey: Key('all_products_floating_view_cart'),
                includeBottomSafeArea: true,
                bottomPadding: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
