import 'package:cartify/common_widget/widgets/texts/section_heading.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/checkout/checkout.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/bottom_add_to_cart_widget.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_attributes.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_detail_image_slider.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_meta_data.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/rating_share_widget.dart';
import 'package:cartify/features/shop/screens/product_reviews/product_reviews.dart';
import 'package:cartify/utils/constants/enums.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:readmore/readmore.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    final isVariableProduct =
        product.productType == ProductType.variable.toString() ||
        product.productType == ProductType.variable.name;
    return Scaffold(
      bottomNavigationBar: TBottonAddToCart(product: product),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ----1 Product Image Slider----
            TProductImageSlider(product: product),

            //----2 Product Dtails---
            Padding(
              padding: EdgeInsets.only(
                right: TSizes.defaultSpace,
                left: TSizes.defaultSpace,
                bottom: TSizes.defaultSpace,
              ),
              child: Column(
                children: [
                  //----Rating and share--
                  TRatingAndShare(),

                  //---Price, Tittle Stocks, And Brand---
                  TProductMetaData(product: product),

                  //--- Attributes---
                  if (isVariableProduct) TProductAttributes(product: product),
                  if (isVariableProduct)
                    const SizedBox(height: TSizes.spaceBtwSections),

                  //----Checkout Button----
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final cartController = Get.isRegistered<CartController>()
                            ? CartController.instance
                            : Get.put(CartController());
                        if (cartController.cartItems.isEmpty) {
                          cartController.addToCart(product, quantity: 1);
                        }
                        AuthenticationRepo.instance.requireAuthForCheckout(
                          () => Get.to(() => const CheckoutScreen()),
                        );
                      },
                      child: Text(cfg.checkoutLabel),
                    ),
                  ),
                  const SizedBox(height: TSizes.spaceBtwSections),

                  //--Description
                  TSectionHeading(
                    title: cfg.descriptionTitle,
                    showActionButton: false,
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  ReadMoreText(
                    (product.description ?? '').isNotEmpty
                        ? product.description!
                        : cfg.defaultProductFallbackDescription,
                    trimLines: 2,
                    trimCollapsedText: 'Show more',
                    trimMode: TrimMode.Line,
                    trimExpandedText: 'Less',
                    moreStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    lessStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  // ---Reviews---
                  const Divider(),
                  const SizedBox(height: TSizes.spaceBtwItems),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TSectionHeading(
                        title: cfg.reviewsTitle,
                        showActionButton: false,
                      ),
                      IconButton(
                        onPressed: () => Get.to(
                          () => ProductReviewsScreen(productId: product.id),
                        ),
                        icon: const Icon(Iconsax.arrow_right_3),
                      ),
                    ],
                  ),
                  const SizedBox(height: TSizes.spaceBtwItems),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
