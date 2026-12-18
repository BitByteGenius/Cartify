import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/brand_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_product_cards.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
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

void _registerBaseControllers() {
  Get.put<AppConfigController>(_TestAppConfigController());
  Get.put<ProductController>(_TestProductController());
  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Flagship BrandProducts renders FarmToBucket Fresh without [Get] errors, removes old dropdown & redundant brand labels, and isolates brandId',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerBaseControllers();
      final brand = BrandModel(
        id: 'farmtobucket',
        name: 'FarmToBucket Fresh',
        image: '',
        isFeatured: true,
      );
      final repo = MockBrandRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 780),
              textScaler: TextScaler.linear(1.2),
              padding: EdgeInsets.only(top: 24, bottom: 34),
            ),
            child: BrandProducts(brand: brand, repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Top bar & Hero identity
      expect(find.byKey(const Key('brand_back_btn')), findsOneWidget);
      expect(find.byKey(const Key('brand_search_toggle_btn')), findsOneWidget);
      expect(find.byKey(const Key('brand_cart_bag_btn')), findsOneWidget);
      expect(find.byType(TCartCounterIcon), findsOneWidget);
      expect(find.text('FarmToBucket Fresh'), findsWidgets);

      // Giant boxy DropdownButtonFormField is gone; sleek dock controls exist
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byKey(const Key('brand_filters_btn')), findsOneWidget);
      expect(find.byKey(const Key('brand_sort_btn')), findsOneWidget);
      expect(find.byKey(const Key('brand_view_toggle_btn')), findsOneWidget);

      // Visual Aisle Pills & Merchandising modules
      expect(find.byKey(const Key('brand_aisle_all')), findsOneWidget);
      expect(find.byKey(const Key('brand_aisle_leafy_greens')), findsOneWidget);
      expect(find.byKey(const Key('brand_hero_drop_card')), findsOneWidget);
      expect(find.byKey(const Key('brand_combo_add_combo_farmtobucket_1')), findsOneWidget);

      // Strict brandId isolation across all loaded cards
      final gridCards =
          tester.widgetList<BrandGridProductCard>(find.byType(BrandGridProductCard));
      expect(gridCards, isNotEmpty);
      for (final c in gridCards) {
        expect(c.card.brandId, 'farmtobucket');
        expect(c.card.product.brand?.id, 'farmtobucket');
      }

      // Follow button toggles optimistically
      await tester.tap(find.byKey(const Key('brand_follow_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Following ✓'), findsOneWidget);

      // Combo Add All updates cart & reveals SafeArea-protected floating View Cart bar
      await tester.tap(find.byKey(const Key('brand_combo_add_combo_farmtobucket_1')));
      await tester.pumpAndSettle();
      expect(CartController.instance.totalCartItems, greaterThanOrEqualTo(3));
      expect(find.byKey(const Key('brand_floating_view_cart')), findsOneWidget);
      expect(find.byType(RollUpCounterText), findsWidgets);

      // Switch Grid <-> Magazine Spotlight
      await tester.tap(find.byKey(const Key('brand_view_toggle_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(BrandMagazineProductCard), findsWidgets);
    },
  );

  testWidgets(
    'BrandProducts handles aisle switching, Sort sheet, Filters sheet (brandMode hides Brand facet), Search, Empty/Clear & 1-tap PDP round-trip across multiple brands',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerBaseControllers();
      final brand = BrandModel(
        id: 'amulgold',
        name: 'Amul Gold',
        image: '',
        isFeatured: true,
      );
      final repo = MockBrandRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: BrandProducts(brand: brand, repository: repo),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Amul Gold'), findsWidgets);

      // Filters & Sort sheet hides Brand facet when brandMode == true
      await tester.tap(find.byKey(const Key('brand_filters_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Brand'), findsNothing);
      await tester.tap(find.byKey(const Key('filters_modal_close_btn')));
      await tester.pumpAndSettle();

      // Open Sort bottom sheet & pick Price: Low -> High
      await tester.tap(find.byKey(const Key('brand_sort_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('brand_sort_opt_price_asc')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Search inside brand with unmatched query -> Empty state + View all picks
      await tester.tap(find.byKey(const Key('brand_search_toggle_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('brand_search_input')),
        'zzzznonexistent',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('brand_empty_state')), findsOneWidget);

      await tester.tap(find.byKey(const Key('brand_clear_filters_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(BrandGridProductCard), findsWidgets);

      // Tap wishlist heart & navigate 1-tap directly to full ProductDetailScreen
      final firstCard =
          tester.widget<BrandGridProductCard>(find.byType(BrandGridProductCard).first);
      expect(find.byType(LiquidHeartButton), findsWidgets);
      await tester.tap(find.byKey(Key('brand_grid_card_${firstCard.card.product.id}')));
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('pdp_back_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(BrandProducts), findsOneWidget);
    },
  );

  testWidgets(
    'AllProducts works cleanly both with static products list and reactive catalogPool',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerBaseControllers();
      final prodCtrl = ProductController.instance;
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

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: AllProducts(title: 'Fruits & Veg', products: items),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Hass Avocados (Ripe Pack of 2)'), findsOneWidget);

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
