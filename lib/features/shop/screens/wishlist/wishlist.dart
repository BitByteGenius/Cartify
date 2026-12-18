import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/icons/t_circular_icon.dart';
import 'package:cartify/common_widget/widgets/layouts/grid_layout.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class FavouriteScreen extends StatelessWidget {
  const FavouriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.isRegistered<WishlistController>()
        ? WishlistController.instance
        : Get.put(WishlistController());
    final cfg = AppConfigController.orRegister.config.value;

    return Scaffold(
      appBar: TAppBar(
        title: Text(
          cfg.wishlistTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        action: [
          TCircularIcon(
            icon: Iconsax.add,
            onPressed: () => Get.to(() => const AllProducts()),
          ),
        ],
      ),
      body: Obx(() {
        final favs = wishlistController.favoriteProducts;
        if (favs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.heart,
                    size: 64,
                    color: AppColors.hint,
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  Text(
                    cfg.emptyWishlistTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: TSizes.xs),
                  Text(
                    cfg.emptyWishlistSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),
                  ElevatedButton(
                    onPressed: () => Get.to(() => const AllProducts()),
                    child: Text(cfg.browseGroceriesLabel),
                  ),
                ],
              ),
            ),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              sliver: TSliverGridLayout(
                itemCount: favs.length,
                itemBuilder: (_, index) => RepaintBoundary(
                  child: TProductCardVertical(product: favs[index]),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
