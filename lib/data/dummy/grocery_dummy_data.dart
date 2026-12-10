import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/coupon_model.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:cartify/features/shop/models/product_attributes_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/product_variation_model.dart';
import 'package:cartify/routes/routes.dart';
import 'package:cartify/utils/constants/enums.dart';

/// Isolated, self-contained grocery dummy dataset used as a graceful fallback
/// when the backend API is unreachable or has not yet been seeded.
///
/// To disable or remove dummy data completely for pure production API mode:
/// 1. Set [enabled] to `false`, OR
/// 2. Delete this file and remove its fallback calls from the repositories.
class GroceryDummyData {
  const GroceryDummyData._();

  /// Master switch controlling whether repositories/controllers may fall back
  /// to local grocery dummy data when live backend requests are unavailable.
  static const bool enabled = true;

  // ---------------------------------------------------------------------------
  // BRANDS
  // ---------------------------------------------------------------------------
  static final BrandModel farmToBucket = BrandModel(
    id: 'farmtobucket',
    name: 'FarmToBucket Fresh',
    image:
        'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
    isFeatured: true,
    productsCount: 4,
  );

  static final BrandModel amulGold = BrandModel(
    id: 'amulgold',
    name: 'Amul Gold',
    image:
        'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=200&q=80&auto=format&fit=crop',
    isFeatured: true,
    productsCount: 3,
  );

  static final BrandModel organicHarvest = BrandModel(
    id: 'organicharvest',
    name: 'Organic Harvest',
    image:
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=200&q=80&auto=format&fit=crop',
    isFeatured: true,
    productsCount: 4,
  );

  static final BrandModel bakerStreet = BrandModel(
    id: 'bakerstreet',
    name: 'Baker Street',
    image:
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200&q=80&auto=format&fit=crop',
    isFeatured: true,
    productsCount: 2,
  );

  static final BrandModel himalayanRoast = BrandModel(
    id: 'himalayanroast',
    name: 'Himalayan Roast',
    image:
        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200&q=80&auto=format&fit=crop',
    isFeatured: true,
    productsCount: 2,
  );

  static final BrandModel nutriCrunch = BrandModel(
    id: 'nutricrunch',
    name: 'NutriCrunch',
    image:
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=200&q=80&auto=format&fit=crop',
    isFeatured: false,
    productsCount: 3,
  );

  static final List<BrandModel> brands = [
    farmToBucket,
    amulGold,
    organicHarvest,
    bakerStreet,
    himalayanRoast,
    nutriCrunch,
  ];

  // ---------------------------------------------------------------------------
  // PROMOTIONAL BANNERS
  // ---------------------------------------------------------------------------
  static final List<BannerModel> banners = [
    BannerModel(
      imageUrl:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=1200&q=80&auto=format&fit=crop',
      targetScreen: TRoutes.store,
      active: true,
    ),
    BannerModel(
      imageUrl:
          'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=1200&q=80&auto=format&fit=crop',
      targetScreen: TRoutes.allProducts,
      active: true,
    ),
    BannerModel(
      imageUrl:
          'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=1200&q=80&auto=format&fit=crop',
      targetScreen: TRoutes.search,
      active: true,
    ),
    BannerModel(
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=1200&q=80&auto=format&fit=crop',
      targetScreen: TRoutes.favourites,
      active: true,
    ),
  ];

