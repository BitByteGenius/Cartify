import 'package:cartify/routes/routes.dart';
import 'package:cartify/utils/constants/image_string.dart';

/// Structured mock JSON payloads mirroring backend REST endpoints for:
/// - `GET /api/brands`
/// - `GET /api/banners`
/// - `GET /api/categories`
/// - `GET /api/products`
/// - `GET /api/coupons/:code`
/// - `GET /api/orders`
/// - `GET /api/v1/products/:id/reviews`
const List<Map<String, dynamic>> mockBrandsJson = [
  {
    'Id': 'farmtobucket',
    'Name': 'FarmToBucket Fresh',
    'Image':
        'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'ProductsCount': 4,
  },
  {
    'Id': 'amulgold',
    'Name': 'Amul Gold',
    'Image':
        'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'ProductsCount': 3,
  },
  {
    'Id': 'organicharvest',
    'Name': 'Organic Harvest',
    'Image':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'ProductsCount': 4,
  },
  {
    'Id': 'bakerstreet',
    'Name': 'Baker Street',
    'Image':
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'ProductsCount': 2,
  },
  {
    'Id': 'himalayanroast',
    'Name': 'Himalayan Roast',
    'Image':
        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'ProductsCount': 2,
  },
  {
    'Id': 'nutricrunch',
    'Name': 'NutriCrunch',
    'Image':
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'ProductsCount': 2,
  },
  {
    'Id': 'purehome',
    'Name': 'PureHome Eco',
    'Image':
        'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=200&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'ProductsCount': 2,
  },
];

const List<Map<String, dynamic>> mockBannersJson = [
  {
    'ImageUrl':
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=1200&q=80&auto=format&fit=crop',
    'TargetScreen': TRoutes.store,
    'Active': true,
  },
  {
    'ImageUrl':
        'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=1200&q=80&auto=format&fit=crop',
    'TargetScreen': TRoutes.allProducts,
    'Active': true,
  },
  {
    'ImageUrl':
        'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=1200&q=80&auto=format&fit=crop',
    'TargetScreen': TRoutes.search,
    'Active': true,
  },
  {
    'ImageUrl':
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=1200&q=80&auto=format&fit=crop',
    'TargetScreen': TRoutes.favourites,
    'Active': true,
  },
];

