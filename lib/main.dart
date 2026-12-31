import 'package:cartify/core/services/secure_token_storage.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';

Future<void> main() async {
  // ✅ REQUIRED for async initialization
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();

  // Enable edge-to-edge rendering behind transparent status/nav bars
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Getx Local Storage + Encrypted Token Hydration + Instant Theme Bootstrap
  await GetStorage.init();
  await SecureTokenStorage.instance.hydrate();
  ThemeController.bootstrapSync();

  // Initialize Hive for offline caching
  await Hive.initFlutter();
  await Hive.openBox('cart_box');
  await Hive.openBox('wishlist_box');
  await Hive.openBox('user_profile_box');
  await Hive.openBox('products_cache_box');

  // Await Splash until other item load
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Put Authentication Repository
  Get.put(AuthenticationRepo());

  runApp(const App());
}
