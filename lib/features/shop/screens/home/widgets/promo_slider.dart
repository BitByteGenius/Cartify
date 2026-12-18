import 'dart:async';
import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TPromoSlider extends StatefulWidget {
  const TPromoSlider({super.key});

  @override
  State<TPromoSlider> createState() => _TPromoSliderState();
}

class _TPromoSliderState extends State<TPromoSlider> {
  late final PageController _pageController;
  Timer? _autoPlayTimer;
  bool _userDragging = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.93);
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _userDragging || !_pageController.hasClients) return;
      final ctrl = Get.isRegistered<BannerController>()
          ? BannerController.instance
          : null;
      if (ctrl == null || ctrl.banners.length <= 1) return;
      final nextIndex =
          (ctrl.carousalCurrentIndex.value + 1) % ctrl.banners.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<BannerController>()
        ? BannerController.instance
        : Get.put(BannerController());
    final dark = THelperFunction.isDarkMode(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: TShimmerEffect(width: double.infinity, height: 176),
        );
      }

      if (controller.hasError.value && controller.banners.isEmpty) {
        final cfg = AppConfigController.orRegister.config.value;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : cfg.errorGenericSubtitle),
              const SizedBox(width: 10),
              TextButton(
                onPressed: () => controller.fetchBanners(forceRefresh: true),
                child: Text(cfg.retryLabel),
              ),
            ],
          ),
        );
      }

      if (controller.banners.isEmpty) {
        return Center(
          child: Text(AppConfigController.orRegister.config.value.noBannersText),
        );
      }

      return Column(
        children: [
          SizedBox(
            height: 176,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification &&
                    notification.dragDetails != null) {
                  _userDragging = true;
                } else if (notification is ScrollEndNotification) {
                  _userDragging = false;
                }
                return false;
              },
              child: PageView.builder(
                key: const Key('home_banner_pageview'),
                controller: _pageController,
                allowImplicitScrolling: true,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                itemCount: controller.banners.length,
                onPageChanged: controller.updatePageIndicator,
                itemBuilder: (_, index) {
                  final banner = controller.banners[index];
                  return RepaintBoundary(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: TRoundedImage(
                        width: double.infinity,
                        height: 176,
                        borderRadius: 18,
                        imageUrl: banner.imageUrl,
                        fit: BoxFit.cover,
                        isNetworkImage: banner.imageUrl.startsWith('http'),
                        onPressed: () {
                          if (banner.targetScreen.isNotEmpty) {
                            Get.toNamed(banner.targetScreen);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < controller.banners.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width:
                        controller.carousalCurrentIndex.value == i ? 22 : 7,
                    height: 5,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: controller.carousalCurrentIndex.value == i
                          ? (dark ? AppColors.primaryLight : AppColors.primary)
                          : (dark ? AppColors.darkBorder : AppColors.border),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
