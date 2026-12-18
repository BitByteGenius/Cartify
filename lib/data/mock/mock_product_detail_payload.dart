import 'package:cartify/data/mock/mock_category_catalog_payload.dart';
import 'package:cartify/features/shop/models/product_model.dart';

/// Server-driven PDP UI labels & microcopy (zero hardcoded copy in widgets).
const Map<String, dynamic> mockPdpUiLabelsJson = {
  'offSuffix': '% OFF',
  'mrpPrefix': 'MRP ',
  'savePrefix': 'Save ',
  'priorLowPrefix': '30-day prior low: ',
  'inclusiveTaxesLabel': 'Inclusive of all taxes',
  'ratingsSuffix': 'ratings',
  'inCartSuffix': 'in cart',
  'notifyMeLabel': 'Notify Me',
  'notifiedLabel': 'Alert Set ✓',
  'outOfStockLabel': 'Out of Stock',
  'seeSimilarLabel': 'See Similar',
  'addToCartLabel': 'Add to Cart',
  'viewCartLabel': 'View Cart',
  'addCtaLabel': 'ADD',
  'highlightsTitle': 'Key Highlights',
  'per100Header': 'Per 100 g',
  'perServeHeader': 'Per Serve',
  'rdaHeader': '% RDA',
  'servingLabel': 'Serving Size',
  'containsLabel': 'Contains: ',
  'mayContainLabel': 'May contain: ',
  'writeReviewLabel': 'Write a Review',
  'submitReviewLabel': 'Submit Review',
  'rateProductLabel': 'Tap to rate this product',
  'reviewHintLabel': 'Share freshness, taste, packaging or portion quality...',
  'addPhotoLabel': 'Add Photo',
  'verifiedBuyerLabel': 'Verified Buyer',
  'boughtPrefix': 'Bought ',
  'helpfulLabel': 'Helpful',
  'noReviewsYetLabel': 'No reviews match this filter yet.',
  'noReviewsInviteLabel': 'Be the first to review freshness & packaging!',
  'exploreBrandPrefix': 'Explore more from ',
  'copyLabel': 'Copy',
  'copiedToastSuffix': 'copied to clipboard',
  'shareTooltip': 'Share product',
  'wishlistTooltip': 'Save to wishlist',
  'fssaiLicenseLabel': 'FSSAI Lic. No.',
  'manufacturerLabel': 'Manufacturer',
  'marketerLabel': 'Marketed By',
  'importerLabel': 'Importer',
  'originLabel': 'Country of Origin',
  'packedDateLabel': 'Mfg / Packed Date',
  'expiryDateLabel': 'Best Before / Use By',
  'shelfLifeLabel': 'Shelf Life',
  'batchCodeLabel': 'Batch Code',
  'netQtyLabel': 'Net Quantity',
  'consumerCareLabel': 'Consumer Care',
  'usageInstructionsLabel': 'Instructions for Use',
  'unitModeLabels': {
    'weight': 'By Weight',
    'volume': 'By Volume',
    'piece': 'By Piece',
    'pack': 'Value Packs',
    'bunch': 'By Bunch',
    'combo': 'Combos',
  },
};

const List<Map<String, dynamic>> mockPdpDefaultLayoutSectionsJson = [
  {'sectionKey': 'hero_gallery', 'visible': true, 'order': 1},
  {'sectionKey': 'core_buy_box', 'visible': true, 'order': 2},
  {'sectionKey': 'variant_selector', 'title': 'Select Pack / Unit', 'visible': true, 'order': 3},
  {'sectionKey': 'offers_trust', 'title': 'Available Offers', 'visible': true, 'order': 4},
  {'sectionKey': 'product_info_hub', 'title': 'Product Details', 'visible': true, 'order': 5},
  {
    'sectionKey': 'top_in_category',
    'title': 'Top Products in This Category',
    'ctaLabel': 'See All',
    'visible': true,
    'order': 6,
  },
  {
    'sectionKey': 'people_also_bought',
    'title': 'People Also Bought',
    'subtitle': 'Frequently paired together in express baskets',
    'ctaLabel': 'See All',
    'visible': true,
    'order': 7,
  },
  {
    'sectionKey': 'ratings_reviews',
    'title': 'Ratings & Reviews',
    'visible': true,
    'order': 8,
  },
  {'sectionKey': 'brand_footer', 'visible': true, 'order': 9},
];

