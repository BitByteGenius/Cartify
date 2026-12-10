import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ImagesController extends GetxController {
  static ImagesController get instance => Get.find();

  // Variable
  RxString selectedProductImage = ''.obs;

  //----Get all images from product and variations
  List<String> getAllProductImages(ProductModel product) {
    // Use Set to add unique images only
    Set<String> images = {};

    //Load thumbnail Images
    if (product.thumbnail.isNotEmpty) {
      images.add(product.thumbnail);
    }

    //Assign Thumbnail as selected images
    selectedProductImage.value = product.thumbnail;

    //Get all image from the product Model if not null
    if (product.images != null) {
      images.addAll(product.images!.where((img) => img.isNotEmpty));
    }

    // Get all images from the product variations if not null
    if (product.productVariations != null &&
        product.productVariations!.isNotEmpty) {
      images.addAll(
        product.productVariations!
            .map((variation) => variation.image)
            .where((img) => img.isNotEmpty),
      );
    }

    return images.toList();
  }

  // Show Image Popup
  void showEnlargedImage(String image) {
    Get.to(
      fullscreenDialog: true,
      () => Dialog.fullscreen(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: TSizes.defaultSpace * 2,
                horizontal: TSizes.defaultSpace,
              ),
              child: image.startsWith('http')
                  ? CachedNetworkImage(imageUrl: image)
                  : image.isNotEmpty
                      ? Image.asset(image)
                      : const Icon(Icons.image_not_supported, size: 64),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 150,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Close'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
