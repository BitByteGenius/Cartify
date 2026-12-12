import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/animations/wavy_success_badge.dart';
import 'package:cartify/common_widget/widgets/products/products_cards/product_card_vertical.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/home/widgets/category_portrait_card.dart';
import 'package:cartify/features/shop/screens/home/widgets/home.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_appbar.dart';
import 'package:cartify/features/shop/screens/home/widgets/rotating_search_bar.dart';
import 'package:cartify/features/shop/screens/home/widgets/search_overlay_sheet.dart';
import 'package:cartify/features/shop/screens/home/widgets/trending_dishes_section.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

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

void _registerTestControllers() {
  final loc = Get.put(LocationController(autoInitialize: false));
  loc.selectedLocationType.value = 'Home';
  loc.currentAddress.value = 'Boring Road, Patna 800001';

  final catCtrl = Get.put<CategoryController>(_TestCategoryController());
  catCtrl.allCategories.assignAll([
    CategoryModel(id: 'cat1', name: 'Vegetables', image: '', isFeatured: true),
    CategoryModel(id: 'cat2', name: 'Fruits', image: '', isFeatured: true),
    CategoryModel(id: 'cat3', name: 'Dairy', image: '', isFeatured: true),
    CategoryModel(id: 'cat4', name: 'Snacks', image: '', isFeatured: true),
    CategoryModel(id: 'cat5', name: 'Beverages', image: '', isFeatured: true),
  ]);
  catCtrl.featuredCategories.assignAll(catCtrl.allCategories);

  final prodCtrl = Get.put<ProductController>(_TestProductController());
  final sampleProducts = List.generate(
    6,
    (index) => ProductModel(
      id: 'prod_$index',
      title: 'Organic Farm Item ${index + 1}',
      stock: 25,
      price: 120 + index * 15,
      salePrice: 95 + index * 10,
      thumbnail: '',
      productType: 'single',
      brand: BrandModel(
        id: 'b1',
        name: 'OjiKart Farms',
        image: '',
        isFeatured: true,
      ),
      categoryId: 'cat1',
      description: List.filled(
        18,
        'Fresh pesticide-free organic produce packed hygienically.',
      ).join(' '),
    ),
  );
  prodCtrl.featuredProducts.assignAll(sampleProducts);
  prodCtrl.allProducts.assignAll(sampleProducts);

  final bannerCtrl = Get.put<BannerController>(_TestBannerController());
  bannerCtrl.banners.assignAll([
    BannerModel(imageUrl: '', targetScreen: '', active: true),
    BannerModel(imageUrl: '', targetScreen: '', active: true),
  ]);

  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

void main() {
  tearDown(() {
    WavyAddToCartSuccessOverlay.dismiss();
    Get.reset();
  });

  testWidgets('Top header shows tilted nav arrow, bold Location Type, address, bell icon & allows switching type',
      (WidgetTester tester) async {
    _registerTestControllers();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          backgroundColor: Color(0xFF174D35),
          body: THomeAppBar(autoInitLocation: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('home_location_arrow_icon')), findsOneWidget);
    expect(find.byKey(const Key('home_notification_bell_button')), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Boring Road, Patna 800001'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home_location_selector')));
    await tester.pumpAndSettle();

    expect(find.text('Select Delivery Location'), findsOneWidget);
    await tester.tap(find.text('Office'));
    await tester.tap(find.text('Confirm Location'));
    await tester.pumpAndSettle();

    expect(find.text('Office'), findsOneWidget);
  });

  testWidgets('Rotating search bar shows mic button and opens clean search overlay with bottom radius and clear/voice toggle',
      (WidgetTester tester) async {
    _registerTestControllers();
    ProductModel? tappedProduct;
    var voiceTapped = false;

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TRotatingSearchBar(
                  onTap: () => SearchOverlaySheet.show(
                    context,
                    onProductTap: (p) => tappedProduct = p,
                  ),
                  onVoiceTap: () {
                    voiceTapped = true;
                    SearchOverlaySheet.show(
                      context,
                      startVoiceImmediately: true,
                      onProductTap: (p) => tappedProduct = p,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final searchBox = tester.getSize(find.byKey(const Key('home_search_bar')));
    expect(searchBox.height, inInclusiveRange(48.0, 52.0));
    expect(find.text('Search '), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.byKey(const Key('home_search_mic_divider')), findsOneWidget);
    expect(find.byKey(const Key('home_search_mic_btn')), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Fruits'), findsOneWidget);

    // Tap mic button on search bar -> invokes voice flow
    await tester.tap(find.byKey(const Key('home_search_mic_btn')));
    await tester.pumpAndSettle();
    expect(voiceTapped, isTrue);

    final overlayContainer = tester.widget<Container>(
      find.byKey(const Key('search_popup_overlay')),
    );
    final decoration = overlayContainer.decoration as BoxDecoration;
    expect(
      decoration.borderRadius,
      const BorderRadius.only(
        bottomLeft: Radius.circular(18),
        bottomRight: Radius.circular(18),
      ),
    );

    // Unified input container clipping, #F4F5F7 fill, 14dp radius & transparent TextField
    final inputContainer = tester.widget<AnimatedContainer>(
      find.byKey(const Key('search_overlay_input_container')),
    );
    expect(inputContainer.clipBehavior, Clip.antiAlias);
    final inputDecoration = inputContainer.decoration as BoxDecoration;
    expect(inputDecoration.color, const Color(0xFFF4F5F7));
    expect(inputDecoration.borderRadius, BorderRadius.circular(14));

    final innerTextField = tester.widget<TextField>(
      find.byKey(const Key('search_overlay_input')),
    );
    expect(innerTextField.decoration?.filled, isFalse);
    expect(innerTextField.decoration?.fillColor, Colors.transparent);
    expect(innerTextField.decoration?.hintText, 'Search for groceries...');

    // Circular back button & input with mic when empty
    expect(find.byKey(const Key('search_overlay_back_btn')), findsOneWidget);
    final backBtnSize = tester.getSize(
      find.byKey(const Key('search_overlay_back_btn')),
    );
    expect(backBtnSize.width, 45.0);
    expect(backBtnSize.width, backBtnSize.height);
    expect(find.byKey(const Key('search_overlay_mic_divider')), findsOneWidget);
    expect(find.byKey(const Key('search_overlay_mic_btn')), findsOneWidget);
    expect(find.byKey(const Key('search_overlay_clear_btn')), findsNothing);

    // Type query -> mic swaps cleanly to clear (x) button and results expand
    await tester.enterText(
      find.byKey(const Key('search_overlay_input')),
      'Organic',
    );
    await tester.pump(const Duration(milliseconds: 280));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search_overlay_clear_btn')), findsOneWidget);
    expect(find.byKey(const Key('search_overlay_mic_btn')), findsNothing);
    expect(find.text('Organic Farm Item 1'), findsOneWidget);

    await tester.tap(find.text('Organic Farm Item 1'));
    await tester.pumpAndSettle();

    expect(tappedProduct?.id, 'prod_0');
  });

  testWidgets('HomeScreen extends behind status bar, prevents pull-down white gap, renders compact 3:4 categories & smooth banners',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerTestControllers();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 32),
          ),
          child: HomeScreen(autoInitLocation: false),
        ),
      ),
    );
    await tester.pump();

    // Compact portrait category card (width 58 < height ~77.3) with 0.5dp hairline border
    final cardFinder = find.byType(CategoryPortraitCard).first;
    final cardBox = tester.getSize(cardFinder);
    expect(cardBox.width, 58.0);
    expect(cardBox.width, lessThan(cardBox.height));
    final categoryBorderContainers = tester.widgetList<Container>(
      find.descendant(of: cardFinder, matching: find.byType(Container)),
    );
    expect(
      categoryBorderContainers.any((c) => c.padding == const EdgeInsets.all(0.5)),
      isTrue,
    );

    // Smooth bouncing banner PageView
    final bannerPageView = tester.widget<PageView>(
      find.byKey(const Key('home_banner_pageview')),
    );
    expect(bannerPageView.physics, isA<BouncingScrollPhysics>());

    // Pull down overscroll keeps dark green backdrop stretched behind gap
    final initialBackdrop = tester.getSize(
      find.byKey(const Key('home_overscroll_backdrop')),
    );
    final gesture = await tester.startGesture(const Offset(195, 620));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 140));
    await tester.pump();
    final stretchedBackdrop = tester.getSize(
      find.byKey(const Key('home_overscroll_backdrop')),
    );
    expect(stretchedBackdrop.height, greaterThan(initialBackdrop.height));
    await gesture.up();
    await tester.pumpAndSettle();

    // Scroll down -> Popular Categories pins at top cleanly below status bar
    await tester.drag(
      find.byKey(const Key('home_scroll_view')),
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();

    final stickyPos = tester.getTopLeft(
      find.byKey(const Key('sticky_popular_categories_header')),
    );
    expect(stickyPos.dy, closeTo(32.0, 2.0));
  });

  testWidgets('Product card updates inline to Added with roll-up counter, and floating popup (20/20/10/10) transitions to true full page',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerTestControllers();
    final product = ProductController.instance.featuredProducts.first;

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SizedBox(
            width: 190,
            height: 270,
            child: TProductCardVertical(product: product),
          ),
        ),
      ),
    );
    await tester.pump();

    // Tap favorite -> LiquidHeartButton toggles wishlist
    await tester.tap(find.byKey(Key('product_heart_${product.id}')));
    await tester.pump(const Duration(milliseconds: 350));
    expect(WishlistController.instance.isFavourite(product.id), isTrue);
    expect(find.byType(LiquidHeartButton), findsOneWidget);

    // Tap ADD -> no outer wavy overlay, inline transitions to "Added 1"
    await tester.tap(find.byKey(Key('product_add_btn_${product.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add_to_cart_wavy_overlay')), findsNothing);
    expect(find.text('Added '), findsOneWidget);
    expect(find.byType(RollUpCounterText), findsOneWidget);
    expect(CartController.instance.quantityForProduct(product.id), 1);

    // Tap increment -> roll-up counter updates inline to 2
    await tester.tap(find.byKey(Key('product_inc_btn_${product.id}')));
    await tester.pumpAndSettle();
    expect(CartController.instance.quantityForProduct(product.id), 2);
    expect(find.text('2'), findsOneWidget);

    // Tap card -> opens floating modal pop-up with exact margins (top 20, bottom 20, left 10, right 10)
    await tester.tap(find.text(product.title));
    await tester.pumpAndSettle();

    final popupFinder = find.byKey(const Key('product_floating_popup_container'));
    expect(popupFinder, findsOneWidget);
    final popupRect = tester.getRect(popupFinder);
    expect(popupRect.left, closeTo(10.0, 0.5));
    expect(390.0 - popupRect.right, closeTo(10.0, 0.5));
    expect(popupRect.top, closeTo(20.0, 0.5));
    expect(844.0 - popupRect.bottom, closeTo(20.0, 0.5));

    // Scroll down inside floating pop-up -> navigates into genuine full-page ProductDetailScreen
    await tester.drag(
      find.byKey(const Key('product_floating_popup_scroll')),
      const Offset(0, -140),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.byKey(const Key('product_floating_popup_container')), findsNothing);
  });

  testWidgets('HomeScreen replaces Popular Products with exact showcase sections & floating Back to top pill',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerTestControllers();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 32),
          ),
          child: HomeScreen(autoInitLocation: false),
        ),
      ),
    );
    await tester.pump();

    // Popular Products section is completely replaced
    expect(find.text('Popular Products'), findsNothing);
    expect(find.text('Bestsellers'), findsOneWidget);
    expect(find.text('+344 more'), findsOneWidget);

    // Back to top is not visible when at top (Opacity == 0.0)
    final initialPillOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byKey(const Key('home_back_to_top_pill')),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(initialPillOpacity.opacity, 0.0);

    // Scroll down to Grocery & Kitchen, Beauty & Personal Care, and verify Back to top appears
    final scrollView = find.byKey(const Key('home_scroll_view'));
    await tester.drag(scrollView, const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.text('Grocery & Kitchen'), findsOneWidget);

    await tester.drag(scrollView, const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.text('Snacks & Drinks'), findsOneWidget);
    expect(find.text('Beauty & Personal Care'), findsOneWidget);

    final shownPillOpacity = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byKey(const Key('home_back_to_top_pill')),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(shownPillOpacity.opacity, 1.0);

    // Continue scrolling down to verify Household Essentials, Stores, Cuisines, and Trending dishes
    await tester.drag(scrollView, const Offset(0, -480));
    await tester.pumpAndSettle();
    expect(find.text('Household Essentials'), findsOneWidget);
    expect(find.text('Stores in spotlight'), findsOneWidget);

    await tester.drag(scrollView, const Offset(0, -480));
    await tester.pumpAndSettle();
    expect(find.text('Picks for your lifestyle'), findsOneWidget);

    await tester.drag(scrollView, const Offset(0, -520));
    await tester.pumpAndSettle();
    expect(find.text('Popular Cuisines'), findsOneWidget);
    expect(find.text('Trending dishes near you'), findsOneWidget);

    // Tap Back to top pill -> returns smoothly to top and hides pill
    await tester.tap(find.byKey(const Key('home_back_to_top_pill')));
    await tester.pumpAndSettle();

    final hiddenAfterTap = tester.widget<AnimatedOpacity>(
      find.ancestor(
        of: find.byKey(const Key('home_back_to_top_pill')),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(hiddenAfterTap.opacity, 0.0);
  });

  testWidgets('TrendingDishesSection renders dish metadata and wires + button to CartController with RollUpCounterText',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerTestControllers();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          backgroundColor: Colors.white,
          body: TrendingDishesSection(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Trending dishes near you'), findsOneWidget);
    expect(find.textContaining('Sweet Corn Pizza 7 Inch'), findsOneWidget);
    expect(find.text('₹139'), findsOneWidget);
    expect(find.text('₹58'), findsOneWidget);
    expect(find.text('4.1 (2.7K+)'), findsOneWidget);
    expect(find.text('Pizza Wings'), findsOneWidget);

    // Tap '+' on Sweet Corn Pizza -> updates CartController & renders RollUpCounterText stepper
    await tester.tap(find.byKey(const Key('trending_dish_add_dish_sweet_corn_pizza')));
    await tester.pumpAndSettle();

    expect(CartController.instance.quantityForProduct('dish_sweet_corn_pizza'), 1);
    expect(find.byType(RollUpCounterText), findsOneWidget);

    // Increment to 2 -> RollUpCounterText updates cleanly
    await tester.tap(find.byKey(const Key('trending_dish_inc_dish_sweet_corn_pizza')));
    await tester.pumpAndSettle();
    expect(CartController.instance.quantityForProduct('dish_sweet_corn_pizza'), 2);
    expect(find.text('2'), findsOneWidget);
  });
}
