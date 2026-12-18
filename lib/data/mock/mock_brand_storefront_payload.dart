import 'package:cartify/data/mock/mock_category_catalog_payload.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/brand_model.dart';

const List<Map<String, dynamic>> mockBrandSortOptionsJson = [
  {
    'key': 'popular',
    'label': 'Most Popular',
    'subtitle': 'Customer favourites & fastest moving picks',
    'iconKey': 'star',
  },
  {
    'key': 'price_asc',
    'label': 'Price: Low → High',
    'subtitle': 'Most affordable packs first',
    'iconKey': 'arrow_up',
  },
  {
    'key': 'price_desc',
    'label': 'Price: High → Low',
    'subtitle': 'Bulk packs & gourmet hampers first',
    'iconKey': 'arrow_down',
  },
  {
    'key': 'discount_desc',
    'label': 'Biggest Discount',
    'subtitle': 'Highest % savings on MRP',
    'iconKey': 'percent',
  },
  {
    'key': 'rating_desc',
    'label': 'Top Rated',
    'subtitle': 'Highest verified customer ratings',
    'iconKey': 'verified',
  },
  {
    'key': 'unit_price_asc',
    'label': 'Unit Price: Low → High',
    'subtitle': 'Best value per 100 g / 100 ml',
    'iconKey': 'trending',
  },
];

const List<Map<String, dynamic>> mockBrandQuickChipsJson = [
  {'key': 'discount_15', 'label': '15%+ OFF', 'isHighlighted': false},
  {'key': 'organic', 'label': 'Organic', 'isHighlighted': false},
  {'key': 'under_99', 'label': 'Under ₹99', 'isHighlighted': false},
  {'key': 'pack_size', 'label': 'Family Packs', 'isHighlighted': false},
];

const List<Map<String, dynamic>> mockBrandDefaultLayoutSectionsJson = [
  {
    'sectionKey': 'hero_drop',
    'title': 'Morning Harvest Drop',
    'subtitle': 'Freshly curated flagship deal',
    'visible': true,
    'order': 1,
  },
  {
    'sectionKey': 'combo_deck',
    'title': 'Shop the Combo',
    'subtitle': 'Curated kits with instant extra savings',
    'visible': true,
    'order': 2,
  },
  {
    'sectionKey': 'deal_buckets',
    'title': 'Shop by Deal',
    'subtitle': 'Tap to filter instantly',
    'visible': true,
    'order': 3,
  },
  {
    'sectionKey': 'bestsellers_rail',
    'title': 'Top Rated Picks',
    'subtitle': 'Highest rated by local shoppers',
    'visible': true,
    'order': 4,
  },
  {
    'sectionKey': 'catalog_feed',
    'title': 'All Flagship Picks',
    'visible': true,
    'order': 5,
  },
  {
    'sectionKey': 'brand_story',
    'title': 'Brand Story & Freshness Promise',
    'visible': true,
    'order': 6,
  },
];

