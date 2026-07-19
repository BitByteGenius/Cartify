import 'package:cartify/common_widget/widgets/brands/brand_show_case.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class TCategoryTab extends StatelessWidget {
  const TCategoryTab({super.key,required  this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),

          child: Column(
            children: [
              //---Brand Showcase---
              const TBrandShowcase(
                images: [
                  TImage.productImage1,
                  TImage.productImage4,
                  TImage.productImage3,
                ],
              ),
              const TBrandShowcase(
                images: [
                  TImage.productImage1,
                  TImage.productImage4,
                  TImage.productImage3,
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwItems),

              //---Products---
              TSectionHeading(title: 'You might Like', onPressed: () {}),
              const SizedBox(height: TSizes.spaceBtwItems),
              TGridLayout(
                itemCount: 4,
                itemBuilder: (_, index) =>  TProductCardVertical(product: ProductModel.empty(),),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
            ],
          ),
        ),
      ],
    );
  }
}
