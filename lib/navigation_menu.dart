import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/personalization/screens/settings/settings.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/screens/home/widgets/home.dart';
import 'package:cartify/features/shop/screens/store/store.dart';
import 'package:cartify/features/shop/screens/wishlist/wishlist.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  /// Compact height of the floating capsule navigation pill itself.
  static const double floatingBarHeight = 64.0;

  /// Horizontal outer margin on each side of the floating pill.
  static const double floatingBarHorizontalMargin = 16.0;

  /// Gap between the floating pill and the system safe-area bottom inset.
  static const double floatingBarBottomMargin = 10.0;

  /// Corner radius giving the navigation bar a full capsule silhouette.
  static const double floatingBarRadius = 36.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final ext = OjiKartThemeExtension.of(context);
    final controller = Get.put(NavigationController());
    final accountLabel =
        AppConfigController.orRegister.config.value.accountTabLabel;
    final borderRadius = BorderRadius.circular(floatingBarRadius);

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Iconsax.home),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Iconsax.shop),
        label: 'Store',
      ),
      const NavigationDestination(
        icon: Icon(Iconsax.heart),
        label: 'Wishlist',
      ),
      NavigationDestination(
        icon: const Icon(Iconsax.user),
        label: accountLabel.isNotEmpty ? accountLabel : 'Account',
      ),
    ];

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            floatingBarHorizontalMargin,
            0,
            floatingBarHorizontalMargin,
            floatingBarBottomMargin,
          ),
          child: RepaintBoundary(
            child: Container(
              key: const Key('floating_bottom_nav_pill'),
              height: floatingBarHeight,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: borderRadius,
                border: isDark
                    ? Border.all(
                        color: colorScheme.outline,
                        width: 0.8,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Obx(
                () => NavigationBar(
                  height: floatingBarHeight,
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor: ext.successTint,
                  selectedIndex: controller.selectedIndex.value,
                  onDestinationSelected: (index) =>
                      controller.selectedIndex.value = index,
                  destinations: destinations,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;

  final screens = [
    const HomeScreen(),
    const StoreScreen(),
    const FavouriteScreen(),
    const SettingsScreen(),
  ];
}