const Map<String, Map<String, dynamic>> mockBrandThemePresetsJson = {
  'farmtobucket': {
    'mood': 'fresh_editorial',
    'heroGradient': ['#0A4D2B', '#15803D'],
    'accentHex': '#0C831F',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#EDF8F0',
    'marqueeBgHex': '#115E34',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#0C831F',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.09,
    'tagline': 'Picked at dawn, delivered crisp in minutes',
    'etaMinutes': 12,
    'rating': 4.8,
    'totalRatingsCount': 12400,
    'originStory':
        'FarmToBucket Fresh partners directly with 140+ regenerative family farms within a 60 km radius so leafy greens, berries, and hydroponic veggies reach your kitchen within 24 hours of harvest.',
  },
  'amulgold': {
    'mood': 'heritage_dairy',
    'heroGradient': ['#1D4ED8', '#2563EB'],
    'accentHex': '#1D4ED8',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#EFF6FF',
    'marqueeBgHex': '#1E40AF',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#1D4ED8',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.08,
    'tagline': 'Chilled A2 dairy & cultured ghee from dawn collections',
    'etaMinutes': 11,
    'rating': 4.9,
    'totalRatingsCount': 24800,
    'originStory':
        'Cold-chain monitored at 4°C from morning village collection centers straight to OjiKart dark-store chillers for pure, preservative-free dairy freshness.',
  },
  'lays': {
    'mood': 'bold_snack_pop',
    'heroGradient': ['#B45309', '#D97706'],
    'accentHex': '#D97706',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#FFFBEB',
    'marqueeBgHex': '#92400E',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#D97706',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.09,
    'tagline': 'Signature ridge-cut crunches & bold party packs',
    'etaMinutes': 11,
    'rating': 4.8,
    'totalRatingsCount': 28910,
    'originStory':
        'Crafted from select chip-grade potatoes and nitrogen-flushed multi-layer foil pouches so every slice stays crisp from batch to bowl.',
  },
  'bakerstreet': {
    'mood': 'artisan_bakery',
    'heroGradient': ['#7C2D12', '#C2410C'],
    'accentHex': '#C2410C',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#FFF7ED',
    'marqueeBgHex': '#9A3412',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#C2410C',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.08,
    'tagline': '24-hour fermented stone-baked loaves & cultured butter bakes',
    'etaMinutes': 14,
    'rating': 4.7,
    'totalRatingsCount': 9400,
    'originStory':
        'Baked in small stone-deck oven batches every morning using organic stone-milled flour and zero artificial dough conditioners.',
  },
  'organicharvest': {
    'mood': 'pantry_harvest',
    'heroGradient': ['#365314', '#4D7C0F'],
    'accentHex': '#4D7C0F',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#F7FEE7',
    'marqueeBgHex': '#3F6212',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#4D7C0F',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.08,
    'tagline': 'Single-origin cold-pressed oils & aged heirloom grains',
    'etaMinutes': 15,
    'rating': 4.8,
    'totalRatingsCount': 15300,
    'originStory':
        'Lab-tested residue-free pantry staples stone-milled and cold-pressed under strict temperature controls to preserve natural micronutrients.',
  },
  'purehome': {
    'mood': 'clean_botanical',
    'heroGradient': ['#0F766E', '#0D9488'],
    'accentHex': '#0D9488',
    'onAccentHex': '#FFFFFF',
    'tintSurfaceHex': '#F0FDFA',
    'marqueeBgHex': '#115E59',
    'marqueeTextHex': '#FFFFFF',
    'badgeBgHex': '#0D9488',
    'badgeTextHex': '#FFFFFF',
    'imageStyle': 'photo',
    'patternOpacity': 0.08,
    'tagline': 'Plant-powered botanical home & dish care gentle on hands',
    'etaMinutes': 14,
    'rating': 4.8,
    'totalRatingsCount': 6840,
    'originStory':
        'Formulated with biodegradable citrus enzymes and essential oils — zero phosphates, chlorine, or harsh synthetic residue.',
  },
};

String _normalizeBrandKey(String rawId, String rawName) {
  final lowerId = rawId.toLowerCase().replaceAll('brand_', '').trim();
  final lowerName = rawName.toLowerCase().trim();
  if (lowerId.contains('farmtobucket') || lowerName.contains('farmtobucket')) {
    return 'farmtobucket';
  }
  if (lowerId.contains('amul') || lowerName.contains('amul')) {
    return 'amulgold';
  }
  if (lowerId.contains('lay') || lowerName.contains('lay')) {
    return 'lays';
  }
  if (lowerId.contains('baker') || lowerName.contains('baker')) {
    return 'bakerstreet';
  }
  if (lowerId.contains('organic') || lowerName.contains('organic')) {
    return 'organicharvest';
  }
  if (lowerId.contains('purehome') || lowerName.contains('purehome')) {
    return 'purehome';
  }
  return lowerId.isNotEmpty ? lowerId : 'farmtobucket';
}

