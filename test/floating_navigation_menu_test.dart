import 'package:cartify/common_widget/widgets/products/cart/floating_view_cart_capsule.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/home_feed_controller.dart';
import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/store_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/navigation_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _TestAppConfigController extends AppConfigController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestProductController extends ProductController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestCategoryController extends CategoryController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestBannerController extends BannerController {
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

class _TestHomePromoController extends HomePromoController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestHomeFeedController extends HomeFeedController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestStoreController extends StoreController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestUserController extends UserController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestAccountHubController extends AccountHubController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestVendorOnboardingController extends VendorOnboardingController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestThemeController extends ThemeController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void _registerStubControllers() {
  Get.put<AppConfigController>(_TestAppConfigController());
  final loc = Get.put(LocationController(autoInitialize: false));
  loc.selectedLocationType.value = 'Home';
  loc.currentAddress.value = 'Boring Road, Patna 800001';
  Get.put<ProductController>(_TestProductController());
  final catCtrl = Get.put<CategoryController>(_TestCategoryController());
  catCtrl.allCategories.assignAll([
    CategoryModel(id: 'cat_1', name: 'Groceries', image: '', isFeatured: true),
  ]);
  catCtrl.featuredCategories.assignAll(catCtrl.allCategories);
  Get.put<BannerController>(_TestBannerController());
  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
  Get.put<HomePromoController>(_TestHomePromoController());
  Get.put<HomeFeedController>(_TestHomeFeedController());
  Get.put<StoreController>(_TestStoreController());
  Get.put<UserController>(_TestUserController());
  Get.put<AccountHubController>(_TestAccountHubController());
  Get.put<VendorOnboardingController>(_TestVendorOnboardingController());
  Get.put<ThemeController>(_TestThemeController());
}

Future<void> _pumpFrames(WidgetTester tester, {int count = 4}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Floating capsule NavigationMenu', () {
    testWidgets(
      'renders capsule geometry, light surface & soft shadow, clears gesture bar, and switches tabs',
      (tester) async {
        const size = Size(390, 844);
        const gestureBarInset = 24.0;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        _registerStubControllers();
        final theme = AppTheme.lightTheme;

        await tester.pumpWidget(
          GetMaterialApp(
            theme: theme,
            home: const MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: EdgeInsets.only(top: 24, bottom: gestureBarInset),
              ),
              child: NavigationMenu(),
            ),
          ),
        );
        await _pumpFrames(tester);

        expect(tester.takeException(), isNull);

        final pillFinder = find.byKey(const Key('floating_bottom_nav_pill'));
        expect(pillFinder, findsOneWidget);

        // Wrapped in RepaintBoundary
        expect(
          find.ancestor(
            of: pillFinder,
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );

        // Geometry: 16dp horizontal margins, 64dp height, bottom = inset + 10dp
        final rect = tester.getRect(pillFinder);
        expect(rect.left, NavigationMenu.floatingBarHorizontalMargin);
        expect(
          size.width - rect.right,
          NavigationMenu.floatingBarHorizontalMargin,
        );
        expect(rect.height, NavigationMenu.floatingBarHeight);
        expect(
          size.height - rect.bottom,
          gestureBarInset + NavigationMenu.floatingBarBottomMargin,
        );

        // Decoration: surface color, capsule radius, no light border, soft shadow, clipBehavior set
        final container = tester.widget<Container>(pillFinder);
        expect(container.clipBehavior, Clip.antiAlias);
        final dec = container.decoration as BoxDecoration;
        expect(dec.color, theme.colorScheme.surface);
        expect(
          dec.borderRadius,
          BorderRadius.circular(NavigationMenu.floatingBarRadius),
        );
        expect(dec.border, isNull);
        expect(dec.boxShadow, isNotNull);
        expect(dec.boxShadow!.single.blurRadius, inInclusiveRange(20, 24));
        expect(dec.boxShadow!.single.offset, const Offset(0, 8));

        // Obx is scoped strictly inside the pill container around NavigationBar
        expect(
          find.descendant(of: pillFinder, matching: find.byType(Obx)),
          findsOneWidget,
        );

        // Tab labels exist inside the floating pill and switching tabs updates selectedIndex
        final navCtrl = Get.find<NavigationController>();
        expect(find.descendant(of: pillFinder, matching: find.text('Home')), findsOneWidget);
        expect(find.descendant(of: pillFinder, matching: find.text('Store')), findsOneWidget);
        expect(find.descendant(of: pillFinder, matching: find.text('Wishlist')), findsOneWidget);
        expect(find.descendant(of: pillFinder, matching: find.text('Account')), findsOneWidget);

        await tester.tap(find.descendant(of: pillFinder, matching: find.text('Store')));
        await _pumpFrames(tester);
        expect(navCtrl.selectedIndex.value, 1);

        await tester.tap(find.descendant(of: pillFinder, matching: find.text('Wishlist')));
        await _pumpFrames(tester);
        expect(navCtrl.selectedIndex.value, 2);

        await tester.tap(find.descendant(of: pillFinder, matching: find.text('Account')));
        await _pumpFrames(tester);
        expect(navCtrl.selectedIndex.value, 3);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'applies dark hairline border, clears 3-button nav bar, and avoids overflow at 360px & 1.3x text scale',
      (tester) async {
        const size = Size(360, 780);
        const threeButtonInset = 48.0;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        _registerStubControllers();
        final theme = AppTheme.darkTheme;

        await tester.pumpWidget(
          GetMaterialApp(
            theme: theme,
            home: const MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(1.3),
                padding: EdgeInsets.only(top: 24, bottom: threeButtonInset),
              ),
              child: NavigationMenu(),
            ),
          ),
        );
        await _pumpFrames(tester);

        expect(tester.takeException(), isNull);

        final pillFinder = find.byKey(const Key('floating_bottom_nav_pill'));
        final rect = tester.getRect(pillFinder);
        expect(
          size.height - rect.bottom,
          threeButtonInset + NavigationMenu.floatingBarBottomMargin,
        );

        final container = tester.widget<Container>(pillFinder);
        final dec = container.decoration as BoxDecoration;
        expect(dec.color, theme.colorScheme.surface);
        expect(dec.border, isA<Border>());
        final border = dec.border as Border;
        expect(border.top.color, theme.colorScheme.outline);
        expect(border.top.width, inInclusiveRange(0.5, 1.0));
        expect(dec.boxShadow!.single.blurRadius, inInclusiveRange(20, 24));
        expect(dec.boxShadow!.single.offset, const Offset(0, 8));
      },
    );

    testWidgets(
      'lifts Wishlist FloatingViewCartCapsule cleanly above the floating nav pill',
      (tester) async {
        const size = Size(390, 844);
        const gestureBarInset = 24.0;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        _registerStubControllers();
        final cartCtrl = Get.find<CartController>();
        cartCtrl.cartItems.add(
          CartItemModel(
            productId: 'p1',
            title: 'Fresh Milk',
            price: 65,
            quantity: 1,
            image: '',
            variationId: 'v1',
          ),
        );

        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: EdgeInsets.only(top: 24, bottom: gestureBarInset),
              ),
              child: NavigationMenu(),
            ),
          ),
        );
        await _pumpFrames(tester);

        await tester.tap(find.text('Wishlist'));
        await _pumpFrames(tester, count: 6);

        final navRect =
            tester.getRect(find.byKey(const Key('floating_bottom_nav_pill')));
        final capsuleFinder = find.byType(FloatingViewCartCapsule);
        expect(capsuleFinder, findsOneWidget);
        final cartPillRect =
            tester.getRect(find.byKey(const Key('wishlist_floating_view_cart')));
        expect(cartPillRect.bottom, lessThanOrEqualTo(navRect.top - 10));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
