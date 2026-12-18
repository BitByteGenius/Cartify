import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/device/device_utility.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TTabBar extends StatelessWidget implements PreferredSizeWidget {
  const TTabBar({
    super.key,
    required this.tabs,
    this.controller,
  });

  final List<Widget> tabs;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    return Material(
      color: dark ? AppColors.darkSurface : AppColors.surface,
      child: TabBar(
        controller: controller,
        tabs: tabs,
        isScrollable: true,
        indicatorColor: dark ? AppColors.primaryLight : AppColors.primary,
        labelColor: dark ? AppColors.primaryLight : AppColors.primary,
        unselectedLabelColor: dark ? AppColors.darkHint : AppColors.hint,
        dividerColor: dark ? AppColors.darkDivider : AppColors.divider,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(TDeviceUtils.getAppBarHeight());
}
