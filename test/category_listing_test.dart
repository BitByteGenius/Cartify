import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/category_product_repository.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/Cart/cart.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/home/widgets/home.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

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

void _registerControllers() {
  final loc = Get.put(LocationController(autoInitialize: false));
  loc.selectedLocationType.value = 'Home';
  loc.currentAddress.value = 'Punaichak, Rajbansi Nagar, Patna';

  final catCtrl = Get.put<CategoryController>(_TestCategoryController());
  catCtrl.allCategories.assignAll([
    CategoryModel(id: 'cat_veg', name: 'Vegetables', image: '', isFeatured: true),
  ]);
  catCtrl.featuredCategories.assignAll(catCtrl.allCategories);

  final prodCtrl = Get.put<ProductController>(_TestProductController());
  prodCtrl.featuredProducts.assignAll([
    ProductModel(
      id: 'p1',
      title: 'Organic Apple',
      stock: 10,
      price: 150,
      salePrice: 120,
      thumbnail: '',
      productType: 'single',
      brand: BrandModel(id: 'b1', name: 'OjiKart', image: ''),
    ),
  ]);
  prodCtrl.allProducts.assignAll(prodCtrl.featuredProducts);

  final bannerCtrl = Get.put<BannerController>(_TestBannerController());
  bannerCtrl.banners.assignAll([
    BannerModel(imageUrl: '', targetScreen: '', active: true),
  ]);

  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

void main() {
  tearDown(() => Get.reset());

  testWidgets('Home category card click navigates cleanly to CategoryProductListingScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerControllers();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const HomeScreen(autoInitLocation: false),
      ),
    );
    await tester.pump();

    // Tap Bestsellers card -> opens CategoryProductListingScreen
    await tester.tap(find.byKey(const Key('bestseller_card_Chips & Namkeen')));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryProductListingScreen), findsOneWidget);
    expect(find.text('Chips & Namkeen'), findsOneWidget);
    expect(find.text('Delivering to'), findsOneWidget);
  });

  testWidgets('CategoryProductListingScreen renders rail, products, brands, ADD stepper & navigates directly to ProductDetailScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerControllers();
    final repo = MockCategoryProductRepository(simulatedLatency: Duration.zero);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: CategoryProductListingScreen(
          categoryId: 'chicken_meat_fish',
          categoryName: 'Chicken, Meat & Fish',
          repository: repo,
          autoInitLocation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Header + location + action icons (Search + unified Cart Bag button)
    expect(find.text('Chicken, Meat & Fish'), findsOneWidget);
    expect(find.text('Delivering to'), findsOneWidget);
    expect(find.byKey(const Key('category_listing_search_btn')), findsOneWidget);
    expect(find.byKey(const Key('category_listing_cart_btn')), findsOneWidget);
    expect(find.byKey(const Key('category_listing_share_btn')), findsNothing);
    expect(find.byType(TCartCounterIcon), findsOneWidget);
    expect(find.byKey(const Key('cart_bag_badge')), findsNothing);

    // Left sub-category rail items
    expect(find.byKey(const Key('subcat_rail_chicken')), findsOneWidget);
    expect(find.byKey(const Key('subcat_rail_mutton')), findsOneWidget);

    // Exact product cards & badges
    expect(find.text('Total Frozen Chicken Curry Cut'), findsOneWidget);
    expect(find.text('9% OFF on MRP'), findsOneWidget);
    expect(find.text('Frozen'), findsWidgets);
    expect(find.text('19g Protein / 100g'), findsOneWidget);
    expect(find.text('2 options'), findsNWidgets(2));
    expect(find.text('3 left'), findsOneWidget);

    // Inline Shop by brands strip
    expect(find.byKey(const Key('shop_by_brands_strip')), findsOneWidget);
    expect(find.byKey(const Key('shop_brand_item_Meatzza')), findsOneWidget);

    // Tap ADD -> transforms into green stepper with RollUpCounterText & adds to CartController
    await tester.tap(
      find.byKey(const Key('category_add_btn_cmf_total_frozen_curry_cut')),
    );
    await tester.pumpAndSettle();

    expect(
      CartController.instance.quantityForProduct('cmf_total_frozen_curry_cut'),
      1,
    );
    expect(find.byType(RollUpCounterText), findsWidgets);
    expect(find.byKey(const Key('cart_bag_badge')), findsOneWidget);

    // Switch sub-category to Mutton -> updates grid to Mutton product
    await tester.tap(find.byKey(const Key('subcat_rail_mutton')));
    await tester.pumpAndSettle();
    expect(
      find.text('Licious Rich Goat Curry Cut (Tender Pieces)'),
      findsOneWidget,
    );

    // Tap product card -> navigates directly to full ProductDetailScreen & Back restores CategoryProductListingScreen
    await tester.tap(
      find.text('Licious Rich Goat Curry Cut (Tender Pieces)'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.byKey(const Key('pdp_sticky_bottom_bar')), findsOneWidget);

    await tester.tap(find.byKey(const Key('pdp_back_btn')));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsNothing);
    expect(find.byType(CategoryProductListingScreen), findsOneWidget);
  });

  testWidgets('Filters & Sort modal supports all 9 tabs, search, sorting, multi-select brand filter & Clear Filter',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerControllers();
    final repo = MockCategoryProductRepository(simulatedLatency: Duration.zero);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: CategoryProductListingScreen(
          categoryId: 'chicken_meat_fish',
          categoryName: 'Chicken, Meat & Fish',
          repository: repo,
          autoInitLocation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Filters & Sort modal via Sort chip
    await tester.tap(find.byKey(const Key('quick_chip_filters')));
    await tester.pumpAndSettle();

    expect(find.text('Filters & Sort'), findsOneWidget);
    expect(find.byKey(const Key('filters_modal_close_btn')), findsOneWidget);
    for (final tab in FilterCategoryTab.values) {
      expect(find.byKey(Key('filter_tab_${tab.name}')), findsOneWidget);
    }

    // Select Price (low to high)
    await tester.tap(find.byKey(const Key('sort_option_price_asc')));
    await tester.pumpAndSettle();

    // Switch to Brand tab & filter Meatzza via real-time filter search
    await tester.tap(find.byKey(const Key('filter_tab_brand')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('filters_search_input')),
      'Meatzza',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('facet_option_brand_Meatzza')));
    await tester.pumpAndSettle();

    // Apply button updates product list to only Meatzza
    await tester.tap(find.byKey(const Key('filters_apply_btn')));
    await tester.pumpAndSettle();

    expect(
      find.text('Meatzza Boneless Frozen Raw Chicken Breast (Antibiotic Free)'),
      findsOneWidget,
    );
    expect(find.text('Total Frozen Chicken Curry Cut'), findsNothing);

    // Open Filters again & tap Clear Filter + Apply -> restores all items
    await tester.tap(find.byKey(const Key('quick_chip_filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filters_clear_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filters_apply_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Total Frozen Chicken Curry Cut'), findsOneWidget);
  });

  testWidgets('Cart bag button opens CartScreen and scroll-synced green vertical bar tracks product scroll & tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    _registerControllers();
    final repo = MockCategoryProductRepository(simulatedLatency: Duration.zero);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: CategoryProductListingScreen(
          categoryId: 'chicken_meat_fish',
          categoryName: 'Chicken, Meat & Fish',
          repository: repo,
          autoInitLocation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Exactly one green vertical bar is rendered on the left rail
    final indicatorFinder = find.byKey(const Key('subcat_rail_active_indicator'));
    expect(indicatorFinder, findsOneWidget);
    final initialIndicatorY = tester.getTopLeft(indicatorFinder).dy;

    // Scrolling the right product list glides the single green indicator downward continuously
    await tester.drag(
      find.byKey(const Key('category_products_scroll')),
      const Offset(0, -240),
    );
    await tester.pump(const Duration(milliseconds: 32));
    final scrolledIndicatorY = tester.getTopLeft(indicatorFinder).dy;
    expect(scrolledIndicatorY, greaterThan(initialIndicatorY));

    // Scrolling the left rail itself keeps indicator moving cleanly with its tile
    await tester.drag(
      find.byKey(const Key('subcat_rail_list')),
      const Offset(0, -40),
    );
    await tester.pump(const Duration(milliseconds: 32));
    final afterRailScrollY = tester.getTopLeft(indicatorFinder).dy;
    expect(afterRailScrollY, lessThan(scrolledIndicatorY));

    // Tapping a sub-category smoothly moves indicator onto that tile
    await tester.tap(find.byKey(const Key('subcat_rail_mutton')));
    await tester.pumpAndSettle();
    final muttonTileTop =
        tester.getTopLeft(find.byKey(const Key('subcat_rail_mutton'))).dy;
    final snappedIndicatorY = tester.getTopLeft(indicatorFinder).dy;
    expect((snappedIndicatorY - muttonTileTop).abs(), lessThan(20));

    // Tapping top-right Cart Bag button navigates directly to CartScreen
    await tester.tap(find.byKey(const Key('category_listing_cart_btn')));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
  });
}
