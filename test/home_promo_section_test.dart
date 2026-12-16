import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/home_promo_repository.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/home_promo_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:cartify/features/shop/screens/home/widgets/category_portrait_card.dart';
import 'package:cartify/features/shop/screens/home/widgets/home.dart';
import 'package:cartify/features/shop/screens/home/widgets/ojikart_promo_header_section.dart';
import 'package:cartify/features/shop/screens/home/widgets/rotating_search_bar.dart';
import 'package:cartify/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

void _registerControllers() {
  final loc = Get.put(LocationController(autoInitialize: false));
  loc.selectedLocationType.value = 'Home';
  loc.currentAddress.value = 'Boring Road, Patna 800001';

  final catCtrl = Get.put<CategoryController>(_TestCategoryController());
  catCtrl.allCategories.assignAll([
    CategoryModel(id: 'cat_fruits_veg', name: 'Fruits & Veg', image: '', isFeatured: true),
    CategoryModel(id: 'cat_dairy_eggs', name: 'Dairy & Eggs', image: '', isFeatured: true),
    CategoryModel(id: 'cat_bakery', name: 'Bakery', image: '', isFeatured: true),
    CategoryModel(id: 'cat_pantry', name: 'Pantry', image: '', isFeatured: true),
    CategoryModel(id: 'cat_beverages', name: 'Beverages', image: '', isFeatured: true),
    CategoryModel(id: 'cat_snacks', name: 'Snacks & Nuts', image: '', isFeatured: true),
    CategoryModel(id: 'cat_spices', name: 'Spices', image: '', isFeatured: true),
  ]);
  catCtrl.featuredCategories.assignAll(catCtrl.allCategories);

  final prodCtrl = Get.put<ProductController>(_TestProductController());
  final sampleProducts = [
    ProductModel(
      id: 'prod_apple',
      title: 'Organic Honeycrisp Apples',
      stock: 20,
      price: 220,
      salePrice: 179,
      thumbnail: '',
      productType: 'single',
      categoryId: 'cat_fruits_veg',
      brand: BrandModel(id: 'b1', name: 'OjiKart', image: ''),
    ),
    ProductModel(
      id: 'prod_bread',
      title: 'Artisan Sourdough Loaf',
      stock: 12,
      price: 160,
      salePrice: 140,
      thumbnail: '',
      productType: 'single',
      categoryId: 'cat_bakery',
      brand: BrandModel(id: 'b2', name: 'Baker Street', image: ''),
    ),
  ];
  prodCtrl.featuredProducts.assignAll(sampleProducts);
  prodCtrl.allProducts.assignAll(sampleProducts);

  final bannerCtrl = Get.put<BannerController>(_TestBannerController());
  bannerCtrl.banners.assignAll([
    BannerModel(imageUrl: '', targetScreen: '', active: true),
  ]);

  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async => '.',
    );
  });

  tearDown(() => Get.reset());

  group('HomePromoModels & Repository', () {
    test('parses HomePromoConfig JSON with dynamic colors, hero, tabs, and Bento slots', () {
      final json = {
        'tabs': [
          {
            'id': 'all',
            'title': 'All',
            'iconKey': 'all_grid',
            'isDefault': true,
            'sortOrder': 0,
          },
          {
            'id': 'cat_bakery',
            'title': 'Fresh Bakery',
            'iconKey': 'bakery',
            'categoryId': 'cat_bakery',
            'sortOrder': 1,
          },
        ],
        'heroConfig': {
          'prefixText': 'Hello,',
          'highlightText': 'shopper!',
          'prefixColor': '#FFFFFF',
          'highlightColor': '#FFE135',
          'containerGradientStart': '#D11157',
          'containerGradientEnd': '#C60E50',
          'cardBackgroundColor': 'rgba(150, 9, 62, 1.0)',
          'bottomRadius': 24,
        },
        'bentoBanners': [
          {
            'id': 'b1',
            'slot': 'left_large',
            'title': 'Get 60% OFF',
            'subtitle': 'Fresh picks!',
            'imageUrl': '',
            'categoryId': 'cat_fruits_veg',
            'offerId': 'off_60',
          },
          {
            'id': 'b2',
            'slot': 'right_top',
            'title': 'Free Delivery',
            'subtitle': 'At ₹1 With OjiKart',
            'imageUrl': '',
            'targetRoute': '/all-products',
          },
          {
            'id': 'b3',
            'slot': 'right_bottom',
            'title': '99 store',
            'subtitle': 'Deals At ₹99',
            'imageUrl': '',
            'categoryId': 'cat_snacks',
          },
        ],
      };

      final config = HomePromoConfig.fromJson(json);
      expect(config.tabs.length, 2);
      expect(config.tabs[1].title, 'Fresh Bakery');
      expect(config.heroConfig.prefixText, 'Hello,');
      expect(config.heroConfig.highlightText, 'shopper!');
      expect(config.heroConfig.containerGradientStart, const Color(0xFFD11157));
      expect(config.heroConfig.cardBackgroundColor, const Color(0xFF96093E));
      expect(config.bentoBanners.length, 3);
      expect(config.bentoBanners[0].slot, PromoBannerSlot.leftLarge);
      expect(config.bentoBanners[1].slot, PromoBannerSlot.rightTop);
      expect(config.bentoBanners[2].slot, PromoBannerSlot.rightBottom);
    });

    test('HomePromoController syncs dynamically with CategoryController updates', () async {
      final catCtrl = Get.put<CategoryController>(_TestCategoryController());
      catCtrl.allCategories.assignAll([
        CategoryModel(id: 'cat_fruits_veg', name: 'Fruits & Veg', image: '', isFeatured: true),
        CategoryModel(id: 'cat_dairy_eggs', name: 'Dairy & Eggs', image: '', isFeatured: true),
        CategoryModel(id: 'cat_bakery', name: 'Bakery', image: '', isFeatured: true),
      ]);
      catCtrl.featuredCategories.assignAll(catCtrl.allCategories);

      final promoCtrl = Get.put(
        HomePromoController(repository: MockHomePromoRepository()),
      );
      await promoCtrl.loadPromoData();

      expect(promoCtrl.tabs.first.id, 'all');
      expect(promoCtrl.tabs.any((t) => t.title == 'Fruits & Vegetables'), isTrue);
      expect(promoCtrl.tabs.any((t) => t.categoryId == 'cat_bakery'), isTrue);

      // Simulate backend adding a new featured category
      CategoryController.instance.featuredCategories.add(
        CategoryModel(
          id: 'cat_organic_gourmet',
          name: 'Gourmet',
          image: '',
          isFeatured: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(promoCtrl.tabs.any((t) => t.categoryId == 'cat_organic_gourmet'), isTrue);
      expect(
        promoCtrl.tabs.firstWhere((t) => t.categoryId == 'cat_organic_gourmet').title,
        'Gourmet',
      );
    });
  });

  group('OjiKartPromoHeaderSection UI & Interactions', () {
    testWidgets('renders crimson gradient container, bottom 24dp radius, tabs, Welcome hero & 3 Bento cards without overflow on 360px screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();
      Get.put(HomePromoController(repository: MockHomePromoRepository()));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          getPages: AppRoutes.pages,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.2),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: OjiKartPromoHeaderSection(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Container theme & rounded bottom corners (24dp)
      final container = tester.widget<Container>(
        find.byKey(const Key('ojikart_promo_header_container')),
      );
      final decoration = container.decoration as BoxDecoration;
      expect(
        decoration.borderRadius,
        const BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      );
      final gradient = decoration.gradient as LinearGradient;
      expect(gradient.colors, const [Color(0xFFD11157), Color(0xFFC60E50)]);

      // Tab bar structure: divider, indicator, active radial glow
      expect(find.byKey(const Key('dynamic_category_tab_bar')), findsOneWidget);
      expect(find.byKey(const Key('dynamic_tab_bar_divider')), findsOneWidget);
      expect(find.byKey(const Key('dynamic_tab_bar_indicator')), findsOneWidget);
      expect(find.byKey(const Key('header_tab_glow_all')), findsOneWidget);

      final scrollView = tester.widget<SingleChildScrollView>(
        find.byKey(const Key('dynamic_tab_bar_scroll')),
      );
      expect(scrollView.physics, isA<BouncingScrollPhysics>());

      // Hero greeting
      expect(find.text('Welcome,'), findsOneWidget);
      expect(find.text('foodie!'), findsOneWidget);

      // Bento cards
      expect(find.byKey(const Key('bento_promo_grid')), findsOneWidget);
      expect(find.text('Get 70% OFF'), findsOneWidget);
      expect(find.text('On your cravings!'), findsOneWidget);
      expect(find.text('Free Delivery'), findsOneWidget);
      expect(find.text('Deals At ₹99'), findsOneWidget);

      // Deep maroon card background (#96093E)
      final leftCardMaterial = tester.widget<Material>(
        find.descendant(
          of: find.byKey(const Key('bento_card_promo_cravings_70')),
          matching: find.byType(Material),
        ).first,
      );
      expect(leftCardMaterial.color, const Color(0xFF96093E));
    });

    testWidgets('tapping category tab updates active state & HomeScreen removes Popular Categories and places OjiKartPromoHeaderSection right below search bar',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          getPages: AppRoutes.pages,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 24),
            ),
            child: HomeScreen(autoInitLocation: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Popular Categories section is removed from HomeScreen UI
      expect(find.text('Popular Categories'), findsNothing);
      expect(find.byType(CategoryPortraitCard), findsNothing);

      // Top overscroll backdrop and top header (location + search bar) match #D11157
      final overscrollBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byKey(const Key('home_overscroll_backdrop')),
          matching: find.byType(ColoredBox),
        ).first,
      );
      expect(overscrollBox.color, const Color(0xFFD11157));
      final topHeaderContainer = tester.widget<Container>(
        find.byKey(const Key('home_top_header_container')),
      );
      expect(topHeaderContainer.color, const Color(0xFFD11157));

      // Sticky DynamicCategoryTabBar appears right below the search bar container,
      // and OjiKartPromoHeaderSection continues seamlessly right below it
      final searchBarBottom = tester.getBottomLeft(find.byType(TRotatingSearchBar)).dy;
      final tabBarRect = tester.getRect(
        find.byKey(const Key('sticky_category_tab_bar_header')),
      );
      final promoHeaderTop = tester
          .getTopLeft(find.byKey(const Key('ojikart_promo_header_container')))
          .dy;
      expect(tabBarRect.top, greaterThanOrEqualTo(searchBarBottom));
      expect(tabBarRect.top - searchBarBottom, lessThanOrEqualTo(16.0));
      expect(promoHeaderTop, closeTo(tabBarRect.bottom, 0.5));

      // Initially All tab is active -> filtered feed is hidden
      expect(find.byKey(const Key('header_tab_glow_all')), findsOneWidget);
      expect(find.byKey(const Key('category_tab_feed_cat_bakery')), findsNothing);

      // Scroll tab bar horizontally to reveal Bakery tab, tap it -> active glow moves & filtered Bakery feed appears
      await tester.drag(
        find.byKey(const Key('dynamic_tab_bar_scroll')),
        const Offset(-140, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('header_tab_cat_bakery')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('header_tab_glow_cat_bakery')), findsOneWidget);
      expect(find.byKey(const Key('header_tab_glow_all')), findsNothing);
      expect(find.byKey(const Key('category_tab_feed_cat_bakery')), findsOneWidget);
      expect(find.text('Artisan Sourdough Loaf'), findsOneWidget);

      // Scroll back and tap All tab -> returns to clean unfiltered view
      await tester.drag(
        find.byKey(const Key('dynamic_tab_bar_scroll')),
        const Offset(300, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('header_tab_all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('category_tab_feed_cat_bakery')), findsNothing);
    });

    testWidgets('scrolling pins DynamicCategoryTabBar at top and Popular Cuisines right below it',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          getPages: AppRoutes.pages,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 24),
            ),
            child: HomeScreen(autoInitLocation: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollView = find.byKey(const Key('home_scroll_view'));
      // Scroll past AppBar/Search, Bento grid, PromoSlider, Bestsellers & Popular Cuisines
      await tester.drag(scrollView, const Offset(0, -520));
      await tester.pumpAndSettle();
      await tester.drag(scrollView, const Offset(0, -640));
      await tester.pumpAndSettle();

      final tabBarRect = tester.getRect(
        find.byKey(const Key('sticky_category_tab_bar_header')),
      );
      final cuisinesRect = tester.getRect(
        find.byKey(const Key('sticky_popular_cuisines_header')),
      );

      // Category Tab Bar collapses to compact 46dp text-only mode pinned right below topSafeInset (24.0)
      expect(tabBarRect.top, closeTo(24.0, 1.5));
      expect(tabBarRect.height, closeTo(46.0, 0.5));
      // Popular Cuisines collapses to compact 108dp plates-only row pinned immediately below Category Tab Bar
      expect(cuisinesRect.top, closeTo(tabBarRect.bottom, 1.5));
      expect(cuisinesRect.height, closeTo(108.0, 0.5));

      // Content below continues scrolling underneath both sticky headers
      expect(find.text('Grocery & Kitchen'), findsOneWidget);
    });

    testWidgets('tapping Bento promo cards navigates to category listing or target route',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();
      Get.put(HomePromoController(repository: MockHomePromoRepository()));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          getPages: AppRoutes.pages,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: OjiKartPromoHeaderSection(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Free Delivery (uses targetRoute -> AllProducts)
      await tester.tap(find.byKey(const Key('bento_card_promo_free_delivery')));
      await tester.pumpAndSettle();
      expect(find.byType(AllProducts), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      // Tap Get 70% OFF (uses categoryId -> CategoryProductListingScreen)
      await tester.tap(find.byKey(const Key('bento_card_promo_cravings_70')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryProductListingScreen), findsOneWidget);
    });
  });
}