  // ---------------------------------------------------------------------------
  // GROCERY CATEGORIES & SUBCATEGORIES
  // ---------------------------------------------------------------------------
  static final List<CategoryModel> categories = [
    // Featured Root Categories
    CategoryModel(
      id: 'cat_fruits_veg',
      name: 'Fruits & Veg',
      image:
          'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_dairy_eggs',
      name: 'Dairy & Eggs',
      image:
          'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_bakery',
      name: 'Bakery',
      image:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_pantry',
      name: 'Pantry',
      image:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_beverages',
      name: 'Beverages',
      image:
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_snacks',
      name: 'Snacks & Nuts',
      image:
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_spices',
      name: 'Spices',
      image:
          'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat_household',
      name: 'Household',
      image:
          'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=400&q=80&auto=format&fit=crop',
      isFeatured: true,
    ),

    // Subcategories
    CategoryModel(
      id: 'sub_fresh_fruits',
      name: 'Fresh Fruits',
      parentId: 'cat_fruits_veg',
      image:
          'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_organic_veg',
      name: 'Organic Vegetables',
      parentId: 'cat_fruits_veg',
      image:
          'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_milk_ghee',
      name: 'Milk & Desi Ghee',
      parentId: 'cat_dairy_eggs',
      image:
          'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_farm_eggs',
      name: 'Farm Eggs',
      parentId: 'cat_dairy_eggs',
      image:
          'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_artisan_bread',
      name: 'Artisan Breads',
      parentId: 'cat_bakery',
      image:
          'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_rice_grains',
      name: 'Rice & Flours',
      parentId: 'cat_pantry',
      image:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_oils',
      name: 'Cold-Pressed Oils',
      parentId: 'cat_pantry',
      image:
          'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_coffee_tea',
      name: 'Tea & Coffee',
      parentId: 'cat_beverages',
      image:
          'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
    CategoryModel(
      id: 'sub_dry_fruits',
      name: 'Dry Fruits & Honey',
      parentId: 'cat_snacks',
      image:
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=400&q=80&auto=format&fit=crop',
      isFeatured: false,
    ),
  ];

  // ---------------------------------------------------------------------------
  // GROCERY PRODUCTS
  // ---------------------------------------------------------------------------
  static final List<ProductModel> products = [
    ProductModel(
      id: 'prod_001',
      sku: 'GR-FRT-001',
      title: 'Organic Honeycrisp Apples',
      stock: 48,
      price: 220,
      salePrice: 179,
      isFeatured: true,
      categoryId: 'cat_fruits_veg',
      brand: farmToBucket,
      thumbnail:
          'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Handpicked orchard-fresh Honeycrisp apples with natural crunch, zero synthetic wax, and crisp sweetness.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Pack Size', values: ['500g', '1kg', '2kg']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_app_500g',
          sku: 'GR-FRT-001-500G',
          image:
              'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
          description: 'Fresh 500g family pack (3-4 apples)',
          price: 120,
          salePrice: 99,
          stock: 20,
          attributeValues: {'Pack Size': '500g'},
        ),
        ProductVariationModel(
          id: 'v_app_1kg',
          sku: 'GR-FRT-001-1KG',
          image:
              'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80&auto=format&fit=crop',
          description: 'Value 1kg orchard basket',
          price: 220,
          salePrice: 179,
          stock: 18,
          attributeValues: {'Pack Size': '1kg'},
        ),
        ProductVariationModel(
          id: 'v_app_2kg',
          sku: 'GR-FRT-001-2KG',
          image:
              'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
          description: 'Weekly 2kg saver crate',
          price: 410,
          salePrice: 339,
          stock: 10,
          attributeValues: {'Pack Size': '2kg'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_002',
      sku: 'GR-VEG-002',
      title: 'Hass Avocados (Ripe Pack of 2)',
      stock: 32,
      price: 240,
      salePrice: 195,
      isFeatured: true,
      categoryId: 'cat_fruits_veg',
      brand: farmToBucket,
      thumbnail:
          'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Creamy nutrient-dense Hass avocados sourced fresh daily for sourdough toast, salads, and guacamole.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_003',
      sku: 'GR-VEG-003',
      title: 'Vine-Ripened Cherry Tomatoes (500g)',
      stock: 44,
      price: 110,
      salePrice: 89,
      isFeatured: false,
      categoryId: 'cat_fruits_veg',
      brand: farmToBucket,
      thumbnail:
          'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Sweet hydroponic cherry tomatoes harvested on the vine for vibrant salads and sauces.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_004',
      sku: 'GR-VEG-004',
      title: 'Organic Baby Spinach Leaves (250g)',
      stock: 36,
      price: 75,
      salePrice: 59,
      isFeatured: false,
      categoryId: 'cat_fruits_veg',
      brand: farmToBucket,
      thumbnail:
          'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Triple-washed tender baby spinach ready for smoothies, sautéed greens, and curries.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_005',
      sku: 'GR-DAI-005',
      title: 'A2 Gir Cow Fresh Farm Milk',
      stock: 60,
      price: 95,
      salePrice: 85,
      isFeatured: true,
      categoryId: 'cat_dairy_eggs',
      brand: amulGold,
      thumbnail:
          'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Pure chilled A2 whole cow milk delivered farm-to-door in eco glass bottles.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Volume', values: ['500ml', '1L']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_milk_500ml',
          sku: 'GR-DAI-005-500',
          image:
              'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
          description: '500ml chilled morning bottle',
          price: 52,
          salePrice: 46,
          stock: 30,
          attributeValues: {'Volume': '500ml'},
        ),
        ProductVariationModel(
          id: 'v_milk_1l',
          sku: 'GR-DAI-005-1L',
          image:
              'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
          description: '1 Litre family glass bottle',
          price: 95,
          salePrice: 85,
          stock: 30,
          attributeValues: {'Volume': '1L'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_006',
      sku: 'GR-DAI-006',
      title: 'Bilona Cultured Desi Cow Ghee',
      stock: 28,
      price: 760,
      salePrice: 649,
      isFeatured: true,
      categoryId: 'cat_dairy_eggs',
      brand: amulGold,
      thumbnail:
          'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Slow-simmered traditional Bilona A2 ghee with rich nutty aroma and granular texture.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Jar Size', values: ['500ml', '1L']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_ghee_500ml',
          sku: 'GR-DAI-006-500',
          image:
              'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=800&q=80&auto=format&fit=crop',
          description: '500ml glass jar',
          price: 760,
          salePrice: 649,
          stock: 16,
          attributeValues: {'Jar Size': '500ml'},
        ),
        ProductVariationModel(
          id: 'v_ghee_1l',
          sku: 'GR-DAI-006-1L',
          image:
              'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=800&q=80&auto=format&fit=crop',
          description: '1 Litre value family jar',
          price: 1450,
          salePrice: 1249,
          stock: 12,
          attributeValues: {'Jar Size': '1L'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_007',
      sku: 'GR-DAI-007',
      title: 'Free-Range Farm Brown Eggs (12 Pack)',
      stock: 40,
      price: 145,
      salePrice: 125,
      isFeatured: false,
      categoryId: 'cat_dairy_eggs',
      brand: amulGold,
      thumbnail:
          'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Pasture-raised high-protein brown eggs with deep golden yolks, packed fresh daily.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_008',
      sku: 'GR-BAK-008',
      title: 'Artisan Sourdough Country Loaf',
      stock: 24,
      price: 165,
      salePrice: 140,
      isFeatured: true,
      categoryId: 'cat_bakery',
      brand: bakerStreet,
      thumbnail:
          'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Slow-fermented 24-hour stone-baked sourdough with caramelized crust and light airy crumb.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_009',
      sku: 'GR-BAK-009',
      title: 'Whole Grain Butter Croissants (4 Pack)',
      stock: 18,
      price: 210,
      salePrice: 179,
      isFeatured: false,
      categoryId: 'cat_bakery',
      brand: bakerStreet,
      thumbnail:
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Flaky golden laminated croissants crafted with pure cultured butter and whole wheat flour.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_010',
      sku: 'GR-PAN-010',
      title: 'Aged Himalayan Basmati Rice',
      stock: 50,
      price: 210,
      salePrice: 175,
      isFeatured: true,
      categoryId: 'cat_pantry',
      brand: organicHarvest,
      thumbnail:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Extra-long aromatic basmati grains naturally aged 18 months for non-sticky fluffy pulao.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Weight', values: ['1kg', '5kg']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_rice_1kg',
          sku: 'GR-PAN-010-1KG',
          image:
              'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
          description: '1kg resealable pantry pouch',
          price: 210,
          salePrice: 175,
          stock: 25,
          attributeValues: {'Weight': '1kg'},
        ),
        ProductVariationModel(
          id: 'v_rice_5kg',
          sku: 'GR-PAN-010-5KG',
          image:
              'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
          description: '5kg family pantry pack',
          price: 920,
          salePrice: 780,
          stock: 25,
          attributeValues: {'Weight': '5kg'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_011',
      sku: 'GR-PAN-011',
      title: 'Cold-Pressed Extra Virgin Olive Oil',
      stock: 26,
      price: 680,
      salePrice: 549,
      isFeatured: true,
      categoryId: 'cat_pantry',
      brand: organicHarvest,
      thumbnail:
          'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'First cold-press olive oil rich in antioxidants and fruity notes for roasting and dressings.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Bottle', values: ['500ml', '1L']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_oil_500ml',
          sku: 'GR-PAN-011-500',
          image:
              'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
          description: '500ml UV-protected dark glass bottle',
          price: 680,
          salePrice: 549,
          stock: 14,
          attributeValues: {'Bottle': '500ml'},
        ),
        ProductVariationModel(
          id: 'v_oil_1l',
          sku: 'GR-PAN-011-1L',
          image:
              'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
          description: '1 Litre chef bottle',
          price: 1290,
          salePrice: 1049,
          stock: 12,
          attributeValues: {'Bottle': '1L'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_012',
      sku: 'GR-BEV-012',
      title: 'Single-Origin Arabica Coffee Beans',
      stock: 30,
      price: 480,
      salePrice: 399,
      isFeatured: true,
      categoryId: 'cat_beverages',
      brand: himalayanRoast,
      thumbnail:
          'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Medium-dark estate Chikmagalur Arabica roasted in small batches with dark cocoa & caramel notes.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_013',
      sku: 'GR-BEV-013',
      title: 'Kashmiri Saffron & Rose Green Tea',
      stock: 38,
      price: 320,
      salePrice: 259,
      isFeatured: false,
      categoryId: 'cat_beverages',
      brand: himalayanRoast,
      thumbnail:
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Loose-leaf green tea blended with Kashmiri saffron strands, cardamom, and crushed almonds.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_014',
      sku: 'GR-SNK-014',
      title: 'California Roasted Sea-Salt Almonds',
      stock: 42,
      price: 390,
      salePrice: 329,
      isFeatured: false,
      categoryId: 'cat_snacks',
      brand: nutriCrunch,
      thumbnail:
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Crunchy slow-roasted whole almonds lightly dusted with Himalayan pink salt.',
      productType: ProductType.variable.toString(),
      productAttributes: [
        ProductAttributeModel(name: 'Pack', values: ['250g', '500g']),
      ],
      productVariations: [
        ProductVariationModel(
          id: 'v_alm_250g',
          sku: 'GR-SNK-014-250',
          image:
              'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
          description: '250g snack pouch',
          price: 390,
          salePrice: 329,
          stock: 22,
          attributeValues: {'Pack': '250g'},
        ),
        ProductVariationModel(
          id: 'v_alm_500g',
          sku: 'GR-SNK-014-500',
          image:
              'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
          description: '500g family jar',
          price: 740,
          salePrice: 619,
          stock: 20,
          attributeValues: {'Pack': '500g'},
        ),
      ],
    ),
    ProductModel(
      id: 'prod_015',
      sku: 'GR-SPC-015',
      title: 'Organic Turmeric & Malabar Pepper Combo',
      stock: 55,
      price: 260,
      salePrice: 215,
      isFeatured: false,
      categoryId: 'cat_spices',
      brand: organicHarvest,
      thumbnail:
          'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'High-curcumin Lakadong turmeric paired with bold whole Tellicherry black peppercorns.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_016',
      sku: 'GR-HHD-016',
      title: 'Raw Wild Forest Acacia Honey (500g)',
      stock: 34,
      price: 420,
      salePrice: 349,
      isFeatured: false,
      categoryId: 'cat_snacks',
      brand: nutriCrunch,
      thumbnail:
          'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Unfiltered, unheated Himalayan forest honey rich in natural pollen and enzymes.',
      productType: ProductType.single.toString(),
    ),
    ProductModel(
      id: 'prod_017',
      sku: 'GR-HHD-017',
      title: 'Plant-Based Citrus Dish Wash Gel (750ml)',
      stock: 46,
      price: 195,
      salePrice: 159,
      isFeatured: false,
      categoryId: 'cat_household',
      brand: nutriCrunch,
      thumbnail:
          'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=800&q=80&auto=format&fit=crop',
      images: [
        'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=800&q=80&auto=format&fit=crop',
      ],
      description:
          'Biodegradable grease-cutting kitchen cleanser infused with natural lemon essential oils.',
      productType: ProductType.single.toString(),
    ),
  ];

  // ---------------------------------------------------------------------------
  // COUPONS
  // ---------------------------------------------------------------------------
  static final List<CouponModel> coupons = [
    CouponModel(
      id: 'cpn_fresh10',
      code: 'FRESH10',
      discountAmount: 50,
      minAmount: 299,
      isActive: true,
      expiryDate: DateTime.now().add(const Duration(days: 90)),
    ),
    CouponModel(
      id: 'cpn_grocery50',
      code: 'GROCERY50',
      discountAmount: 75,
      minAmount: 499,
      isActive: true,
      expiryDate: DateTime.now().add(const Duration(days: 90)),
    ),
    CouponModel(
      id: 'cpn_cartify100',
      code: 'CARTIFY100',
      discountAmount: 100,
      minAmount: 799,
      isActive: true,
      expiryDate: DateTime.now().add(const Duration(days: 90)),
    ),
    CouponModel(
      id: 'cpn_welcome150',
      code: 'WELCOME150',
      discountAmount: 150,
      minAmount: 1200,
      isActive: true,
      expiryDate: DateTime.now().add(const Duration(days: 90)),
    ),
  ];

  // ---------------------------------------------------------------------------
  // SAMPLE ORDERS
  // ---------------------------------------------------------------------------
  static final List<OrderModel> orders = [
    OrderModel(
      id: 'CRT-2041',
      userId: 'demo_user',
      status: 'delivered',
      totalAmount: 439,
      orderDate: DateTime.now().subtract(const Duration(days: 4)),
      deliveryDate: DateTime.now().subtract(const Duration(days: 3)),
      paymentMethod: 'Google Pay',
      address: AddressModel(
        id: 'addr_demo_1',
        name: 'Home Kitchen',
        phoneNumber: '+91 9876543210',
        street: '42 Green Park Avenue',
        postalCode: '110016',
        city: 'New Delhi',
        state: 'Delhi',
        country: 'India',
        selectedAddress: true,
      ),
      items: CartItemModel(
        cartId: 'cart_2041',
        items: [
          CartItemModel(
            productId: 'prod_001',
            variationId: 'v_app_1kg',
            title: 'Organic Honeycrisp Apples',
            image: products[0].thumbnail,
            brandName: farmToBucket.name,
            price: 179,
            quantity: 2,
            selectedVariation: {'Pack Size': '1kg'},
          ),
          CartItemModel(
            productId: 'prod_005',
            variationId: 'v_milk_1l',
            title: 'A2 Gir Cow Fresh Farm Milk',
            image: products[4].thumbnail,
            brandName: amulGold.name,
            price: 85,
            quantity: 1,
            selectedVariation: {'Volume': '1L'},
          ),
        ],
      ),
    ),
  ];

  // ---------------------------------------------------------------------------
  // QUERY HELPERS FOR FALLBACK FILTERING & SORTING
  // ---------------------------------------------------------------------------
  static List<ProductModel> getFeaturedProducts({int limit = 8}) {
    if (!enabled) return const [];
    return products
        .where((p) => p.isFeatured == true)
        .take(limit)
        .toList();
  }

  static List<ProductModel> queryProducts({
    String? categoryId,
    String? brandId,
    String? search,
    String? sort,
    bool? onSale,
  }) {
    if (!enabled) return const [];

    Iterable<ProductModel> list = products;

    if (categoryId != null && categoryId.isNotEmpty) {
      final matchingSubIds = categories
          .where((c) => c.parentId == categoryId)
          .map((c) => c.id)
          .toSet();
      list = list.where(
        (p) =>
            p.categoryId == categoryId ||
            matchingSubIds.contains(p.categoryId),
      );
    }

    if (brandId != null && brandId.isNotEmpty) {
      list = list.where(
        (p) =>
            (p.brand?.id.toLowerCase() ?? '') == brandId.toLowerCase() ||
            (p.brand?.name.toLowerCase() ?? '') == brandId.toLowerCase(),
      );
    }

    if (onSale == true) {
      list = list.where((p) => (p.salePrice ?? 0) > 0);
    }

    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      list = list.where(
        (p) =>
            p.title.toLowerCase().contains(q) ||
            (p.description ?? '').toLowerCase().contains(q) ||
            (p.brand?.name.toLowerCase() ?? '').contains(q),
      );
    }

    final result = list.toList();
    switch (sort) {
      case 'price_asc':
        result.sort((a, b) => _effectivePrice(a).compareTo(_effectivePrice(b)));
        break;
      case 'price_desc':
        result.sort((a, b) => _effectivePrice(b).compareTo(_effectivePrice(a)));
        break;
      case 'name':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'sale':
        result.sort(
          (a, b) => ((b.salePrice ?? 0) > 0 ? 1 : 0)
              .compareTo((a.salePrice ?? 0) > 0 ? 1 : 0),
        );
        break;
      case 'popular':
        result.sort(
          (a, b) => (b.isFeatured == true ? 1 : 0)
              .compareTo(a.isFeatured == true ? 1 : 0),
        );
        break;
    }

    return result;
  }

  static CouponModel? findCoupon(String code) {
    if (!enabled) return null;
    final normalized = code.trim().toUpperCase();
    for (final coupon in coupons) {
      if (coupon.code.toUpperCase() == normalized &&
          coupon.isActive &&
          coupon.expiryDate.isAfter(DateTime.now())) {
        return coupon;
      }
    }
    return null;
  }

  static List<String> getBrandPreviewImages(String brandId) {
    if (!enabled) return const [];
    final imgs = products
        .where((p) => p.brand?.id == brandId && p.thumbnail.isNotEmpty)
        .map((p) => p.thumbnail)
        .take(3)
        .toList();
    return imgs;
  }

  static double _effectivePrice(ProductModel product) =>
      (product.salePrice ?? 0) > 0 ? product.salePrice! : product.price;
}
