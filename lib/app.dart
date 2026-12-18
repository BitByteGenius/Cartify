import 'package:cartify/bindings/general_bindings.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final configController = AppConfigController.orRegister;

    return Obx(() {
      final cfg = configController.config.value;
      return GetMaterialApp(
        title: cfg.appName,
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        initialBinding: GeneralBindings(),
        getPages: AppRoutes.pages,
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