/// Strictly brand-isolated catalog builder ensuring EVERY product returned
/// for a brand carries `brandId == activeBrandId`.
List<Map<String, dynamic>> buildMockBrandCatalogCardsJson({
  required String brandId,
  required String brandName,
  String brandLogo = '',
}) {
  final key = _normalizeBrandKey(brandId, brandName);
  final effectiveBrandId = brandId.isNotEmpty ? brandId : key;
  final effectiveName = brandName.isNotEmpty ? brandName : 'FarmToBucket Fresh';

  final matchedRaw = <Map<String, dynamic>>[];

  // 1. Pull matching items from storefront mockProductsJson
  for (final raw in mockProductsJson) {
    final b = raw['Brand'] as Map? ?? const {};
    final bId = (b['Id'] ?? '').toString();
    final bName = (b['Name'] ?? '').toString();
    if (_normalizeBrandKey(bId, bName) == key) {
      matchedRaw.add(Map<String, dynamic>.from(raw));
    }
  }

  // 2. Pull matching items from mockCategoryProductsJson
  for (final list in mockCategoryProductsJson.values) {
    for (final item in list) {
      final bName = (item['brandName'] ?? '').toString();
      if (_normalizeBrandKey(bName, bName) == key) {
        final imgs = (item['images'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        matchedRaw.add({
          'id': item['id'],
          'SKU': 'SKU-${item['id']}'.toUpperCase(),
          'Title': item['title'],
          'Stock': 25,
          'Price': item['mrp'],
          'SalePrice': item['offerPrice'],
          'IsFeatured': true,
          'CategoryId': item['categoryId'],
          'Brand': {
            'Id': effectiveBrandId,
            'Name': effectiveName,
            'Image': brandLogo,
            'IsFeatured': true,
          },
          'Thumbnail': imgs.isNotEmpty ? imgs.first : '',
          'Images': imgs,
          'Description': '${item['title']} (${item['weightLabel']})',
          'ProductType':
              (item['variants'] as List?)?.isNotEmpty == true ? 'variable' : 'single',
          'unitLabel': item['weightLabel'] ?? '1 Pack',
          'unitComparisonLabel': item['unitPriceLabel'] ?? '',
          'rating': item['rating'] ?? 4.8,
        });
      }
    }
  }

  // 3. Brand-specific signature supplemental picks so every brand flagship
  //    has rich aisles, combos, under-₹99 picks & pagination depth (> 10 SKUs).
  final supplements = _brandSupplementalProducts(
    key: key,
    effectiveBrandId: effectiveBrandId,
    effectiveName: effectiveName,
    brandLogo: brandLogo,
  );

  final combined = <Map<String, dynamic>>[
    ...matchedRaw,
    ...supplements,
  ];

  // Normalize every item into BrandProductCardModel JSON with strict brandId match
  return [
    for (var i = 0; i < combined.length; i++)
      _normalizeBrandCardJson(
        combined[i],
        index: i,
        effectiveBrandId: effectiveBrandId,
        effectiveName: effectiveName,
        brandLogo: brandLogo,
        key: key,
      ),
  ];
}

Map<String, dynamic> _normalizeBrandCardJson(
  Map<String, dynamic> raw, {
  required int index,
  required String effectiveBrandId,
  required String effectiveName,
  required String brandLogo,
  required String key,
}) {
  final copy = Map<String, dynamic>.from(raw);
  copy['Brand'] = {
    'Id': effectiveBrandId,
    'Name': effectiveName,
    'Image': brandLogo,
    'IsFeatured': true,
  };

  final rawTitle = (copy['Title'] ?? '').toString();
  // Clean pack sizes out of title if parenthesized, displaying them in unitLabel
  final parenMatch = RegExp(r'\s*\(([^)]+)\)\s*$').firstMatch(rawTitle);
  final cleanTitle = parenMatch != null
      ? rawTitle.replaceFirst(parenMatch.group(0)!, '').trim()
      : rawTitle;
  final extractedUnit = parenMatch?.group(1)?.trim() ?? '';
  final unitLabel = (copy['unitLabel']?.toString().isNotEmpty == true)
      ? copy['unitLabel'].toString()
      : (extractedUnit.isNotEmpty
          ? extractedUnit
          : (raw['ProductVariations'] is List &&
                  (raw['ProductVariations'] as List).isNotEmpty
              ? (((raw['ProductVariations'] as List).first as Map)['AttributeValues']
                          as Map?)
                      ?.values
                      .firstOrNull
                      ?.toString() ??
                  '500 g'
              : '500 g'));

  final mrp = double.tryParse('${copy['Price'] ?? 100}') ?? 100.0;
  final sell = double.tryParse('${copy['SalePrice'] ?? mrp}') ?? mrp;
  final unitComparison = (copy['unitComparisonLabel']?.toString().isNotEmpty == true)
      ? copy['unitComparisonLabel'].toString()
      : '₹${(sell / 2.5).toStringAsFixed(1)} / 100 g';

  copy['Title'] = cleanTitle;

  final aisles = (copy['aisleIds'] as List<dynamic>? ?? const [])
      .map((e) => e.toString())
      .toList();
  if (aisles.isEmpty) {
    aisles.addAll(_inferAisles(key: key, title: cleanTitle, index: index));
  } else if (!aisles.contains('all')) {
    aisles.insert(0, 'all');
  }

  return {
    'product': copy,
    'brandId': effectiveBrandId,
    'unitLabel': unitLabel,
    'unitComparisonLabel': unitComparison,
    'rating': double.tryParse('${copy['rating'] ?? (4.9 - (index % 3) * 0.1)}') ??
        4.8,
    'microTag': (copy['microTag'] ??
            (index == 0
                ? 'Bestseller'
                : cleanTitle.toLowerCase().contains('organic')
                    ? 'Organic'
                    : 'Farm Fresh'))
        .toString(),
    'dietType': copy['dietType'] ?? 'veg',
    'aisleIds': aisles,
    'bullets': (copy['bullets'] as List<dynamic>? ??
            [
              'Triple-checked batch quality & seal',
              'Express cold-chain dispatch from dark store',
            ])
        .map((e) => e.toString())
        .toList(),
    'nutritionPills': (copy['nutritionPills'] as List<dynamic>? ??
            ['Fresh Batch', 'Zero Preservatives'])
        .map((e) => e.toString())
        .toList(),
  };
}

List<String> _inferAisles({
  required String key,
  required String title,
  required int index,
}) {
  final t = title.toLowerCase();
  if (key == 'farmtobucket') {
    if (t.contains('spinach') ||
        t.contains('kale') ||
        t.contains('mint') ||
        t.contains('lettuce')) {
      return const ['all', 'leafy_greens'];
    }
    if (t.contains('berr') || t.contains('straw') || t.contains('blue')) {
      return const ['all', 'berries'];
    }
    if (t.contains('avocado') ||
        t.contains('apple') ||
        t.contains('dragon') ||
        t.contains('tomato')) {
      return const ['all', 'exotic_fruits'];
    }
    return index.isEven
        ? const ['all', 'leafy_greens']
        : const ['all', 'exotic_fruits'];
  }
  if (key == 'amulgold') {
    if (t.contains('milk') || t.contains('buttermilk')) {
      return const ['all', 'fresh_milk'];
    }
    if (t.contains('ghee') || t.contains('butter')) {
      return const ['all', 'ghee_butter'];
    }
    return const ['all', 'eggs_paneer'];
  }
  return index % 2 == 0
      ? const ['all', 'signatures']
      : const ['all', 'value_packs'];
}

List<Map<String, dynamic>> _brandSupplementalProducts({
  required String key,
  required String effectiveBrandId,
  required String effectiveName,
  required String brandLogo,
}) {
  if (key == 'farmtobucket') {
    return [
      {
        'id': 'ftb_hydro_romaine',
        'SKU': 'FTB-GRN-101',
        'Title': 'Hydroponic Crunch Romaine Lettuce',
        'Stock': 28,
        'Price': 110.0,
        'SalePrice': 89.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Crisp pesticide-free hydroponic leaves harvested chilled.',
        'ProductType': 'single',
        'unitLabel': '200 g',
        'unitComparisonLabel': '₹44.5 / 100 g',
        'aisleIds': ['all', 'leafy_greens'],
        'microTag': 'Hydroponic',
        'nutritionPills': ['Zero Soil', 'Ready to Eat'],
      },
      {
        'id': 'ftb_blueberries',
        'SKU': 'FTB-BER-102',
        'Title': 'Antioxidant Mountain Blueberries',
        'Stock': 19,
        'Price': 260.0,
        'SalePrice': 209.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Plump sweet mountain blueberries packed in breathable punnet.',
        'ProductType': 'single',
        'unitLabel': '125 g',
        'unitComparisonLabel': '₹167.2 / 100 g',
        'aisleIds': ['all', 'berries'],
        'microTag': 'Morning Drop',
        'nutritionPills': ['High Antioxidant', 'Sweet Burst'],
      },
      {
        'id': 'ftb_strawberries',
        'SKU': 'FTB-BER-103',
        'Title': 'Mahabaleshwar Sweet Strawberries',
        'Stock': 22,
        'Price': 145.0,
        'SalePrice': 115.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Juicy ruby-red Mahabaleshwar strawberries picked at peak ripeness.',
        'ProductType': 'single',
        'unitLabel': '200 g',
        'unitComparisonLabel': '₹57.5 / 100 g',
        'aisleIds': ['all', 'berries'],
        'microTag': 'Farm Fresh',
        'nutritionPills': ['Vitamin C Rich', 'Handpicked'],
      },
      {
        'id': 'ftb_organic_coriander',
        'SKU': 'FTB-GRN-104',
        'Title': 'Organic Fresh Mint & Coriander Duo',
        'Stock': 55,
        'Price': 45.0,
        'SalePrice': 34.0,
        'IsFeatured': false,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Aromatic organic herb duo bundled fresh each dawn.',
        'ProductType': 'single',
        'unitLabel': '100 g',
        'unitComparisonLabel': '₹34.0 / 100 g',
        'aisleIds': ['all', 'leafy_greens'],
        'microTag': 'Organic',
        'nutritionPills': ['Under ₹99', 'Dawn Harvest'],
      },
      {
        'id': 'ftb_kale_pack',
        'SKU': 'FTB-GRN-105',
        'Title': 'Curly Tuscan Kale Salad Cut',
        'Stock': 30,
        'Price': 95.0,
        'SalePrice': 75.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1524179091875-bf99a9a6af57?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1524179091875-bf99a9a6af57?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Stemmed superfood kale leaves ready for salads & chips.',
        'ProductType': 'single',
        'unitLabel': '200 g',
        'unitComparisonLabel': '₹37.5 / 100 g',
        'aisleIds': ['all', 'leafy_greens'],
        'microTag': 'Organic',
        'nutritionPills': ['Iron Rich', 'Triple Washed'],
      },
      {
        'id': 'ftb_family_fruit_box',
        'SKU': 'FTB-BOX-106',
        'Title': 'FarmToBucket Morning Harvest Box',
        'Stock': 14,
        'Price': 299.0,
        'SalePrice': 239.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Curated 1.5 kg seasonal orchard crate of apples, citrus & greens.',
        'ProductType': 'variable',
        'ProductAttributes': [
          {
            'Name': 'Crate Size',
            'Values': ['1.5 kg', '3 kg'],
          },
        ],
        'ProductVariations': [
          {
            'Id': 'ftb_box_15',
            'SKU': 'FTB-BOX-15',
            'Image':
                'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80&auto=format&fit=crop',
            'Description': '1.5 kg Morning Harvest Crate',
            'Price': 299.0,
            'SalePrice': 239.0,
            'Stock': 10,
            'AttributeValues': {'Crate Size': '1.5 kg'},
          },
          {
            'Id': 'ftb_box_30',
            'SKU': 'FTB-BOX-30',
            'Image':
                'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=800&q=80&auto=format&fit=crop',
            'Description': '3 kg Family Harvest Crate',
            'Price': 570.0,
            'SalePrice': 449.0,
            'Stock': 6,
            'AttributeValues': {'Crate Size': '3 kg'},
          },
        ],
        'unitLabel': '1.5 kg',
        'unitComparisonLabel': '₹15.9 / 100 g',
        'aisleIds': ['all', 'exotic_fruits', 'combos'],
        'microTag': '20% OFF Drop',
        'nutritionPills': ['Save ₹60', 'Family Pack'],
      },
      {
        'id': 'ftb_dragon_fruit',
        'SKU': 'FTB-EXO-107',
        'Title': 'Pink Flesh Pitaya Dragon Fruit',
        'Stock': 24,
        'Price': 140.0,
        'SalePrice': 109.0,
        'IsFeatured': false,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1527325678964-54921661f888?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1527325678964-54921661f888?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Vibrant magenta pitaya rich in fiber and refreshing sweetness.',
        'ProductType': 'single',
        'unitLabel': '1 pc (350 g)',
        'unitComparisonLabel': '₹31.1 / 100 g',
        'aisleIds': ['all', 'exotic_fruits'],
        'microTag': 'Exotic Pick',
        'nutritionPills': ['Low Calorie', 'Chilled'],
      },
      {
        'id': 'ftb_pomegranate_arils',
        'SKU': 'FTB-EXO-108',
        'Title': 'Ready-to-Eat Ruby Pomegranate Arils',
        'Stock': 31,
        'Price': 115.0,
        'SalePrice': 89.0,
        'IsFeatured': true,
        'CategoryId': 'cat_fruits_veg',
        'Thumbnail':
            'https://images.unsplash.com/photo-1541344999736-83eca272f6fc?w=800&q=80&auto=format&fit=crop',
        'Images': [
          'https://images.unsplash.com/photo-1541344999736-83eca272f6fc?w=800&q=80&auto=format&fit=crop',
        ],
        'Description': 'Freshly shelled sweet Bhagwa pomegranate jewels in sealed cup.',
        'ProductType': 'single',
        'unitLabel': '200 g',
        'unitComparisonLabel': '₹44.5 / 100 g',
        'aisleIds': ['all', 'exotic_fruits'],
        'microTag': 'Ready Cup',
        'nutritionPills': ['Under ₹99', 'Zero Mess'],
      },
    ];
  }

  return [
    {
      'id': '${key}_sig_1',
      'SKU': '${key.toUpperCase()}-101',
      'Title': '$effectiveName Signature Value Pack',
      'Stock': 24,
      'Price': 140.0,
      'SalePrice': 109.0,
      'IsFeatured': true,
      'CategoryId': 'cat_pantry',
      'Thumbnail':
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80&auto=format&fit=crop',
      'Images': [
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80&auto=format&fit=crop',
      ],
      'Description': 'Handpicked flagship pack curated by $effectiveName.',
      'ProductType': 'single',
      'unitLabel': '500 g',
      'unitComparisonLabel': '₹21.8 / 100 g',
      'aisleIds': ['all', 'signatures', 'value_packs'],
      'microTag': '22% OFF',
      'nutritionPills': ['Best Value', 'Fresh Batch'],
    },
    {
      'id': '${key}_sig_2',
      'SKU': '${key.toUpperCase()}-102',
      'Title': '$effectiveName Everyday Mini Pack',
      'Stock': 40,
      'Price': 99.0,
      'SalePrice': 79.0,
      'IsFeatured': false,
      'CategoryId': 'cat_pantry',
      'Thumbnail':
          'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=800&q=80&auto=format&fit=crop',
      'Images': [
        'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=800&q=80&auto=format&fit=crop',
      ],
      'Description': 'Compact daily-use pack by $effectiveName.',
      'ProductType': 'single',
      'unitLabel': '250 g',
      'unitComparisonLabel': '₹31.6 / 100 g',
      'aisleIds': ['all', 'signatures'],
      'microTag': 'Under ₹99',
      'nutritionPills': ['Under ₹99', 'Daily Pick'],
    },
  ];
}

Map<String, dynamic> buildMockBrandStorefrontJson({
  required String brandId,
  BrandModel? seedBrand,
}) {
  final seedName = (seedBrand?.name ?? '').trim().isNotEmpty
      ? seedBrand!.name
      : 'FarmToBucket Fresh';
  final key = _normalizeBrandKey(brandId, seedName);
  final preset = mockBrandThemePresetsJson[key] ??
      mockBrandThemePresetsJson['farmtobucket']!;

  final catalogCards = buildMockBrandCatalogCardsJson(
    brandId: brandId.isNotEmpty ? brandId : key,
    brandName: seedName,
    brandLogo: seedBrand?.image ?? '',
  );

  final effectiveBrandId = brandId.isNotEmpty ? brandId : key;
  final brandLogo = (seedBrand?.image ?? '').isNotEmpty
      ? seedBrand!.image
      : (mockBrandsJson.firstWhere(
              (b) => _normalizeBrandKey(
                    (b['Id'] ?? '').toString(),
                    (b['Name'] ?? '').toString(),
                  ) ==
                  key,
              orElse: () => mockBrandsJson.first,
            )['Image'] ??
            '')
          .toString();

  final heroCluster = catalogCards.isNotEmpty
      ? ((catalogCards.first['product'] as Map)['Thumbnail'] ?? '').toString()
      : brandLogo;

  final aisles = _buildAislesJson(key, catalogCards);
  final heroDropJson = _buildHeroDropJson(key, catalogCards);
  final combosJson = _buildCombosJson(key, catalogCards, effectiveBrandId);

  return {
    'profile': {
      'id': effectiveBrandId,
      'name': seedName,
      'logoUrl': brandLogo,
      'heroClusterImageUrl': heroCluster,
      'isVerified': true,
      'tagline': preset['tagline'],
      'rating': preset['rating'],
      'totalRatingsCount': preset['totalRatingsCount'],
      'totalPicksCount': catalogCards.length,
      'etaMinutes': preset['etaMinutes'],
      'supportsFollow': true,
      'isFollowing': false,
      'originStory': preset['originStory'],
      'trustBadges': [
        {
          'iconKey': 'eco',
          'title': '24h Sourcing',
          'subtitle': 'Direct farm dispatch',
        },
        {
          'iconKey': 'verified',
          'title': 'Triple-Checked',
          'subtitle': 'Cold-chain inspected',
        },
        {
          'iconKey': 'local_offer',
          'title': 'Easy Returns',
          'subtitle': 'Instant doorstep credit',
        },
      ],
    },
    'theme': preset,
    'marqueeItems': [
      {
        'id': 'm1',
        'text': '✦ Harvested & packed within 24 hrs',
        'targetSectionKey': 'brand_story',
      },
      {
        'id': 'm2',
        'text': '✦ Extra savings on curated Combos',
        'targetSectionKey': 'combo_deck',
      },
      {
        'id': 'm3',
        'text': '✦ Free express delivery above ₹199',
        'targetSectionKey': 'hero_drop',
      },
      {
        'id': 'm4',
        'text': '✦ Triple-checked freshness guarantee',
        'targetSectionKey': 'catalog_feed',
      },
    ],
    'aisles': aisles,
    'quickChips': mockBrandQuickChipsJson,
    'sortOptions': mockBrandSortOptionsJson,
    'filtersMetadata': {
      'quantities': [
        for (final unit in catalogCards
            .map((c) => (c['unitLabel'] ?? '').toString())
            .where((u) => u.isNotEmpty)
            .toSet())
          {'value': unit, 'label': unit, 'count': 1},
      ],
      'priceRanges': mockPriceRangesJson,
      'pricePer100gRanges': mockPricePer100gRangesJson,
      'types': [
        {'value': 'single', 'label': 'Single Pack', 'count': 1},
        {'value': 'variable', 'label': 'Multi-Pack', 'count': 1},
      ],
    },
    'heroDrop': heroDropJson,
    'combos': combosJson,
    'dealBuckets': [
      {
        'key': 'under_99',
        'label': 'Under ₹99',
        'subLabel': 'Daily essentials',
        'accentHex': '#0C831F',
        'iconKey': 'local_offer',
      },
      {
        'key': 'discount_19',
        'label': '19%+ OFF',
        'subLabel': 'Steep markdowns',
        'accentHex': '#D97706',
        'iconKey': 'percent',
      },
      {
        'key': 'pack_size',
        'label': 'Family Packs',
        'subLabel': 'Bigger value sizes',
        'accentHex': '#2563EB',
        'iconKey': 'inventory',
      },
      {
        'key': 'bestsellers',
        'label': 'Bestsellers',
        'subLabel': '4.8★ & above',
        'accentHex': '#7C3AED',
        'iconKey': 'star',
      },
    ],
    'topRated': catalogCards.take(6).toList(),
    'layoutSections': mockBrandDefaultLayoutSectionsJson,
    'uiLabels': {
      'searchHint': 'Search in $seedName...',
      'filtersLabel': 'Filters',
      'sortLabel': 'Sort',
      'followLabel': 'Follow',
      'followingLabel': 'Following ✓',
      'shareBrandLabel': 'Share Brand',
      'copiedToastSuffix': 'link copied',
      'viewCartLabel': 'View Cart',
      'addCtaLabel': 'ADD',
      'optionsSuffix': 'options',
      'picksSuffix': 'Picks',
      'minsSuffix': 'mins',
      'itemsSuffix': 'items',
      'savePrefix': 'Save ',
      'clearFiltersLabel': 'Clear filters',
      'viewAllPicksLabel': 'View all $seedName picks',
      'emptyTitle': 'No picks match your filters',
      'emptySubtitle': 'Clear active filters or jump back to all $seedName picks.',
      'retryLabel': 'Retry',
      'offSuffix': '% OFF',
      'selectVariantTitle': 'Choose Pack Size',
      'storyTitle': 'Brand Story & Freshness Promise',
      'ratingsSuffix': 'ratings',
    },
  };
}

List<Map<String, dynamic>> _buildAislesJson(
  String key,
  List<Map<String, dynamic>> cards,
) {
  String thumbFor(String aisleId) {
    for (final c in cards) {
      final ids = (c['aisleIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList();
      if (aisleId == 'all' || ids.contains(aisleId)) {
        final t = ((c['product'] as Map)['Thumbnail'] ?? '').toString();
        if (t.isNotEmpty) return t;
      }
    }
    return cards.isNotEmpty
        ? ((cards.first['product'] as Map)['Thumbnail'] ?? '').toString()
        : '';
  }

  int countFor(String aisleId) {
    if (aisleId == 'all') return cards.length;
    return cards.where((c) {
      final ids = (c['aisleIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList();
      return ids.contains(aisleId);
    }).length;
  }

  if (key == 'farmtobucket') {
    return [
      {
        'id': 'all',
        'label': 'All',
        'thumbnailUrl': thumbFor('all'),
        'itemCount': countFor('all'),
      },
      {
        'id': 'leafy_greens',
        'label': 'Leafy Greens',
        'thumbnailUrl': thumbFor('leafy_greens'),
        'itemCount': countFor('leafy_greens'),
      },
      {
        'id': 'exotic_fruits',
        'label': 'Exotic Fruits',
        'thumbnailUrl': thumbFor('exotic_fruits'),
        'itemCount': countFor('exotic_fruits'),
      },
      {
        'id': 'berries',
        'label': 'Berries',
        'thumbnailUrl': thumbFor('berries'),
        'itemCount': countFor('berries'),
      },
      {
        'id': 'combos',
        'label': 'Combos',
        'thumbnailUrl': thumbFor('combos'),
        'itemCount': countFor('combos'),
      },
    ];
  }

  if (key == 'amulgold') {
    return [
      {
        'id': 'all',
        'label': 'All',
        'thumbnailUrl': thumbFor('all'),
        'itemCount': countFor('all'),
      },
      {
        'id': 'fresh_milk',
        'label': 'Fresh Milk',
        'thumbnailUrl': thumbFor('fresh_milk'),
        'itemCount': countFor('fresh_milk'),
      },
      {
        'id': 'ghee_butter',
        'label': 'Ghee & Butter',
        'thumbnailUrl': thumbFor('ghee_butter'),
        'itemCount': countFor('ghee_butter'),
      },
      {
        'id': 'eggs_paneer',
        'label': 'Eggs & Dairy',
        'thumbnailUrl': thumbFor('eggs_paneer'),
        'itemCount': countFor('eggs_paneer'),
      },
    ];
  }

  return [
    {
      'id': 'all',
      'label': 'All',
      'thumbnailUrl': thumbFor('all'),
      'itemCount': countFor('all'),
    },
    {
      'id': 'signatures',
      'label': 'Signatures',
      'thumbnailUrl': thumbFor('signatures'),
      'itemCount': countFor('signatures'),
    },
    {
      'id': 'value_packs',
      'label': 'Value Packs',
      'thumbnailUrl': thumbFor('value_packs'),
      'itemCount': countFor('value_packs'),
    },
  ];
}

Map<String, dynamic>? _buildHeroDropJson(
  String key,
  List<Map<String, dynamic>> cards,
) {
  if (cards.isEmpty) return null;
  final spotlight = cards.firstWhere(
    (c) => ((c['product'] as Map)['id'] ?? '').toString().contains('box'),
    orElse: () => cards.first,
  );
  final p = spotlight['product'] as Map;
  final mrp = double.tryParse('${p['Price'] ?? 120}') ?? 120.0;
  final sell = double.tryParse('${p['SalePrice'] ?? mrp}') ?? mrp;
  final save = (mrp - sell).clamp(0, 999).round();

  return {
    'id': 'hero_drop_$key',
    'title': p['Title'] ?? 'Signature Brand Drop',
    'subtitle': p['Description'] ?? 'Curated fresh batch pick',
    'badgeText': save > 0 ? 'Save ₹$save Today' : 'FLAGSHIP DROP',
    'product': spotlight,
    'endsAt': DateTime.now()
        .add(const Duration(hours: 3, minutes: 42))
        .toIso8601String(),
    'tags': (spotlight['nutritionPills'] as List<dynamic>? ?? const [])
        .take(2)
        .toList(),
  };
}

List<Map<String, dynamic>> _buildCombosJson(
  String key,
  List<Map<String, dynamic>> cards,
  String effectiveBrandId,
) {
  if (cards.length < 2) return const [];
  final firstSet = cards.take(3).map((c) => c['product'] as Map).toList();
  double sumSell(List<Map> items) => items.fold(
        0.0,
        (s, e) =>
            s +
            ((double.tryParse('${e['SalePrice'] ?? e['Price'] ?? 0}') ?? 0.0)),
      );
  double sumMrp(List<Map> items) => items.fold(
        0.0,
        (s, e) => s + (double.tryParse('${e['Price'] ?? 0}') ?? 0.0),
      );

  final combo1Orig = sumMrp(firstSet);
  final combo1Price = (sumSell(firstSet) * 0.92).roundToDouble();

  final combos = <Map<String, dynamic>>[
    {
      'comboId': 'combo_${effectiveBrandId}_1',
      'title': key == 'farmtobucket'
          ? 'Crisp Salad Bowl Kit'
          : 'Everyday Essentials Trio',
      'subtitle': firstSet
          .map((e) => (e['Title'] ?? '').toString().split(' ').take(2).join(' '))
          .join(' + '),
      'items': firstSet,
      'comboPrice': combo1Price,
      'originalTotal': combo1Orig > combo1Price ? combo1Orig : combo1Price + 35,
      'ctaLabel': 'Add All ${firstSet.length}',
    },
  ];

  if (cards.length >= 5) {
    final secondSet =
        cards.skip(2).take(2).map((c) => c['product'] as Map).toList();
    final c2Orig = sumMrp(secondSet);
    final c2Price = (sumSell(secondSet) * 0.9).roundToDouble();
    combos.add({
      'comboId': 'combo_${effectiveBrandId}_2',
      'title': key == 'farmtobucket'
          ? 'Morning Detox Duo'
          : 'Quick Saver Duo',
      'subtitle': secondSet
          .map((e) => (e['Title'] ?? '').toString().split(' ').take(2).join(' '))
          .join(' + '),
      'items': secondSet,
      'comboPrice': c2Price,
      'originalTotal': c2Orig > c2Price ? c2Orig : c2Price + 25,
      'ctaLabel': 'Add All ${secondSet.length}',
    });
  }

  return combos;
}
