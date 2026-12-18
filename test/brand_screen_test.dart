import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _TestProductController extends ProductController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestCartController extends CartController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestWishlistController extends WishlistController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestAppConfigController extends AppConfigController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'BrandProducts(FarmToBucket Fresh) renders without [Get] improper Obx exception',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<AppConfigController>(_TestAppConfigController());
      final prodCtrl = Get.put<ProductController>(_TestProductController());
      final brand = BrandModel(
        id: 'farmtobucket',
        name: 'FarmToBucket Fresh',
        image: '',
        isFeatured: true,
        productsCount: 2,
      );
      prodCtrl.brands.assignAll([brand]);
      prodCtrl.allProducts.assignAll([
        ProductModel(
          id: 'prod_001',
          title: 'Organic Honeycrisp Apples',
          stock: 20,
          price: 220,
          salePrice: 179,
          thumbnail: '',
          productType: 'single',
          brand: brand,
        ),
      ]);
      Get.put<CartController>(_TestCartController());
      Get.put<WishlistController>(_TestWishlistController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: BrandProducts(brand: brand),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('FarmToBucket Fresh'), findsWidgets);
      expect(find.text('Organic Honeycrisp Apples'), findsOneWidget);
    },
  );

  testWidgets(
    'AllProducts works cleanly both with static products list and reactive catalogPool',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<AppConfigController>(_TestAppConfigController());
      final prodCtrl = Get.put<ProductController>(_TestProductController());
      final items = [
        ProductModel(
          id: 'prod_002',
          title: 'Hass Avocados (Ripe Pack of 2)',
          stock: 15,
          price: 240,
          salePrice: 195,
          thumbnail: '',
          productType: 'single',
        ),
      ];
      prodCtrl.allProducts.assignAll(items);
      Get.put<CartController>(_TestCartController());
      Get.put<WishlistController>(_TestWishlistController());

      // Static list mode (e.g. Store -> View all)
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: AllProducts(title: 'Fruits & Veg', products: items),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Hass Avocados (Ripe Pack of 2)'), findsOneWidget);

      // Reactive mode (products == null)
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const AllProducts(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Hass Avocados (Ripe Pack of 2)'), findsOneWidget);
    },
  );
}