const List<Map<String, dynamic>> mockCategoriesJson = [
  {
    'id': 'cat_fruits_veg',
    'Name': 'Fruits & Veg',
    'Image':
        'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_dairy_eggs',
    'Name': 'Dairy & Eggs',
    'Image':
        'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_bakery',
    'Name': 'Bakery',
    'Image':
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_pantry',
    'Name': 'Pantry',
    'Image':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_beverages',
    'Name': 'Beverages',
    'Image':
        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_snacks',
    'Name': 'Snacks & Nuts',
    'Image':
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_spices',
    'Name': 'Spices',
    'Image':
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'cat_household',
    'Name': 'Household',
    'Image':
        'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': true,
    'IsActive': true,
  },
  {
    'id': 'sub_fresh_fruits',
    'Name': 'Fresh Fruits',
    'ParentId': 'cat_fruits_veg',
    'Image':
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_organic_veg',
    'Name': 'Organic Vegetables',
    'ParentId': 'cat_fruits_veg',
    'Image':
        'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_milk_ghee',
    'Name': 'Milk & Desi Ghee',
    'ParentId': 'cat_dairy_eggs',
    'Image':
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_farm_eggs',
    'Name': 'Farm Eggs',
    'ParentId': 'cat_dairy_eggs',
    'Image':
        'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_artisan_bread',
    'Name': 'Artisan Breads',
    'ParentId': 'cat_bakery',
    'Image':
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_rice_grains',
    'Name': 'Rice & Flours',
    'ParentId': 'cat_pantry',
    'Image':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_oils',
    'Name': 'Cold-Pressed Oils',
    'ParentId': 'cat_pantry',
    'Image':
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_coffee_tea',
    'Name': 'Tea & Coffee',
    'ParentId': 'cat_beverages',
    'Image':
        'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
  {
    'id': 'sub_dry_fruits',
    'Name': 'Dry Fruits & Honey',
    'ParentId': 'cat_snacks',
    'Image':
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=400&q=80&auto=format&fit=crop',
    'IsFeatured': false,
    'IsActive': true,
  },
];

const List<Map<String, dynamic>> mockProductsJson = [
  {
    'id': 'prod_001',
    'SKU': 'GR-FRT-001',
    'Title': 'Organic Honeycrisp Apples',
    'Stock': 48,
    'Price': 220.0,
    'SalePrice': 179.0,
    'IsFeatured': true,
    'CategoryId': 'cat_fruits_veg',
    'Brand': {
      'Id': 'farmtobucket',
      'Name': 'FarmToBucket Fresh',
      'Image':
          'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Handpicked orchard-fresh Honeycrisp apples with natural crunch, zero synthetic wax, and crisp sweetness.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Pack Size',
        'Values': ['500g', '1kg', '2kg'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_app_500g',
        'SKU': 'GR-FRT-001-500G',
        'Image':
            'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
        'Description': 'Fresh 500g family pack (3-4 apples)',
        'Price': 120.0,
        'SalePrice': 99.0,
        'Stock': 20,
        'AttributeValues': {'Pack Size': '500g'},
      },
      {
        'Id': 'v_app_1kg',
        'SKU': 'GR-FRT-001-1KG',
        'Image':
            'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80&auto=format&fit=crop',
        'Description': 'Value 1kg orchard basket',
        'Price': 220.0,
        'SalePrice': 179.0,
        'Stock': 18,
        'AttributeValues': {'Pack Size': '1kg'},
      },
      {
        'Id': 'v_app_2kg',
        'SKU': 'GR-FRT-001-2KG',
        'Image':
            'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
        'Description': 'Weekly 2kg saver crate',
        'Price': 410.0,
        'SalePrice': 339.0,
        'Stock': 10,
        'AttributeValues': {'Pack Size': '2kg'},
      },
    ],
  },
  {
    'id': 'prod_002',
    'SKU': 'GR-VEG-002',
    'Title': 'Hass Avocados (Ripe Pack of 2)',
    'Stock': 32,
    'Price': 240.0,
    'SalePrice': 195.0,
    'IsFeatured': true,
    'CategoryId': 'cat_fruits_veg',
    'Brand': {
      'Id': 'farmtobucket',
      'Name': 'FarmToBucket Fresh',
      'Image':
          'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Creamy nutrient-dense Hass avocados sourced fresh daily for sourdough toast, salads, and guacamole.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_003',
    'SKU': 'GR-VEG-003',
    'Title': 'Vine-Ripened Cherry Tomatoes (500g)',
    'Stock': 44,
    'Price': 110.0,
    'SalePrice': 89.0,
    'IsFeatured': false,
    'CategoryId': 'cat_fruits_veg',
    'Brand': {
      'Id': 'farmtobucket',
      'Name': 'FarmToBucket Fresh',
      'Image':
          'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Sweet hydroponic cherry tomatoes harvested on the vine for vibrant salads and sauces.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_004',
    'SKU': 'GR-VEG-004',
    'Title': 'Organic Baby Spinach Leaves (250g)',
    'Stock': 36,
    'Price': 75.0,
    'SalePrice': 59.0,
    'IsFeatured': false,
    'CategoryId': 'cat_fruits_veg',
    'Brand': {
      'Id': 'farmtobucket',
      'Name': 'FarmToBucket Fresh',
      'Image':
          'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Triple-washed tender baby spinach ready for smoothies, sautéed greens, and curries.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_005',
    'SKU': 'GR-DAI-005',
    'Title': 'A2 Gir Cow Fresh Farm Milk',
    'Stock': 60,
    'Price': 95.0,
    'SalePrice': 85.0,
    'IsFeatured': true,
    'CategoryId': 'cat_dairy_eggs',
    'Brand': {
      'Id': 'amulgold',
      'Name': 'Amul Gold',
      'Image':
          'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 3,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Pure chilled A2 whole cow milk delivered farm-to-door in eco glass bottles.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Volume',
        'Values': ['500ml', '1L'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_milk_500ml',
        'SKU': 'GR-DAI-005-500',
        'Image':
            'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
        'Description': '500ml chilled morning bottle',
        'Price': 52.0,
        'SalePrice': 46.0,
        'Stock': 30,
        'AttributeValues': {'Volume': '500ml'},
      },
      {
        'Id': 'v_milk_1l',
        'SKU': 'GR-DAI-005-1L',
        'Image':
            'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
        'Description': '1 Litre family glass bottle',
        'Price': 95.0,
        'SalePrice': 85.0,
        'Stock': 30,
        'AttributeValues': {'Volume': '1L'},
      },
    ],
  },
  {
    'id': 'prod_006',
    'SKU': 'GR-DAI-006',
    'Title': 'Bilona Cultured Desi Cow Ghee',
    'Stock': 28,
    'Price': 760.0,
    'SalePrice': 649.0,
    'IsFeatured': true,
    'CategoryId': 'cat_dairy_eggs',
    'Brand': {
      'Id': 'amulgold',
      'Name': 'Amul Gold',
      'Image':
          'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 3,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Slow-simmered traditional Bilona A2 ghee with rich nutty aroma and granular texture.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Jar Size',
        'Values': ['500ml', '1L'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_ghee_500ml',
        'SKU': 'GR-DAI-006-500',
        'Image':
            'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?w=800&q=80&auto=format&fit=crop',
        'Description': '500ml glass jar',
        'Price': 760.0,
        'SalePrice': 649.0,
        'Stock': 16,
        'AttributeValues': {'Jar Size': '500ml'},
      },
      {
        'Id': 'v_ghee_1l',
        'SKU': 'GR-DAI-006-1L',
        'Image':
            'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?w=800&q=80&auto=format&fit=crop',
        'Description': '1 Litre value family jar',
        'Price': 1450.0,
        'SalePrice': 1249.0,
        'Stock': 12,
        'AttributeValues': {'Jar Size': '1L'},
      },
    ],
  },
  {
    'id': 'prod_007',
    'SKU': 'GR-DAI-007',
    'Title': 'Free-Range Farm Brown Eggs (12 Pack)',
    'Stock': 40,
    'Price': 145.0,
    'SalePrice': 125.0,
    'IsFeatured': false,
    'CategoryId': 'cat_dairy_eggs',
    'Brand': {
      'Id': 'amulgold',
      'Name': 'Amul Gold',
      'Image':
          'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 3,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Pasture-raised high-protein brown eggs with deep golden yolks, packed fresh daily.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_008',
    'SKU': 'GR-BAK-008',
    'Title': 'Artisan Sourdough Country Loaf',
    'Stock': 24,
    'Price': 165.0,
    'SalePrice': 140.0,
    'IsFeatured': true,
    'CategoryId': 'cat_bakery',
    'Brand': {
      'Id': 'bakerstreet',
      'Name': 'Baker Street',
      'Image':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 2,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Slow-fermented 24-hour stone-baked sourdough with caramelized crust and light airy crumb.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_009',
    'SKU': 'GR-BAK-009',
    'Title': 'Whole Grain Butter Croissants (4 Pack)',
    'Stock': 18,
    'Price': 210.0,
    'SalePrice': 179.0,
    'IsFeatured': false,
    'CategoryId': 'cat_bakery',
    'Brand': {
      'Id': 'bakerstreet',
      'Name': 'Baker Street',
      'Image':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 2,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Flaky golden laminated croissants crafted with pure cultured butter and whole wheat flour.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_010',
    'SKU': 'GR-PAN-010',
    'Title': 'Aged Himalayan Basmati Rice',
    'Stock': 50,
    'Price': 210.0,
    'SalePrice': 175.0,
    'IsFeatured': true,
    'CategoryId': 'cat_pantry',
    'Brand': {
      'Id': 'organicharvest',
      'Name': 'Organic Harvest',
      'Image':
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Extra-long aromatic basmati grains naturally aged 18 months for non-sticky fluffy pulao.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Weight',
        'Values': ['1kg', '5kg'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_rice_1kg',
        'SKU': 'GR-PAN-010-1KG',
        'Image':
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
        'Description': '1kg resealable pantry pouch',
        'Price': 210.0,
        'SalePrice': 175.0,
        'Stock': 25,
        'AttributeValues': {'Weight': '1kg'},
      },
      {
        'Id': 'v_rice_5kg',
        'SKU': 'GR-PAN-010-5KG',
        'Image':
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800&q=80&auto=format&fit=crop',
        'Description': '5kg family pantry pack',
        'Price': 920.0,
        'SalePrice': 780.0,
        'Stock': 25,
        'AttributeValues': {'Weight': '5kg'},
      },
    ],
  },
  {
    'id': 'prod_011',
    'SKU': 'GR-PAN-011',
    'Title': 'Cold-Pressed Extra Virgin Olive Oil',
    'Stock': 26,
    'Price': 680.0,
    'SalePrice': 549.0,
    'IsFeatured': true,
    'CategoryId': 'cat_pantry',
    'Brand': {
      'Id': 'organicharvest',
      'Name': 'Organic Harvest',
      'Image':
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'First cold-press olive oil rich in antioxidants and fruity notes for roasting and dressings.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Bottle',
        'Values': ['500ml', '1L'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_oil_500ml',
        'SKU': 'GR-PAN-011-500',
        'Image':
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
        'Description': '500ml UV-protected dark glass bottle',
        'Price': 680.0,
        'SalePrice': 549.0,
        'Stock': 14,
        'AttributeValues': {'Bottle': '500ml'},
      },
      {
        'Id': 'v_oil_1l',
        'SKU': 'GR-PAN-011-1L',
        'Image':
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=800&q=80&auto=format&fit=crop',
        'Description': '1 Litre chef bottle',
        'Price': 1290.0,
        'SalePrice': 1049.0,
        'Stock': 12,
        'AttributeValues': {'Bottle': '1L'},
      },
    ],
  },
  {
    'id': 'prod_012',
    'SKU': 'GR-BEV-012',
    'Title': 'Single-Origin Arabica Coffee Beans',
    'Stock': 30,
    'Price': 480.0,
    'SalePrice': 399.0,
    'IsFeatured': true,
    'CategoryId': 'cat_beverages',
    'Brand': {
      'Id': 'himalayanroast',
      'Name': 'Himalayan Roast',
      'Image':
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 2,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Medium-dark estate Chikmagalur Arabica roasted in small batches with dark cocoa & caramel notes.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_013',
    'SKU': 'GR-BEV-013',
    'Title': 'Kashmiri Saffron & Rose Green Tea',
    'Stock': 38,
    'Price': 320.0,
    'SalePrice': 259.0,
    'IsFeatured': false,
    'CategoryId': 'cat_beverages',
    'Brand': {
      'Id': 'himalayanroast',
      'Name': 'Himalayan Roast',
      'Image':
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 2,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Loose-leaf green tea blended with Kashmiri saffron strands, cardamom, and crushed almonds.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_014',
    'SKU': 'GR-SNK-014',
    'Title': 'California Roasted Sea-Salt Almonds',
    'Stock': 42,
    'Price': 390.0,
    'SalePrice': 329.0,
    'IsFeatured': false,
    'CategoryId': 'cat_snacks',
    'Brand': {
      'Id': 'nutricrunch',
      'Name': 'NutriCrunch',
      'Image':
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': false,
      'ProductsCount': 3,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Crunchy slow-roasted whole almonds lightly dusted with Himalayan pink salt.',
    'ProductType': 'variable',
    'ProductAttributes': [
      {
        'Name': 'Pack',
        'Values': ['250g', '500g'],
      },
    ],
    'ProductVariations': [
      {
        'Id': 'v_alm_250g',
        'SKU': 'GR-SNK-014-250',
        'Image':
            'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
        'Description': '250g snack pouch',
        'Price': 390.0,
        'SalePrice': 329.0,
        'Stock': 22,
        'AttributeValues': {'Pack': '250g'},
      },
      {
        'Id': 'v_alm_500g',
        'SKU': 'GR-SNK-014-500',
        'Image':
            'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=800&q=80&auto=format&fit=crop',
        'Description': '500g family jar',
        'Price': 740.0,
        'SalePrice': 619.0,
        'Stock': 20,
        'AttributeValues': {'Pack': '500g'},
      },
    ],
  },
  {
    'id': 'prod_015',
    'SKU': 'GR-SPC-015',
    'Title': 'Organic Turmeric & Malabar Pepper Combo',
    'Stock': 55,
    'Price': 260.0,
    'SalePrice': 215.0,
    'IsFeatured': false,
    'CategoryId': 'cat_spices',
    'Brand': {
      'Id': 'organicharvest',
      'Name': 'Organic Harvest',
      'Image':
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': true,
      'ProductsCount': 4,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'High-curcumin Lakadong turmeric paired with bold whole Tellicherry black peppercorns.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_016',
    'SKU': 'GR-HHD-016',
    'Title': 'Raw Wild Forest Acacia Honey (500g)',
    'Stock': 34,
    'Price': 420.0,
    'SalePrice': 349.0,
    'IsFeatured': false,
    'CategoryId': 'cat_snacks',
    'Brand': {
      'Id': 'nutricrunch',
      'Name': 'NutriCrunch',
      'Image':
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': false,
      'ProductsCount': 3,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Unfiltered, unheated Himalayan forest honey rich in natural pollen and enzymes.',
    'ProductType': 'single',
  },
  {
    'id': 'prod_017',
    'SKU': 'GR-HHD-017',
    'Title': 'Plant-Based Citrus Dish Wash Gel (750ml)',
    'Stock': 46,
    'Price': 195.0,
    'SalePrice': 159.0,
    'IsFeatured': false,
    'CategoryId': 'cat_household',
    'Brand': {
      'Id': 'purehome',
      'Name': 'PureHome Eco',
      'Image':
          'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=200&q=80&auto=format&fit=crop',
      'IsFeatured': false,
      'ProductsCount': 2,
    },
    'Thumbnail':
        'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80&auto=format&fit=crop',
    'Images': [
      'https://images.unsplash.com/photo-1585421514738-01798e348b17?w=800&q=80&auto=format&fit=crop',
    ],
    'Description':
        'Biodegradable grease-cutting kitchen cleanser infused with natural lemon essential oils.',
    'ProductType': 'single',
  },
];

const List<Map<String, dynamic>> mockCouponsJson = [
  {
    'id': 'cpn_fresh10',
    'code': 'FRESH10',
    'discountAmount': 50.0,
    'minAmount': 299.0,
    'isActive': true,
    'expiryDate': '2028-12-31T23:59:59.000Z',
  },
  {
    'id': 'cpn_grocery50',
    'code': 'GROCERY50',
    'discountAmount': 75.0,
    'minAmount': 499.0,
    'isActive': true,
    'expiryDate': '2028-12-31T23:59:59.000Z',
  },
  {
    'id': 'cpn_cartify100',
    'code': 'CARTIFY100',
    'discountAmount': 100.0,
    'minAmount': 799.0,
    'isActive': true,
    'expiryDate': '2028-12-31T23:59:59.000Z',
  },
  {
    'id': 'cpn_welcome150',
    'code': 'WELCOME150',
    'discountAmount': 150.0,
    'minAmount': 1200.0,
    'isActive': true,
    'expiryDate': '2028-12-31T23:59:59.000Z',
  },
];

const List<Map<String, dynamic>> mockOrdersJson = [
  {
    'id': 'CRT-2041',
    'userId': 'demo_user',
    'status': 'delivered',
    'totalAmount': 439.0,
    'orderDate': '2026-12-14T10:30:00.000Z',
    'deliveryDate': '2026-12-15T11:00:00.000Z',
    'paymentMethod': 'Google Pay',
    'address': {
      'id': 'addr_demo_1',
      'name': 'Home Kitchen',
      'phoneNumber': '+91 9876543210',
      'street': '42 Green Park Avenue',
      'postalCode': '110016',
      'city': 'New Delhi',
      'state': 'Delhi',
      'country': 'India',
      'selectedAddress': true,
    },
    'items': {
      'cartId': 'cart_2041',
      'items': [
        {
          'productId': 'prod_001',
          'variationId': 'v_app_1kg',
          'title': 'Organic Honeycrisp Apples',
          'image':
              'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
          'brandName': 'FarmToBucket Fresh',
          'price': 179.0,
          'quantity': 2,
          'selectedVariation': {'Pack Size': '1kg'},
        },
        {
          'productId': 'prod_005',
          'variationId': 'v_milk_1l',
          'title': 'A2 Gir Cow Fresh Farm Milk',
          'image':
              'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
          'brandName': 'Amul Gold',
          'price': 85.0,
          'quantity': 1,
          'selectedVariation': {'Volume': '1L'},
        },
      ],
    },
  },
];

const Map<String, dynamic> mockReviewsPayloadJson = {
  'averageRating': 4.8,
  'totalReviewsCount': 12611,
  'ratingBreakdown': {
    '5': 0.80,
    '4': 0.60,
    '3': 0.40,
    '2': 0.20,
    '1': 0.10,
  },
  'reviews': [
    {
      'id': 'rev_1',
      'userName': 'Ananya Sharma',
      'avatarUrl': TImage.userProfieImage1,
      'rating': 5.0,
      'dateLabel': '12 Dec, 2026',
      'comment':
          'Super fresh produce delivered in 15 minutes! Packaging was neat and chilled.',
      'storeReplyAuthor': 'OjiKart Fresh Team',
      'storeReplyDate': '12 Dec, 2026',
      'storeReplyText':
          'Thank you for shopping with OjiKart! We are glad your order arrived fresh.',
    },
    {
      'id': 'rev_2',
      'userName': 'Vikram Patel',
      'avatarUrl': TImage.userProfieImage2,
      'rating': 4.5,
      'dateLabel': '10 Dec, 2026',
      'comment':
          'Crisp quality and accurate weight. Love the instant delivery tracking.',
      'storeReplyAuthor': 'OjiKart Fresh Team',
      'storeReplyDate': '11 Dec, 2026',
      'storeReplyText':
          'Appreciate your feedback, Vikram! Always striving for farm-to-door excellence.',
    },
  ],
};

const List<Map<String, dynamic>> mockAddressesJson = [
  {
    'id': 'addr_demo_1',
    'name': 'Home Kitchen',
    'phoneNumber': '+91 9876543210',
    'street': '42 Green Park Avenue',
    'postalCode': '110016',
    'city': 'New Delhi',
    'state': 'Delhi',
    'country': 'India',
    'selectedAddress': true,
  },
];

const Map<String, dynamic> mockDefaultUserJson = {
  '_id': 'demo_user',
  'firstName': 'OjiKart',
  'lastName': 'Shopper',
  'username': 'ojikart_shopper',
  'email': 'shopper@ojikart.app',
  'phoneNumber': '+91 9876543210',
  'profilePicture': '',
};

