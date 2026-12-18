import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/screens/home/widgets/bento_promo_grid.dart';
import 'package:cartify/features/shop/screens/home/widgets/dynamic_category_tab_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/welcome_hero_banner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Complete OjiKart dynamic promotional header block:
/// - Rich magenta/crimson-pink gradient container (`#D11157` -> `#C60E50`)
///   with `bottomLeft: 24dp`, `bottomRight: 24dp` rounded bottom corners
/// - [DynamicCategoryTabBar] linked to Popular Categories
/// - [WelcomeHeroBanner] ("Welcome, foodie!")
/// - [BentoPromoGrid] (2-column asymmetric deal cards)
class OjiKartPromoHeaderSection extends StatelessWidget {
  const OjiKartPromoHeaderSection({
    super.key,
    this.topBorderRadius = 0.0,
    this.includeTabBar = true,
  });

  final double topBorderRadius;
  final bool includeTabBar;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HomePromoController>()
        ? HomePromoController.instance
        : Get.put(HomePromoController());

    return Obx(() {
      final hero = controller.heroConfig.value;

      return Container(
        key: const Key('ojikart_promo_header_container'),
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              hero.containerGradientStart,
              hero.containerGradientEnd,
            ],
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(topBorderRadius),
            topRight: Radius.circular(topBorderRadius),
            bottomLeft: Radius.circular(hero.bottomRadius),
            bottomRight: Radius.circular(hero.bottomRadius),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: includeTabBar ? 6 : 0, bottom: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (includeTabBar)
                Obx(
                  () => DynamicCategoryTabBar(
                    tabs: controller.tabs.toList(),
                    selectedIndex: controller.selectedTabIndex.value,
                    onTabSelected: controller.selectTab,
                  ),
                ),
              RepaintBoundary(child: WelcomeHeroBanner(config: hero)),
              RepaintBoundary(
                child: Obx(
                  () => BentoPromoGrid(
                    banners: controller.bentoBanners.toList(),
                    onBannerTap: controller.handleBannerTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
