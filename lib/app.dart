import 'package:cartify/bindings/general_bindings.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final configController = AppConfigController.orRegister;
    final themeController = ThemeController.orRegister;

    return Obx(() {
      final cfg = configController.config.value;
      final mode = themeController.themeMode.value;
      final accentKey = themeController.selectedAccentKey.value;
      final amoled = themeController.useTrueBlackAmoled.value;
      final prefScale = themeController.fontScalePreference.value;

      // Touch keys synchronously so Obx rebuilds cleanly on any theme change.
      final _ = '$accentKey|$amoled';

      return GetMaterialApp(
        title: cfg.appName,
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        theme: themeController.lightTheme,
        darkTheme: themeController.darkTheme,
        initialBinding: GeneralBindings(),
        getPages: AppRoutes.pages,
        builder: (ctx, child) {
          if (child == null || (prefScale - 1.0).abs() < 0.001) {
            return child ?? const SizedBox.shrink();
          }
          final currentScale = MediaQuery.textScalerOf(ctx).scale(14.0) / 14.0;
          final combined = (currentScale * prefScale).clamp(0.85, 1.5);
          return MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: TextScaler.linear(combined),
            ),
            child: child,
          );
        },
        home: Scaffold(
          backgroundColor: AppColors.primary,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cfg.appName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  cfg.appTagline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onPrimary.withValues(alpha: 0.85),
                      ),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(color: AppColors.onPrimary),
              ],
            ),
          ),
        ),
      );
    });
  }
}
