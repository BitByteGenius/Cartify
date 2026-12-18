import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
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
    final cfg = AppConfigController.orRegister.config.value;

    return Scaffold(
      appBar: TAppBar(
        title: Text(
          cfg.brandsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: Obx(() {
        if (controller.brandsLoading.value && controller.brands.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.brandsError.value.isNotEmpty &&
            controller.brands.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.brandsError.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: TSizes.sm),
                  ElevatedButton(
                    onPressed: () =>
                        controller.fetchBrands(forceRefresh: true),
                    child: Text(cfg.retryLabel),
                  ),
                ],
              ),
            ),
          );
        }
        if (controller.brands.isEmpty) {
          return Center(child: Text(cfg.noBrandsText));
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                TSizes.defaultSpace,
                TSizes.defaultSpace,
                TSizes.defaultSpace,
                TSizes.spaceBtwItems,
              ),
              sliver: SliverToBoxAdapter(
                child: TSectionHeading(
                  title: cfg.trustedBrandsTitle,
                  showActionButton: false,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                TSizes.defaultSpace,
                0,
                TSizes.defaultSpace,
                TSizes.defaultSpace,
              ),
              sliver: TSliverGridLayout(
                itemCount: controller.brands.length,
                mainAxisExtent: 84,
                itemBuilder: (context, index) {
                  final brand = controller.brands[index];
                  return RepaintBoundary(
                    child: TBrandCard(
                      showBorder: true,
                      compact: true,
                      brand: brand,
                      onTap: () => Get.to(() => BrandProducts(brand: brand)),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