const Map<String, dynamic> mockPdpDefaultOffersJson = {
  'offers': [
    {
      'id': 'off_fresh10',
      'title': 'Flat ₹50 OFF on Fresh Orders',
      'subtitle': 'Min spend ₹299 across grocery & bakery',
      'code': 'FRESH10',
      'badgeText': 'PROMO',
      'accentHex': '#0C831F',
    },
    {
      'id': 'off_upi',
      'title': '10% Instant Cashback via UPI',
      'subtitle': 'Valid on orders above ₹499 • Auto-applied',
      'code': 'OJIKARTUPI',
      'badgeText': 'BANK',
      'accentHex': '#2563EB',
    },
    {
      'id': 'off_combo',
      'title': 'Buy 2 Packs & Save Extra 5%',
      'subtitle': 'Applicable on multi-pack family sizes',
      'code': 'CARTIFY100',
      'badgeText': 'COMBO',
      'accentHex': '#C69B59',
    },
  ],
  'trustBadges': [
    {'iconKey': 'eco', 'label': 'Freshness Checked'},
    {'iconKey': 'kitchen', 'label': 'Cold-Chain Stored'},
    {'iconKey': 'local_offer', 'label': 'Easy Replacement'},
    {'iconKey': 'apple', 'label': 'Express Delivery'},
  ],
};

const Map<String, dynamic> mockPdpReviewsPayloadJson = {
  'averageRating': 4.8,
  'totalRatings': 1999,
  'totalReviewsCount': 342,
  'ratingBreakdown': {
    '5': 1420,
    '4': 380,
    '3': 120,
    '2': 49,
    '1': 30,
  },
  'attributeScores': [
    {'label': 'Freshness', 'score': 4.9, 'maxScore': 5.0},
    {'label': 'Quality', 'score': 4.8, 'maxScore': 5.0},
    {'label': 'Packaging', 'score': 4.7, 'maxScore': 5.0},
    {'label': 'Value', 'score': 4.6, 'maxScore': 5.0},
  ],
  'filterChips': [
    {'key': 'all', 'label': 'All', 'filterType': 'filter'},
    {'key': 'with_photos', 'label': 'With Photos', 'filterType': 'filter'},
    {'key': 'verified', 'label': 'Verified Buyers', 'filterType': 'filter'},
    {'key': 'helpful', 'label': 'Most Helpful', 'filterType': 'sort'},
    {'key': 'latest', 'label': 'Latest', 'filterType': 'sort'},
    {'key': 'star_5', 'label': '5 ★', 'filterType': 'rating'},
    {'key': 'star_4', 'label': '4 ★', 'filterType': 'rating'},
    {'key': 'star_3', 'label': '3 ★', 'filterType': 'rating'},
  ],
  'hasMore': false,
  'reviews': [
    {
      'id': 'pdp_rev_1',
      'userName': 'Ananya Sharma',
      'avatarUrl': '',
      'rating': 5.0,
      'dateLabel': '12 Dec, 2026',
      'verifiedBuyer': true,
      'boughtVariantLabel': '500 g',
      'comment':
          'Super crisp texture and sealed aroma lock pouch. Arrived chilled in 13 minutes with zero crushed edges.',
      'mediaUrls': [
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400&q=80&auto=format&fit=crop',
      ],
      'helpfulCount': 42,
      'isHelpfulByMe': false,
      'storeReplyAuthor': 'OjiKart Select Team',
      'storeReplyDate': '12 Dec, 2026',
      'storeReplyText':
          'Delighted you loved the freshness, Ananya! Thank you for choosing OjiKart.',
    },
    {
      'id': 'pdp_rev_2',
      'userName': 'Rohan Verma',
      'avatarUrl': '',
      'rating': 5.0,
      'dateLabel': '09 Dec, 2026',
      'verifiedBuyer': true,
      'boughtVariantLabel': '1 kg Value Pack',
      'comment':
          'Switched to the 1 kg pack for better per-100g pricing. Manufacturing date was literally from yesterday.',
      'mediaUrls': [
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=400&q=80&auto=format&fit=crop',
      ],
      'helpfulCount': 19,
      'isHelpfulByMe': false,
    },
    {
      'id': 'pdp_rev_3',
      'userName': 'Meera Nair',
      'avatarUrl': '',
      'rating': 4.0,
      'dateLabel': '03 Dec, 2026',
      'verifiedBuyer': false,
      'boughtVariantLabel': '250 g',
      'comment':
          'Consistent quality and balanced flavour. Would love an even bigger pantry tin option too.',
      'mediaUrls': [],
      'helpfulCount': 7,
      'isHelpfulByMe': false,
    },
  ],
};

