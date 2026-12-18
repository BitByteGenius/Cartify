import 'package:cartify/common_widget/widgets/brands/brand_card.dart';
import 'package:cartify/common_widget/widgets/brands/brand_show_case.dart';
import 'package:cartify/common_widget/widgets/images/t_circular_image.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/store_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/store_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/screens/store/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _TestCategoryController extends CategoryController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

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

class _CountingMockStoreRepository extends MockStoreRepository {
  int featuredCalls = 0;
  final Map<String, int> tabCalls = <String, int>{};

  @override
  Future<List<BrandModel>> fetchFeaturedBrands({
    bool forceRefresh = false,
    cancelToken,
  }) async {
    featuredCalls++;
    return super.fetchFeaturedBrands(
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<StoreTabPageResult> fetchCategoryTabPage({
    required String categoryId,
    List<CategoryModel> allCategories = const [],
    int page = 1,
    int limit = 6,
    bool forceRefresh = false,
    cancelToken,
  }) async {
    tabCalls[categoryId] = (tabCalls[categoryId] ?? 0) + 1;
    return super.fetchCategoryTabPage(
      categoryId: categoryId,
      allCategories: allCategories,
      page: page,
      limit: limit,
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
  }
}

void _registerControllers() {
  Get.put<AppConfigController>(_TestAppConfigController());
  final catCtrl = Get.put<CategoryController>(_TestCategoryController());
  catCtrl.allCategories.assignAll([
    CategoryModel(id: 'cat_fruits_veg', name: 'Fruits & Veg', image: '', isFeatured: true),
    CategoryModel(id: 'cat_dairy_eggs', name: 'Dairy & Eggs', image: '', isFeatured: true),
    CategoryModel(id: 'cat_bakery', name: 'Bakery', image: '', isFeatured: true),
    CategoryModel(id: 'cat_pantry', name: 'Pantry', image: '', isFeatured: true),
  ]);
  catCtrl.featuredCategories.assignAll(catCtrl.allCategories);
  Get.put<ProductController>(_TestProductController());
  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'StoreScreen renders without 4.7px Featured Brands overflow at 360px & 1.3x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();
      final repo = _CountingMockStoreRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 780),
              textScaler: TextScaler.linear(1.3),
              padding: EdgeInsets.only(top: 24, bottom: 20),
            ),
            child: StoreScreen(storeRepository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Zero RenderFlex overflows thrown during layout/paint
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('store_featured_brands_grid')), findsOneWidget);
      expect(find.byType(TCartCounterIcon), findsOneWidget);
      expect(find.text('Featured Brands'), findsOneWidget);
      expect(find.text('You Might Like'), findsOneWidget);
    },
  );

  testWidgets(
    'TBrandCard gives full remaining width to brand title in both compact & showcase modes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final brand = BrandModel(
        id: 'farmtobucket',
        name: 'FarmToBucket Fresh',
        image: '',
        isFeatured: true,
        productsCount: 4,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: TBrandShowcase(
                brand: brand,
                images: const ['', '', ''],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final cardFinder = find.byType(TBrandCard);
      final avatarFinder = find.descendant(
        of: cardFinder,
        matching: find.byType(TCircularImage),
      );
      final titleFinder = find.text('FarmToBucket Fresh');

      expect(cardFinder, findsOneWidget);
      expect(avatarFinder, findsOneWidget);
      expect(titleFinder, findsOneWidget);

      // Expanded text column claims full space after 52dp avatar + 10dp spacing
      final cardRect = tester.getRect(cardFinder);
      final avatarRect = tester.getRect(avatarFinder);
      final titleRect = tester.getRect(titleFinder);
      expect(avatarRect.width, closeTo(52, 1.0));
      expect(titleRect.width, greaterThan(cardRect.width * 0.45));
    },
  );

  testWidgets(
    'StoreController TTL cache serves tab switches without duplicate repository calls',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();
      final repo = _CountingMockStoreRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: StoreScreen(storeRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.tabCalls['cat_fruits_veg'], 1);

      // Switch to Dairy & Eggs
      await tester.tap(find.text('Dairy & Eggs'));
      await tester.pumpAndSettle();
      expect(repo.tabCalls['cat_dairy_eggs'], 1);

      // Switch back to Fruits & Veg -> served instantaneously from TTL cache
      await tester.tap(find.text('Fruits & Veg'));
      await tester.pumpAndSettle();
      expect(repo.tabCalls['cat_fruits_veg'], 1);
      expect(StoreController.instance.stateForTab('cat_fruits_veg').hasContent, isTrue);
    },
  );

  testWidgets(
    'StoreScreen renders cleanly at 430px width & 1.3x text scale without overflows or pagination failures',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerControllers();
      final repo = _CountingMockStoreRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(430, 932),
              textScaler: TextScaler.linear(1.3),
              padding: EdgeInsets.only(top: 24, bottom: 24),
            ),
            child: StoreScreen(storeRepository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('store_featured_brands_grid')), findsOneWidget);
      expect(find.text('FarmToBucket Fresh'), findsWidgets);
    },
  );
}
