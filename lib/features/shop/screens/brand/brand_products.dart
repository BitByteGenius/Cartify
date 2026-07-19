import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/products/sortable/sortable_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class BrandProducts extends StatelessWidget {
  const BrandProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: TAppBar(title: Text('Nike')),
      body: SingleChildScrollView(
        child: Padding(padding: EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          children: [
            //--_Brand Detais----
            TBrandCard(showBorder: true),
            SizedBox(height: TSizes.spaceBtwSections),

            TShortableProducts(),
          ],
        ),
        ),
      ),
    );
  }
}