Map<String, dynamic>? _findCatalogEntry(String productId) {
  final cleanId = productId.trim();
  if (cleanId.isEmpty) return null;
  for (final items in mockCategoryProductsJson.values) {
    for (final raw in items) {
      final entryId = (raw['id'] ?? '').toString();
      if (entryId.isNotEmpty &&
          (cleanId == entryId || cleanId.startsWith('${entryId}_'))) {
        return raw;
      }
    }
  }
  return null;
}

(double, String) _parseQtyAndUnit(String weightLabel, {bool isLiquid = false}) {
  final match = RegExp(r'(\d+(?:\.\d+)?)\s*(kg|g|ml|l|pcs|pc|pack)', caseSensitive: false)
      .firstMatch(weightLabel);
  if (match != null) {
    final val = double.tryParse(match.group(1) ?? '1') ?? 1.0;
    final unitRaw = (match.group(2) ?? '').toLowerCase();
    final unit = unitRaw == 'pcs' ? 'pc' : (unitRaw == 'l' ? 'L' : unitRaw);
    return (val, unit);
  }
  return isLiquid ? (500.0, 'ml') : (100.0, 'g');
}

String _sanitizeSubtitle(String raw, String fallback) {
  final cleaned = raw
      .replaceAll(
        RegExp(
          r'\s*Hygienically packed\s*&\s*delivered in \d+\s*mins? via OjiKart Express\.?',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(
        RegExp(r'\s*delivered in \d+\s*mins?\.?', caseSensitive: false),
        '',
      )
      .trim();
  return cleaned.isNotEmpty ? cleaned : fallback;
}

List<String> _categoryGalleryFallbacks(String categoryId, String lowerTitle) {
  if (categoryId.contains('snack') ||
      lowerTitle.contains('chip') ||
      lowerTitle.contains('lay') ||
      lowerTitle.contains('bhujia') ||
      lowerTitle.contains('namkeen')) {
    return const [
      'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1613919113640-25732ec5e61f?w=800&q=80&auto=format&fit=crop',
    ];
  }
  if (categoryId.contains('fruits') ||
      lowerTitle.contains('apple') ||
      lowerTitle.contains('tomato') ||
      lowerTitle.contains('banana') ||
      lowerTitle.contains('avocado')) {
    return const [
      'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80&auto=format&fit=crop',
    ];
  }
  if (categoryId.contains('dairy') || lowerTitle.contains('milk')) {
    return const [
      'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1628088062854-d1870b4553da?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800&q=80&auto=format&fit=crop',
    ];
  }
  if (categoryId.contains('meat') ||
      lowerTitle.contains('chicken') ||
      lowerTitle.contains('fish')) {
    return const [
      'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=800&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=800&q=80&auto=format&fit=crop',
    ];
  }
  return const [
    'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=800&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1517433670267-08bbd4be890f?w=800&q=80&auto=format&fit=crop',
  ];
}

/// Builds a rich, realistic server-driven PDP JSON response matching
/// `GET /api/v1/products/:productId` so any tapped product across Home,
/// Category Listing, or Search renders full multi-unit variants, nutrition,
/// FSSAI compliance, offers, highlights, and layout sections.
Map<String, dynamic> buildMockProductDetailJson({
  required String productId,
  ProductModel? seedProduct,
}) {
  final catalogEntry = _findCatalogEntry(productId);
  final seedTitle = (seedProduct?.title ?? '').trim().isNotEmpty
      ? seedProduct!.title
      : (catalogEntry?['title']?.toString() ??
          'Bakery & Biscuits Signature Pack #1');
  final seedBrand = (seedProduct?.brand?.name ?? '').trim().isNotEmpty
      ? seedProduct!.brand!.name
      : (catalogEntry?['brandName']?.toString() ?? 'OjiKart Select');
  final seedBrandLogo = seedProduct?.brand?.image ??
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=200&q=80&auto=format&fit=crop';
  final seedCategoryId = (seedProduct?.categoryId ?? '').trim().isNotEmpty
      ? seedProduct!.categoryId!
      : (catalogEntry?['categoryId']?.toString() ?? 'bakery_biscuits');
  final seedCategoryName = _prettyCategoryName(seedCategoryId);

  final catalogMrp = double.tryParse('${catalogEntry?['mrp'] ?? 0}') ?? 0.0;
  final catalogOffer =
      double.tryParse('${catalogEntry?['offerPrice'] ?? 0}') ?? 0.0;

  final baseMrp = (seedProduct?.price ?? 0) > 0
      ? seedProduct!.price
      : (catalogMrp > 0 ? catalogMrp : 120.0);
  final rawOffer = (seedProduct?.salePrice ?? 0) > 0
      ? seedProduct!.salePrice!
      : (catalogOffer > 0 ? catalogOffer : (baseMrp * 0.86).roundToDouble());
  final baseSell = rawOffer <= baseMrp ? rawOffer : baseMrp;
  final baseDiscount =
      baseMrp > baseSell ? (((baseMrp - baseSell) / baseMrp) * 100).round() : 0;

  final lowerTitle = seedTitle.toLowerCase();
  final fallbackPool = _categoryGalleryFallbacks(seedCategoryId, lowerTitle);
  final catalogImages = (catalogEntry?['images'] as List<dynamic>? ?? const [])
      .map((e) => e.toString())
      .where((e) => e.trim().isNotEmpty)
      .toList();
  final primaryImg = (seedProduct?.thumbnail ?? '').isNotEmpty
      ? seedProduct!.thumbnail
      : (catalogImages.isNotEmpty ? catalogImages.first : fallbackPool.first);
  final seedImages = (seedProduct?.images ?? const [])
      .where((e) => e.trim().isNotEmpty)
      .toList();

  final dedupedGallery = <String>[
    primaryImg,
    ...seedImages.where((e) => e != primaryImg),
    ...catalogImages.where((e) => e != primaryImg),
    ...fallbackPool.where((e) => e != primaryImg),
  ];
  final galleryUrls = dedupedGallery.toSet().take(4).toList();

  final isSnack = seedCategoryId.contains('snack') ||
      lowerTitle.contains('chip') ||
      lowerTitle.contains('lay') ||
      lowerTitle.contains('bhujia');
  final isNonVeg = lowerTitle.contains('chicken') ||
      lowerTitle.contains('mutton') ||
      lowerTitle.contains('fish') ||
      seedCategoryId.contains('meat');
  final isMilkOrLiquid = lowerTitle.contains('milk') ||
      lowerTitle.contains('oil') ||
      lowerTitle.contains('juice') ||
      lowerTitle.contains('gel');
  final isLooseWeight = lowerTitle.contains('apple') ||
      lowerTitle.contains('rice') ||
      lowerTitle.contains('tomato') ||
      lowerTitle.contains('potato');

  final etaMinutes =
      int.tryParse('${catalogEntry?['deliveryMinutes'] ?? 14}') ?? 14;
  final catalogRating =
      double.tryParse('${catalogEntry?['rating'] ?? 4.8}') ?? 4.8;
  final catalogReviewsCount =
      int.tryParse('${catalogEntry?['reviewCount'] ?? 1999}') ?? 1999;

  final firstUnit = isMilkOrLiquid ? '500 ml' : '250 g';
  final mainUnit = isMilkOrLiquid ? '1 L' : '500 g';
  final megaUnit = isMilkOrLiquid ? 'Pack of 2 (2 L)' : '1 kg';

  final smallPrice = (baseSell * 0.56).roundToDouble().clamp(25.0, baseSell);
  final smallMrp = (baseMrp * 0.58).roundToDouble().clamp(smallPrice, baseMrp);
  final megaPrice = (baseSell * 1.85).roundToDouble();
  final megaMrp = (baseMrp * 1.98).roundToDouble();

  final perUnitMain = isMilkOrLiquid
      ? '₹${baseSell.toStringAsFixed(1)} / L'
      : '₹${(baseSell / 5).toStringAsFixed(1)} / 100 g';
  final perUnitSmall = isMilkOrLiquid
      ? '₹${(smallPrice * 2).toStringAsFixed(1)} / L'
      : '₹${(smallPrice / 2.5).toStringAsFixed(1)} / 100 g';
  final perUnitMega = isMilkOrLiquid
      ? '₹${(megaPrice / 2).toStringAsFixed(1)} / L'
      : '₹${(megaPrice / 10).toStringAsFixed(1)} / 100 g';

  // When catalog entry defines SKU variants (e.g. 90 g Party Pack, 165 g Family
  // Pack), surface those exact variants so weight, price & unit price match 1:1.
  final catalogVariants =
      (catalogEntry?['variants'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  final List<Map<String, dynamic>> resolvedVariants;
  if (catalogVariants.isNotEmpty) {
    resolvedVariants = [
      for (var i = 0; i < catalogVariants.length; i++)
        () {
          final v = catalogVariants[i];
          final vId = (v['id'] ?? 'v${i + 1}').toString();
          final vWeight = (v['weightLabel'] ?? v['label'] ?? '').toString();
          final vLabel = (v['label'] ?? vWeight).toString();
          final vPrice = double.tryParse('${v['price'] ?? baseSell}') ?? baseSell;
          final vMrp = double.tryParse('${v['mrp'] ?? baseMrp}') ?? baseMrp;
          final (qVal, qUnit) =
              _parseQtyAndUnit(vWeight, isLiquid: isMilkOrLiquid);
          final unitStr = (v['unitPriceLabel'] ?? '').toString().isNotEmpty
              ? v['unitPriceLabel'].toString()
              : (qUnit == 'g'
                  ? '₹${((vPrice / qVal) * 100).toStringAsFixed(1)} / 100 g'
                  : '₹${(vPrice / qVal).toStringAsFixed(1)} / $qUnit');
          return {
            'variantId': '${catalogEntry?['id'] ?? productId}_$vId',
            'skuCode': 'OJ-${productId.toUpperCase()}-$vId',
            'unitMode': i == 0
                ? (isMilkOrLiquid ? 'volume' : 'weight')
                : 'pack',
            'displayLabel': vWeight.isNotEmpty ? vWeight : vLabel,
            'subLabel': vLabel,
            'netQuantityValue': qVal,
            'netQuantityUnit': qUnit,
            'allowCustomStep': isLooseWeight && i == 0,
            'minQty': 1.0,
            'maxQty': 10.0,
            'qtyStep': 1.0,
            'price': vPrice,
            'mrp': vMrp,
            'unitSalePriceLabel': unitStr,
            'isBestValue': i == 0,
            'badgeText': i == 0 ? 'MOST POPULAR' : 'VALUE PACK',
            'stockCount': 14 - (i * 3),
            'inStock': true,
            'lowStockThreshold': 4,
            'variantImages': galleryUrls,
          };
        }(),
    ];
  } else {
    resolvedVariants = [
      {
        'variantId': '${productId}_v1',
        'skuCode': 'OJ-${productId.toUpperCase()}-S',
        'unitMode': isMilkOrLiquid ? 'volume' : 'weight',
        'displayLabel': firstUnit,
        'subLabel': isMilkOrLiquid ? 'Single bottle' : 'approx. 4–5 servings',
        'netQuantityValue': isMilkOrLiquid ? 500 : 250,
        'netQuantityUnit': isMilkOrLiquid ? 'ml' : 'g',
        'allowCustomStep': isLooseWeight,
        'minQty': isLooseWeight ? 0.25 : 1.0,
        'maxQty': isLooseWeight ? 5.0 : 10.0,
        'qtyStep': isLooseWeight ? 0.25 : 1.0,
        'price': smallPrice,
        'mrp': smallMrp,
        'unitSalePriceLabel': perUnitSmall,
        'isBestValue': false,
        'badgeText': '',
        'stockCount': 12,
        'inStock': true,
        'lowStockThreshold': 5,
        'variantImages': galleryUrls,
      },
      {
        'variantId': '${productId}_v2',
        'skuCode': 'OJ-${productId.toUpperCase()}-M',
        'unitMode': isMilkOrLiquid ? 'volume' : 'weight',
        'displayLabel': mainUnit,
        'subLabel': isMilkOrLiquid ? 'Standard family bottle' : 'approx. 8–10 servings',
        'netQuantityValue': isMilkOrLiquid ? 1 : 500,
        'netQuantityUnit': isMilkOrLiquid ? 'L' : 'g',
        'allowCustomStep': isLooseWeight,
        'minQty': isLooseWeight ? 0.5 : 1.0,
        'maxQty': isLooseWeight ? 5.0 : 10.0,
        'qtyStep': isLooseWeight ? 0.25 : 1.0,
        'price': baseSell,
        'mrp': baseMrp,
        'priorPrice30d': baseSell + 4,
        'unitSalePriceLabel': perUnitMain,
        'isBestValue': true,
        'badgeText': 'BEST VALUE',
        'stockCount': 3,
        'inStock': true,
        'lowStockThreshold': 5,
        'variantImages': galleryUrls,
      },
      {
        'variantId': '${productId}_v3',
        'skuCode': 'OJ-${productId.toUpperCase()}-L',
        'unitMode': 'pack',
        'displayLabel': megaUnit,
        'subLabel': 'Super saver pantry bundle',
        'netQuantityValue': isMilkOrLiquid ? 2 : 1,
        'netQuantityUnit': isMilkOrLiquid ? 'L' : 'kg',
        'allowCustomStep': false,
        'minQty': 1.0,
        'maxQty': 6.0,
        'qtyStep': 1.0,
        'price': megaPrice,
        'mrp': megaMrp,
        'unitSalePriceLabel': perUnitMega,
        'isBestValue': false,
        'badgeText': 'MOST POPULAR',
        'stockCount': 8,
        'inStock': true,
        'lowStockThreshold': 4,
        'variantImages': galleryUrls.reversed.toList(),
      },
      {
        'variantId': '${productId}_v4',
        'skuCode': 'OJ-${productId.toUpperCase()}-PC',
        'unitMode': 'piece',
        'displayLabel': '6 pcs Gift Box',
        'subLabel': 'Party share pack',
        'netQuantityValue': 6,
        'netQuantityUnit': 'pc',
        'allowCustomStep': false,
        'minQty': 1.0,
        'maxQty': 5.0,
        'qtyStep': 1.0,
        'price': (baseSell * 1.15).roundToDouble(),
        'mrp': (baseMrp * 1.25).roundToDouble(),
        'unitSalePriceLabel': '₹${((baseSell * 1.15) / 6).toStringAsFixed(0)} / pc',
        'isBestValue': false,
        'badgeText': '',
        'stockCount': 0,
        'inStock': false,
        'lowStockThreshold': 3,
        'variantImages': galleryUrls,
      },
    ];
  }

  final reviewsSummaryJson = Map<String, dynamic>.from(mockPdpReviewsPayloadJson)
    ..['averageRating'] = catalogRating
    ..['totalRatings'] = catalogReviewsCount;

  final subtitleFallback = isSnack
      ? 'Crisp farm-grown potato chips seasoned with signature spice blend'
      : 'Handpicked batch • Hygiene-sealed quick-commerce pack';

  final defaultIngredients = isSnack
      ? [
          'Farm-Grown Potatoes (63%)',
          'Edible Vegetable Oil (Palmolein & Sunflower Blend) (29%)',
          'Signature Spice & Seasoning Mix — Onion, Chilli, Garlic, Coriander & Cumin',
          'Iodised Sea Salt & Natural Flavouring Extracts',
        ]
      : [
          'Refined & Whole Grain Select Blend (62%)',
          'Cold-Pressed Vegetable Fats & Cultured Butter Solids (18%)',
          'Raw Cane Sugar & Wildflower Nectar (11%)',
          'Skimmed Milk Solids, Sea Salt & Raising Agents (INS 500ii)',
          'Natural Roasted Spice & Vanilla Extracts',
        ];

  return {
    'id': productId.isEmpty ? 'bakery_biscuits_signature_1' : productId,
    'slug': seedTitle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
    'categoryId': seedCategoryId,
    'categoryName': seedCategoryName,
    'brand': {
      'id': seedProduct?.brand?.id ?? 'ojikart_select',
      'name': seedBrand,
      'logoUrl': seedBrandLogo,
      'isVerified': true,
      'route': '/brands/${seedProduct?.brand?.id ?? 'ojikart_select'}',
    },
    'sellerLabel': seedBrand,
    'title': seedTitle,
    'subtitle': _sanitizeSubtitle(seedProduct?.description ?? '', subtitleFallback),
    'dietType': isNonVeg ? 'nonVeg' : 'veg',
    'heroBadgeText': baseDiscount > 0 ? '$baseDiscount% OFF' : 'BESTSELLER',
    'mediaGallery': [
      {'url': galleryUrls[0], 'label': 'Front', 'isVideo': false},
      if (galleryUrls.length > 1)
        {'url': galleryUrls[1], 'label': 'Nutrition & Label', 'isVideo': false},
      if (galleryUrls.length > 2)
        {'url': galleryUrls[2], 'label': 'Pack Scale', 'isVideo': false},
      if (galleryUrls.length > 3)
        {'url': galleryUrls[3], 'label': 'Serving', 'isVideo': false},
    ],
    'ratingSummary': reviewsSummaryJson,
    'deliveryInfo': {
      'etaMinutes': etaMinutes,
      'freshnessTag': 'Freshness Checked',
      'returnPolicy': 'Instant doorstep replacement within 24 hrs',
      'coldChainFlag': isMilkOrLiquid || isNonVeg,
      'deliveryBadgeLabel': '⚡ $etaMinutes mins',
      'lowStockPrefix': 'Only ',
      'lowStockSuffix': ' left',
    },
    'variants': resolvedVariants,
    'offers': mockPdpDefaultOffersJson['offers'],
    'trustBadges': mockPdpDefaultOffersJson['trustBadges'],
    'highlights': [
      {'iconKey': 'eco', 'label': 'Origin', 'value': 'Zero-Preservative Batch'},
      {'iconKey': 'kitchen', 'label': 'Storage', 'value': 'Cool & Dry Airtight'},
      {
        'iconKey': 'grain',
        'label': 'Key Benefit',
        'value': isSnack ? 'Extra Crunch Lock' : 'Rich Natural Flavour',
      },
      {'iconKey': 'breakfast_dining', 'label': 'Shelf Life', 'value': '120 Days Packed'},
      {
        'iconKey': 'spa',
        'label': 'Texture / Form',
        'value': isSnack ? 'Ridged Crispy Slices' : 'Crisp Whole-Grain Blend',
      },
      {
        'iconKey': 'favorite',
        'label': 'Diet',
        'value': isNonVeg ? 'High-Protein Meat' : '100% Vegetarian',
      },
    ],
    'infoBlocks': [
      {
        'id': 'about',
        'type': 'about',
        'title': 'About This Product',
        'summary':
            '$seedTitle is crafted in small batches with stringent hygiene checks for consistent everyday delight.',
        'bullets': [
          'Sourced directly from audited regional partner kitchens & farms.',
          'Sealed in multi-layer barrier packaging to lock natural crispness.',
          'Inspected on dispatch at dark-store hub before express rider pickup.',
        ],
        'isDefaultExpanded': true,
      },
      {
        'id': 'ingredients',
        'type': 'ingredients',
        'title': 'Ingredients & Allergens',
        'summary': 'Listed in descending order of weight by composition:',
        'ingredientsList': defaultIngredients,
        'isDefaultExpanded': false,
      },
      {
        'id': 'nutrition',
        'type': 'nutrition',
        'title': 'Nutrition Facts & %RDA',
        'summary': 'Calculated per 100 g edible portion and standard serving.',
        'isDefaultExpanded': false,
      },
      {
        'id': 'storage',
        'type': 'storage',
        'title': 'Storage, Usage & Quick Tips',
        'summary': 'Reseal tightly or store in an airtight glass jar after opening.',
        'bullets': [
          'Consume within 15 days of opening for optimal crunch.',
          'Keep away from direct sunlight and kitchen humidity.',
        ],
        'isDefaultExpanded': false,
      },
      {
        'id': 'compliance',
        'type': 'compliance',
        'title': 'Legal, Seller & FSSAI Details',
        'summary': 'Statutory disclosures under FSSAI Version IX & Legal Metrology.',
        'isDefaultExpanded': false,
      },
    ],
    'nutritionPanel': {
      'basisLabel': 'Per 100 g',
      'servingSize': '30 g',
      'servingsPerPack': 'Approx. 16 servings',
      'rows': [
        {
          'label': 'Energy',
          'per100': '458 kcal',
          'perServe': '137 kcal',
          'rdaPercent': 6.9,
          'accentHex': '#0C831F',
        },
        {
          'label': 'Protein',
          'per100': '8.4 g',
          'perServe': '2.5 g',
          'rdaPercent': 4.2,
          'accentHex': '#2563EB',
        },
        {
          'label': 'Carbohydrates',
          'per100': '64.2 g',
          'perServe': '19.3 g',
          'rdaPercent': 14.8,
          'accentHex': '#D97706',
        },
        {
          'label': 'Dietary Fiber',
          'per100': '4.6 g',
          'perServe': '1.4 g',
          'rdaPercent': 5.6,
          'accentHex': '#059669',
        },
        {
          'label': 'Total Fat',
          'per100': '16.5 g',
          'perServe': '5.0 g',
          'rdaPercent': 7.4,
          'accentHex': '#E11D48',
        },
        {
          'label': 'Sodium',
          'per100': '195 mg',
          'perServe': '58 mg',
          'rdaPercent': 2.9,
          'accentHex': '#64748B',
        },
      ],
      'allergenContains': isSnack
          ? ['Seasoning Dairy & Spice Extracts']
          : ['Wheat (Gluten)', 'Milk Solids'],
      'allergenMayContain': ['Tree Nuts', 'Soy Traces'],
    },
    'complianceDetails': {
      'fssaiLicense': '10021011000489',
      'fssaiLogoUrl': '',
      'manufacturerName': 'OjiKart Artisan Foods Pvt. Ltd.',
      'manufacturerAddress': 'Plot 42, Food Park Phase II, Kundli, Haryana 131028',
      'marketerName': 'OjiKart Commerce Technologies Ltd.',
      'marketerAddress': 'Tower B, Cyber Greens, Sector 24, Gurugram 122002',
      'importerName': '',
      'importerAddress': '',
      'countryOfOrigin': 'India',
      'mfgOrPackedDate': 'Dec 2026',
      'expiryOrUseByDate': 'Apr 2027',
      'shelfLife': '120 Days from Packaging',
      'batchCode': 'OJK-2612-A8',
      'netQuantityDeclared': resolvedVariants.isNotEmpty
          ? resolvedVariants.first['displayLabel']
          : mainUnit,
      'consumerCareInfo': 'care@ojikart.app • 1800-120-8421 (Mon–Sun)',
      'instructionsForUse': 'Ready to enjoy. Check batch seal before opening.',
      'disclaimer':
          'Product packaging, nutritional values & allergen notices may reflect latest batch updates. Always read physical pack labels before use.',
    },
    'isWishlisted': false,
    'bundleOffer': {
      'bundleId': 'combo_${productId}_pairing',
      'title': 'Frequently Bought Together',
      'subtitle': 'Pair with artisanal filter coffee for morning tea time',
      'ctaLabel': 'Add Combo & Save ₹65',
      'bundlePrice': baseSell + 359.0,
      'originalTotal': baseMrp + 480.0,
      'items': [
        {
          'id': productId.isEmpty ? 'bakery_biscuits_signature_1' : productId,
          'Title': seedTitle,
          'Stock': 15,
          'Price': baseMrp,
          'SalePrice': baseSell,
          'Thumbnail': primaryImg,
          'ProductType': 'single',
          'Brand': {'Id': 'ojikart', 'Name': seedBrand, 'Image': seedBrandLogo},
        },
        {
          'id': 'prod_012',
          'Title': 'Single-Origin Arabica Coffee Beans',
          'Stock': 30,
          'Price': 480.0,
          'SalePrice': 399.0,
          'Thumbnail':
              'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=800&q=80&auto=format&fit=crop',
          'ProductType': 'single',
          'Brand': {
            'Id': 'himalayanroast',
            'Name': 'Himalayan Roast',
            'Image':
                'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200&q=80&auto=format&fit=crop',
          },
        },
      ],
    },
    'layoutSections': mockPdpDefaultLayoutSectionsJson,
    'uiLabels': mockPdpUiLabelsJson,
  };
}

String _prettyCategoryName(String rawId) {
  switch (rawId) {
    case 'cat_fruits_veg':
      return 'Fruits & Veg';
    case 'cat_dairy_eggs':
      return 'Dairy & Eggs';
    case 'chicken_meat_fish':
      return 'Chicken, Meat & Fish';
    case 'bakery_biscuits':
      return 'Bakery & Biscuits';
    default:
      return rawId
          .replaceAll('cat_', '')
          .split('_')
          .where((e) => e.isNotEmpty)
          .map((w) => w[0].toUpperCase() + w.substring(1))
          .join(' ');
  }
}
