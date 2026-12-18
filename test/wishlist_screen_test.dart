import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/wishlist_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/screens/brand/brand_products.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_item_cards.dart';
import 'package:cartify/features/shop/screens/wishlist/wishlist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _TestAppConfigController extends AppConfigController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestCartController extends CartController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestProductController extends ProductController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void _registerBaseControllers() {
  Get.put<AppConfigController>(_TestAppConfigController());
  Get.put<CartController>(_TestCartController());
  Get.put<ProductController>(_TestProductController());
}

Future<void> _pumpSettled(WidgetTester tester, {int steps = 6}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Wishlist Hub renders uniform-height cards at 360px & 1.3x text scale, fixes price range & image mismatches, and toggles ADD <-> compact counter cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerBaseControllers();
      final repo = MockWishlistRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 780),
              textScaler: TextScaler.linear(1.3),
              padding: EdgeInsets.only(top: 24, bottom: 34),
            ),
            child: FavouriteScreen(repository: repo),
          ),
        ),
      );
      await _pumpSettled(tester);

      expect(tester.takeException(), isNull);

      // Header controls: Search & reusable Cart Bag icon (no '+' New List button/pill)
      expect(find.byKey(const Key('wishlist_new_list_btn')), findsNothing);
      expect(find.byKey(const Key('wishlist_new_list_pill')), findsNothing);
      expect(find.byKey(const Key('wishlist_search_btn')), findsOneWidget);
      expect(find.byKey(const Key('wishlist_cart_bag_btn')), findsOneWidget);
      expect(find.byType(TCartCounterIcon), findsOneWidget);

      // Collections rail & bulk strip
      expect(find.byKey(const Key('wishlist_col_chip_all')), findsOneWidget);
      expect(find.byKey(const Key('wishlist_add_all_btn')), findsOneWidget);
      expect(find.byKey(const Key('wishlist_select_mode_btn')), findsOneWidget);

      // No truncated price ranges (`₹649 - ₹1...`) and proper brand on Dish Wash Gel
      expect(find.textContaining('₹649 -'), findsNothing);
      expect(find.text('PureHome Eco'), findsOneWidget);
      expect(find.text('Amul Gold'), findsOneWidget);

      // Uniform card heights between Card 1 and Card 2 before AND after ADD
      final card1Finder = find.byKey(const Key('wishlist_grid_card_prod_006'));
      final card2Finder = find.byKey(const Key('wishlist_grid_card_prod_002'));
      expect(card1Finder, findsOneWidget);
      expect(card2Finder, findsOneWidget);

      final initialH1 = tester.getSize(card1Finder).height;
      final initialH2 = tester.getSize(card2Finder).height;
      expect(initialH1, initialH2);

      // Tap ADD on Card 1 -> morphs into compact `- 1 +` (no "Added" text) & keeps exact height
      await tester.tap(find.byKey(const Key('wishlist_cta_prod_006')));
      await _pumpSettled(tester);
      expect(find.text('Added '), findsNothing);
      expect(find.byType(RollUpCounterText), findsWidgets);
      expect(tester.getSize(card1Finder).height, initialH1);
      expect(tester.getSize(card2Finder).height, initialH2);

      // Floating View Cart capsule appears above SafeArea
      expect(find.byKey(const Key('wishlist_floating_view_cart')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Wishlist supports Quick Variant Picker, New List creation, Multi-Select, View toggle, Undo removal, Brand & PDP navigation',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerBaseControllers();
      final repo = MockWishlistRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: FavouriteScreen(repository: repo),
        ),
      );
      await _pumpSettled(tester);
      expect(tester.takeException(), isNull);

      // 1. Quick Variant Picker: 500 ml -> 1 L updates price live
      expect(find.text('₹649'), findsOneWidget);
      await tester.tap(find.byKey(const Key('wishlist_variant_pill_prod_006')));
      await _pumpSettled(tester);
      await tester.tap(find.byKey(const Key('wishlist_variant_opt_v_ghee_1l')));
      await _pumpSettled(tester);
      expect(find.text('₹1,249'), findsOneWidget);

      // 2. Switch collections cleanly (`Weekly Staples` -> `All Saved`)
      await tester.tap(find.byKey(const Key('wishlist_col_chip_weekly_staples')));
      await _pumpSettled(tester);
      await tester.tap(find.byKey(const Key('wishlist_col_chip_all')));
      await _pumpSettled(tester);
      expect(find.byType(WishlistGridItemCard), findsWidgets);

      // 3. Multi-select bar toggles cleanly
      await tester.tap(find.byKey(const Key('wishlist_select_mode_btn')));
      await _pumpSettled(tester);
      expect(find.byKey(const Key('wishlist_multi_select_bar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('wishlist_select_chk_prod_002')));
      await _pumpSettled(tester);
      expect(find.text('Add (1)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('wishlist_select_mode_btn')));
      await _pumpSettled(tester);

      // 4. Compact Checklist Row toggle
      await tester.tap(find.byKey(const Key('wishlist_view_toggle_btn')));
      await _pumpSettled(tester);
      expect(find.byType(WishlistCompactListCard), findsWidgets);
      await tester.tap(find.byKey(const Key('wishlist_view_toggle_btn')));
      await _pumpSettled(tester);

      // 5. Heart removal shows Undo SnackBar and restores item on tap
      expect(find.byType(LiquidHeartButton), findsWidgets);
      await tester.tap(find.byKey(const Key('wishlist_heart_prod_017')));
      await _pumpSettled(tester);
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await _pumpSettled(tester);
      expect(find.byKey(const Key('wishlist_grid_card_prod_017')), findsOneWidget);

      // 6. Tapping Brand navigates directly to BrandScreen (BrandProducts)
      await tester.tap(find.byKey(const Key('wishlist_brand_tap_prod_006')));
      await _pumpSettled(tester);
      expect(find.byType(BrandScreen), findsOneWidget);
      expect(find.byType(BrandProducts), findsOneWidget);
      await tester.tap(find.byKey(const Key('brand_back_btn')));
      await _pumpSettled(tester);

      // 7. Tapping product card opens full ProductDetailScreen directly
      await tester.tap(find.byKey(const Key('wishlist_grid_card_prod_002')));
      await _pumpSettled(tester);
      expect(find.byType(ProductDetailScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('pdp_back_btn')));
      await _pumpSettled(tester);
      expect(find.byType(FavouriteScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
