import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AllProducts extends StatelessWidget {
  const AllProducts({
    super.key,
    this.title = 'Popular Groceries',
    this.products,
  });

  final String title;
  final List<ProductModel>? products;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TAppBar(
        title: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: TShortableProducts(products: products),
        ),
      ),
    );
  }
}
