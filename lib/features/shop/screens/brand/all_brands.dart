import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());

    return Scaffold(
      appBar: TAppBar(
        title: Text('Brands', style: Theme.of(context).textTheme.headlineSmall),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              const TSectionHeading(title: 'Trusted Brands', showActionButton: false),
              const SizedBox(height: TSizes.spaceBtwItems),
              Obx(() {
                if (controller.brandsLoading.value && controller.brands.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.brands.isEmpty) {
                  return const Center(child: Text('No brands available'));
                }
                return TGridLayout(
                  itemCount: controller.brands.length,
                  mainAxisExtent: 80,
                  itemBuilder: (context, index) {
                    final brand = controller.brands[index];
                    return TBrandCard(
                      showBorder: true,
                      brand: brand,
                      onTap: () => Get.to(() => BrandProducts(brand: brand)),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
