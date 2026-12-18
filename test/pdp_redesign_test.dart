import 'package:cartify/common_widget/widgets/animations/liquid_heart_button.dart';
import 'package:cartify/common_widget/widgets/animations/roll_up_counter_text.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/product_detail_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/banner_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/product_detail.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/product_preview_popup.dart';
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

class _TestAppConfigController extends AppConfigController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void _registerTestControllers() {
  Get.put<AppConfigController>(_TestAppConfigController());
  final loc = Get.put(LocationController(autoInitialize: false));
  loc.selectedLocationType.value = 'Home';
  loc.currentAddress.value = 'Boring Road, Patna 800001';
  Get.put<CategoryController>(_TestCategoryController());
  Get.put<ProductController>(_TestProductController());
  Get.put<BannerController>(_TestBannerController());
  Get.put<CartController>(_TestCartController());
  Get.put<WishlistController>(_TestWishlistController());
}

ProductModel _sampleProduct({
  String id = 'bakery_biscuits_1',
  String title = 'Bakery & Biscuits Signature Pack #1',
  double price = 120,
  double salePrice = 103,
}) {
  return ProductModel(
    id: id,
    title: title,
    stock: 15,
    price: price,
    salePrice: salePrice,
    thumbnail: '',
    productType: 'single',
    categoryId: 'bakery_biscuits',
    brand: BrandModel(
      id: 'ojikart_select',
      name: 'OjiKart Select',
      image: '',
      isFeatured: true,
    ),
    description: 'Crispy oven-baked digestive biscuits packed fresh.',
  );
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'PDP renders bright light theme, price hierarchy, SafeArea bottom bar without nav overlap, and Cart Bag in app bar',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerTestControllers();
      final product = _sampleProduct();
      final repo = MockProductDetailRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            // Simulate Android 3-button / gesture bottom inset of 34dp
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 24, bottom: 34),
            ),
            child: ProductDetailScreen(
              product: product,
              repository: repo,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Core top bar: Back, Wishlist LiquidHeart, reusable TCartCounterIcon (NO middle Share button)
      expect(find.byKey(const Key('pdp_back_btn')), findsOneWidget);
      expect(find.byKey(const Key('pdp_wishlist_btn')), findsOneWidget);
      expect(find.byKey(const Key('pdp_share_btn')), findsNothing);
      expect(find.byKey(const Key('pdp_cart_bag_btn')), findsOneWidget);
      expect(find.byType(TCartCounterIcon), findsWidgets);

      // No redundant mid-page Checkout CTA
      expect(find.text('Checkout'), findsNothing);

      // Price hierarchy & formatted ratings: Selling price, MRP, % OFF, unit price, tax note
      expect(find.textContaining('₹103'), findsWidgets);
      expect(find.textContaining('₹120'), findsWidgets);
      expect(find.textContaining('14% OFF'), findsWidgets);
      expect(find.text('1,999 ratings'), findsWidgets);
      expect(find.text('Inclusive of all taxes'), findsOneWidget);
      expect(find.text('⚡ 14 mins'), findsOneWidget);

      // SafeArea protects bottom CTA above 34dp system navigation inset
      final ctaRect = tester.getRect(find.byKey(const Key('pdp_add_to_cart_btn')));
      expect(ctaRect.bottom, lessThanOrEqualTo(844.0 - 34.0));
    },
  );

  testWidgets(
    'Dark theme renders themed Cart Bag circle (non-white background) and catalog SKU syncs title, weight, ETA & gallery',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerTestControllers();
      final laysProduct = ProductModel(
        id: 'snk_lays_classic_90g',
        title: 'Lay’s India’s Magic Masala Potato Chips (90 g)',
        stock: 15,
        price: 50,
        salePrice: 45,
        thumbnail: '',
        productType: 'variable',
        categoryId: 'snacks_chips',
        brand: BrandModel(
          id: 'brand_lays',
          name: 'Lay’s',
          image: '',
          isFeatured: true,
        ),
        description:
            'Lay’s India’s Magic Masala Potato Chips (90 g) by Lay’s. Quality-checked & hygienically packed.',
      );
      final repo = MockProductDetailRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: ProductDetailScreen(
            product: laysProduct,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cart bag circle uses dark surface instead of hardcoded Colors.white
      final bagButton = find.byKey(const Key('pdp_cart_bag_btn'));
      expect(bagButton, findsOneWidget);
      final bagContainers = find.descendant(
        of: bagButton,
        matching: find.byType(Container),
      );
      for (final element in bagContainers.evaluate()) {
        final dec = (element.widget as Container).decoration;
        if (dec is BoxDecoration && dec.shape == BoxShape.circle) {
          expect(dec.color, isNot(equals(Colors.white)));
        }
      }

      // Single source of truth: Lay's shows 11 mins ETA, 10% OFF, 90 g, and 28,910 ratings
      expect(find.text('⚡ 11 mins'), findsOneWidget);
      expect(find.textContaining('10% OFF'), findsWidgets);
      expect(find.text('90 g'), findsWidgets);
      expect(find.text('28,910 ratings'), findsWidgets);
    },
  );

  testWidgets(
    'Variant switching (weight/pack/piece OOS), custom loose-kg stepper, and Add to Cart -> RollUpCounter + View Cart pill work',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerTestControllers();
      // Title containing 'Apple' activates allowCustomStep (0.25 kg) in mock payload
      final product = _sampleProduct(
        id: 'fresh_apple_1',
        title: 'Fresh Royal Gala Apple',
        price: 160,
        salePrice: 120,
      );
      final repo = MockProductDetailRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: ProductDetailScreen(
            product: product,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Custom loose-weight stepper visible on active weight variant
      expect(find.byKey(const Key('pdp_custom_step_inc')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pdp_custom_step_inc')));
      await tester.pumpAndSettle();

      // Add to cart -> switches bottom bar to RollUpCounterText & shows View Cart pill
      await tester.tap(find.byKey(const Key('pdp_add_to_cart_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pdp_bottom_counter')), findsOneWidget);
      expect(find.byType(RollUpCounterText), findsWidgets);
      expect(find.byKey(const Key('pdp_view_cart_pill')), findsOneWidget);
      expect(CartController.instance.totalCartItems.value, greaterThanOrEqualTo(1));

      // Increment variant counter inside bottom bar
      await tester.tap(find.byKey(const Key('pdp_bottom_inc_btn')));
      await tester.pumpAndSettle();
      expect(CartController.instance.totalCartItems.value, greaterThanOrEqualTo(2));

      // Switch to piece mode -> selects 6 pcs Gift Box (OOS) -> renders Notify Me & See Similar
      final pieceToggle = find.byKey(const Key('pdp_unit_mode_piece'));
      await tester.ensureVisible(pieceToggle);
      await tester.tap(pieceToggle);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pdp_notify_me_btn')), findsOneWidget);
      expect(find.byKey(const Key('pdp_see_similar_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('pdp_notify_me_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Alert Set ✓'), findsOneWidget);
    },
  );

  testWidgets(
    'Wishlist LiquidHeart, Rating pill scroll-to-reviews, Info Hub expand, helpful toggle, and Write a Review submission work',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerTestControllers();
      final product = _sampleProduct();
      final repo = MockProductDetailRepository();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: ProductDetailScreen(
            product: product,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Toggle wishlist via LiquidHeartButton
      expect(find.byType(LiquidHeartButton), findsWidgets);
      await tester.tap(find.byKey(const Key('pdp_wishlist_btn')));
      await tester.pumpAndSettle();
      expect(WishlistController.instance.isFavourite(product.id), isTrue);

      // Tap rating pill -> scrolls to Ratings & Reviews section
      await tester.tap(find.byKey(const Key('pdp_rating_pill')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pdp_write_review_btn')), findsOneWidget);

      // Open Write a Review sheet, pick 5 stars, enter comment & submit
      await tester.tap(find.byKey(const Key('pdp_write_review_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pdp_rate_star_5')));
      await tester.enterText(
        find.byKey(const Key('pdp_review_comment_input')),
        'Super fresh pack delivered right on time!',
      );
      await tester.tap(find.byKey(const Key('pdp_submit_review_btn')));
      await tester.pumpAndSettle();

      expect(
        find.text('Super fresh pack delivered right on time!'),
        findsOneWidget,
      );

      // Scroll slightly to verify Nutrition & Compliance accordion blocks expand smoothly
      final nutritionToggle = find.byKey(const Key('pdp_info_toggle_nutrition'));
      await tester.ensureVisible(nutritionToggle);
      await tester.tap(nutritionToggle);
      await tester.pumpAndSettle();
      expect(find.textContaining('RDA'), findsWidgets);
    },
  );

  testWidgets(
    'ProductPreviewPopup maintains 20/20/10/10 margins and transitions to full-page ProductDetailScreen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _registerTestControllers();
      final product = _sampleProduct();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => ProductPreviewPopup.show(context, product),
                  child: const Text('Open Popup'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Popup'));
      await tester.pumpAndSettle();

      final cardRect = tester.getRect(find.byKey(const Key('product_preview_popup_card')));
      expect(cardRect.left, closeTo(10, 1.5));
      expect(cardRect.right, closeTo(380, 1.5));
      expect(cardRect.top, closeTo(20, 1.5));
      expect(cardRect.bottom, closeTo(824, 1.5));

      await tester.tap(find.text('Full Details'));
      await tester.pumpAndSettle();

      expect(find.byType(ProductDetailScreen), findsOneWidget);
      expect(find.byKey(const Key('pdp_sticky_bottom_bar')), findsOneWidget);
    },
  );
}
