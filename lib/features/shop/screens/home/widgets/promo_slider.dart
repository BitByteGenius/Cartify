import 'package:carousel_slider/carousel_slider.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/container/circular_container.dart';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TPromoSlider extends StatelessWidget {
  const TPromoSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BannerController());
    final dark = THelperFunction.isDarkMode(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return const TShimmerEffect(width: double.infinity, height: 190);
      }

      if (controller.banners.isEmpty) {
        return const Center(child: Text('No Banners Found'));
      } else {
        return Column(
          children: [
            CarouselSlider(
              options: CarouselOptions(
                height: 185,
                viewportFraction: 1,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                onPageChanged: (index, _) =>
                    controller.updatePageIndicator(index),
              ),
              items: controller.banners
                  .map(
                    (banner) => TRoundedImage(
                      width: double.infinity,
                      imageUrl: banner.imageUrl,
                      fit: BoxFit.cover,
                      isNetworkImage: banner.imageUrl.startsWith('http'),
                      onPressed: () {
                        if (banner.targetScreen.isNotEmpty) {
                          Get.toNamed(banner.targetScreen);
                        }
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: TSizes.spaceBtwItems),
            Center(
              child: Obx(
                () => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < controller.banners.length; i++)
                      TCircularContainer(
                        width: 20,
                        height: 4,
                        margin: const EdgeInsets.only(right: 10),
                        backgroundColor:
                            controller.carousalCurrentIndex.value == i
                                ? (dark
                                    ? AppColors.primaryLight
                                    : AppColors.primary)
                                : (dark
                                    ? AppColors.darkBorder
                                    : AppColors.border),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }
    });
  }
}
