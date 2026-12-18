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

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final controller = Get.put(NavigationController());
    final accountLabel =
        AppConfigController.orRegister.config.value.accountTabLabel;

    return Scaffold(
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: ext.hairline, width: 0.8),
            ),
          ),
          child: NavigationBar(
            height: 76,
            elevation: 0,
            selectedIndex: controller.selectedIndex.value,
            onDestinationSelected: (index) =>
                controller.selectedIndex.value = index,
            backgroundColor: ext.cardBg,
            indicatorColor: ext.successTint,
            destinations: [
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
            ],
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
