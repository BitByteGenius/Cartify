import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Backend-driven theme & mood preset for the "Brand-Chameleon" flagship screen.
class BrandThemeConfig {
  const BrandThemeConfig({
    this.mood = 'fresh_editorial',
    this.heroGradient = const [Color(0xFF0A4D2B), Color(0xFF15803D)],
    this.accentColor = const Color(0xFF0C831F),
    this.onAccentColor = Colors.white,
    this.tintSurface = const Color(0xFFEDF8F0),
    this.marqueeBg = const Color(0xFF115E34),
    this.marqueeText = Colors.white,
    this.badgeBg = const Color(0xFF0C831F),
    this.badgeText = Colors.white,
    this.imageStyle = 'photo',
    this.patternOpacity = 0.08,
  });

  final String mood;
  final List<Color> heroGradient;
  final Color accentColor;
  final Color onAccentColor;
  final Color tintSurface;
  final Color marqueeBg;
  final Color marqueeText;
  final Color badgeBg;
  final Color badgeText;
  final String imageStyle;
  final double patternOpacity;

  bool get isCutout => imageStyle.toLowerCase() == 'cutout';

  factory BrandThemeConfig.fromJson(Map<String, dynamic> json) {
    final rawGrad = json['heroGradient'] as List<dynamic>? ?? const [];
    final grad = rawGrad
        .map((e) => parsePromoColor(e?.toString(), const Color(0xFF0A4D2B)))
        .toList(growable: false);

    return BrandThemeConfig(
      mood: (json['mood'] ?? 'fresh_editorial').toString(),
      heroGradient: grad.length >= 2
          ? grad
          : const [Color(0xFF0A4D2B), Color(0xFF15803D)],
      accentColor: json['accentHex'] != null
          ? parsePromoColor(
              json['accentHex'].toString(),
              const Color(0xFF0C831F),
            )
          : const Color(0xFF0C831F),
      onAccentColor: json['onAccentHex'] != null
          ? parsePromoColor(json['onAccentHex'].toString(), Colors.white)
          : Colors.white,
      tintSurface: json['tintSurfaceHex'] != null
          ? parsePromoColor(
              json['tintSurfaceHex'].toString(),
              const Color(0xFFEDF8F0),
            )
          : const Color(0xFFEDF8F0),
      marqueeBg: json['marqueeBgHex'] != null
          ? parsePromoColor(
              json['marqueeBgHex'].toString(),
              const Color(0xFF115E34),
            )
          : const Color(0xFF115E34),
      marqueeText: json['marqueeTextHex'] != null
          ? parsePromoColor(json['marqueeTextHex'].toString(), Colors.white)
          : Colors.white,
      badgeBg: json['badgeBgHex'] != null
          ? parsePromoColor(
              json['badgeBgHex'].toString(),
              const Color(0xFF0C831F),
            )
          : const Color(0xFF0C831F),
      badgeText: json['badgeTextHex'] != null
          ? parsePromoColor(json['badgeTextHex'].toString(), Colors.white)
          : Colors.white,
      imageStyle: (json['imageStyle'] ?? 'photo').toString(),
      patternOpacity:
          double.tryParse('${json['patternOpacity'] ?? 0.08}') ?? 0.08,
    );
  }
}

class BrandTrustBadge {
  const BrandTrustBadge({
    required this.iconKey,
    required this.title,
    this.subtitle = '',
  });

  final String iconKey;
  final String title;
  final String subtitle;

  factory BrandTrustBadge.fromJson(Map<String, dynamic> json) {
    return BrandTrustBadge(
      iconKey: (json['iconKey'] ?? 'eco').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
    );
  }
}

/// Complete brand profile & editorial origin story from `GET /v1/brands/:id/storefront`.
class BrandProfileModel {
  const BrandProfileModel({
    required this.id,
    required this.name,
    this.logoUrl = '',
    this.heroClusterImageUrl = '',
    this.isVerified = true,
    this.tagline = '',
    this.rating = 4.8,
    this.totalRatingsCount = 12400,
    this.totalPicksCount = 0,
    this.etaMinutes = 12,
    this.supportsFollow = true,
    this.isFollowing = false,
    this.originStory = '',
    this.trustBadges = const [],
    this.ratingDistribution = const {5: 0.78, 4: 0.14, 3: 0.05, 2: 0.02, 1: 0.01},
  });

  static final NumberFormat _compactFmt = NumberFormat.compact();

  final String id;
  final String name;
  final String logoUrl;
  final String heroClusterImageUrl;
  final bool isVerified;
  final String tagline;
  final double rating;
  final int totalRatingsCount;
  final int totalPicksCount;
  final int etaMinutes;
  final bool supportsFollow;
  final bool isFollowing;
  final String originStory;
  final List<BrandTrustBadge> trustBadges;
  final Map<int, double> ratingDistribution;

  String get formattedRatingCount => _compactFmt.format(totalRatingsCount);

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'B';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  BrandModel toBrandModel() => BrandModel(
        id: id,
        name: name,
        image: logoUrl,
        isFeatured: true,
        productsCount: totalPicksCount,
      );

  factory BrandProfileModel.fromJson(Map<String, dynamic> json) {
    final rawDist = json['ratingDistribution'] as Map? ?? const {};
    final parsedDist = <int, double>{};
    for (final entry in rawDist.entries) {
      final k = int.tryParse('${entry.key}');
      final v = double.tryParse('${entry.value}');
      if (k != null && v != null) parsedDist[k] = v;
    }

    return BrandProfileModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      logoUrl: (json['logoUrl'] ?? '').toString(),
      heroClusterImageUrl: (json['heroClusterImageUrl'] ?? '').toString(),
      isVerified: json['isVerified'] != false,
      tagline: (json['tagline'] ?? '').toString(),
      rating: double.tryParse('${json['rating'] ?? 4.8}') ?? 4.8,
      totalRatingsCount:
          int.tryParse('${json['totalRatingsCount'] ?? 12400}') ?? 12400,
      totalPicksCount: int.tryParse('${json['totalPicksCount'] ?? 0}') ?? 0,
      etaMinutes: int.tryParse('${json['etaMinutes'] ?? 12}') ?? 12,
      supportsFollow: json['supportsFollow'] != false,
      isFollowing: json['isFollowing'] == true,
      originStory: (json['originStory'] ?? '').toString(),
      trustBadges: (json['trustBadges'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandTrustBadge.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      ratingDistribution: parsedDist.isNotEmpty
          ? parsedDist
          : const {5: 0.78, 4: 0.14, 3: 0.05, 2: 0.02, 1: 0.01},
    );
  }
}

class BrandMarqueeItem {
  const BrandMarqueeItem({
    required this.id,
    required this.text,
    this.targetSectionKey = '',
  });

  final String id;
  final String text;
  final String targetSectionKey;

  factory BrandMarqueeItem.fromJson(Map<String, dynamic> json) {
    return BrandMarqueeItem(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      targetSectionKey: (json['targetSectionKey'] ?? '').toString(),
    );
  }
}

class BrandAisleTab {
  const BrandAisleTab({
    required this.id,
    required this.label,
    this.thumbnailUrl = '',
    this.itemCount = 0,
  });

  final String id;
  final String label;
  final String thumbnailUrl;
  final int itemCount;

  factory BrandAisleTab.fromJson(Map<String, dynamic> json) {
    return BrandAisleTab(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      thumbnailUrl: (json['thumbnailUrl'] ?? '').toString(),
      itemCount: int.tryParse('${json['itemCount'] ?? 0}') ?? 0,
    );
  }
}

class BrandQuickChip {
  const BrandQuickChip({
    required this.key,
    required this.label,
    this.isHighlighted = false,
  });

  final String key;
  final String label;
  final bool isHighlighted;

  factory BrandQuickChip.fromJson(Map<String, dynamic> json) {
    return BrandQuickChip(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      isHighlighted: json['isHighlighted'] == true,
    );
  }
}

class BrandSortOptionItem {
  const BrandSortOptionItem({
    required this.key,
    required this.label,
    this.subtitle = '',
    this.iconKey = 'star',
  });

  final String key;
  final String label;
  final String subtitle;
  final String iconKey;

  factory BrandSortOptionItem.fromJson(Map<String, dynamic> json) {
    return BrandSortOptionItem(
      key: (json['key'] ?? 'popular').toString(),
      label: (json['label'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      iconKey: (json['iconKey'] ?? 'star').toString(),
    );
  }
}

class BrandHeroDropDeal {
  const BrandHeroDropDeal({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.productCard,
    this.endsAt,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final BrandProductCardModel productCard;
  final DateTime? endsAt;
  final List<String> tags;

  factory BrandHeroDropDeal.fromJson(
    Map<String, dynamic> json, {
    required String currencySymbol,
  }) {
    final prodMap = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : <String, dynamic>{};
    return BrandHeroDropDeal(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      badgeText: (json['badgeText'] ?? '').toString(),
      productCard: BrandProductCardModel.fromJson(
        prodMap,
        currencySymbol: currencySymbol,
      ),
      endsAt: json['endsAt'] != null
          ? DateTime.tryParse(json['endsAt'].toString())
          : null,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
    );
  }
}

class BrandComboKit {
  const BrandComboKit({
    required this.comboId,
    required this.title,
    required this.subtitle,
    required this.items,
    required this.comboPrice,
    required this.originalTotal,
    required this.ctaLabel,
  });

  final String comboId;
  final String title;
  final String subtitle;
  final List<ProductModel> items;
  final double comboPrice;
  final double originalTotal;
  final String ctaLabel;

  double get savings =>
      originalTotal > comboPrice ? originalTotal - comboPrice : 0.0;

  factory BrandComboKit.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return BrandComboKit(
      comboId: (json['comboId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      items: rawItems
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      comboPrice: double.tryParse('${json['comboPrice'] ?? 0}') ?? 0.0,
      originalTotal: double.tryParse('${json['originalTotal'] ?? 0}') ?? 0.0,
      ctaLabel: (json['ctaLabel'] ?? '').toString(),
    );
  }
}

class BrandDealBucket {
  const BrandDealBucket({
    required this.key,
    required this.label,
    this.subLabel = '',
    this.accentColor = const Color(0xFF0C831F),
    this.iconKey = 'local_offer',
  });

  final String key;
  final String label;
  final String subLabel;
  final Color accentColor;
  final String iconKey;

  factory BrandDealBucket.fromJson(Map<String, dynamic> json) {
    return BrandDealBucket(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      subLabel: (json['subLabel'] ?? '').toString(),
      accentColor: json['accentHex'] != null
          ? parsePromoColor(
              json['accentHex'].toString(),
              const Color(0xFF0C831F),
            )
          : const Color(0xFF0C831F),
      iconKey: (json['iconKey'] ?? 'local_offer').toString(),
    );
  }
}

class BrandLayoutSection {
  const BrandLayoutSection({
    required this.sectionKey,
    this.title = '',
    this.subtitle = '',
    this.ctaLabel = '',
    this.visible = true,
    this.order = 0,
  });

  final String sectionKey;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final bool visible;
  final int order;

  factory BrandLayoutSection.fromJson(Map<String, dynamic> json) {
    return BrandLayoutSection(
      sectionKey: (json['sectionKey'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      ctaLabel: (json['ctaLabel'] ?? '').toString(),
      visible: json['visible'] != false,
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
    );
  }
}

/// Server-driven UI copy for BrandScreen (zero hardcoded UI text in widgets).
class BrandUiLabels {
  const BrandUiLabels({
    this.searchHint = 'Search inside brand...',
    this.filtersLabel = 'Filters',
    this.sortLabel = 'Sort',
    this.followLabel = 'Follow',
    this.followingLabel = 'Following ✓',
    this.shareBrandLabel = 'Share Brand',
    this.copiedToastSuffix = 'link copied',
    this.viewCartLabel = 'View Cart',
    this.addCtaLabel = 'ADD',
    this.optionsSuffix = 'options',
    this.picksSuffix = 'Picks',
    this.minsSuffix = 'mins',
    this.itemsSuffix = 'items',
    this.savePrefix = 'Save ',
    this.clearFiltersLabel = 'Clear filters',
    this.viewAllPicksLabel = 'View all picks',
    this.emptyTitle = 'No matching picks found',
    this.emptySubtitle = 'Try clearing filters or browsing all aisles.',
    this.retryLabel = 'Retry',
    this.offSuffix = '% OFF',
    this.selectVariantTitle = 'Choose Pack Size',
    this.storyTitle = 'Brand Story & Freshness Promise',
    this.ratingsSuffix = 'ratings',
  });

  final String searchHint;
  final String filtersLabel;
  final String sortLabel;
  final String followLabel;
  final String followingLabel;
  final String shareBrandLabel;
  final String copiedToastSuffix;
  final String viewCartLabel;
  final String addCtaLabel;
  final String optionsSuffix;
  final String picksSuffix;
  final String minsSuffix;
  final String itemsSuffix;
  final String savePrefix;
  final String clearFiltersLabel;
  final String viewAllPicksLabel;
  final String emptyTitle;
  final String emptySubtitle;
  final String retryLabel;
  final String offSuffix;
  final String selectVariantTitle;
  final String storyTitle;
  final String ratingsSuffix;

  factory BrandUiLabels.fromJson(Map<String, dynamic> json) {
    String s(String key, String fallback) {
      final v = json[key]?.toString() ?? '';
      return v.isNotEmpty ? v : fallback;
    }

    return BrandUiLabels(
      searchHint: s('searchHint', 'Search inside brand...'),
      filtersLabel: s('filtersLabel', 'Filters'),
      sortLabel: s('sortLabel', 'Sort'),
      followLabel: s('followLabel', 'Follow'),
      followingLabel: s('followingLabel', 'Following ✓'),
      shareBrandLabel: s('shareBrandLabel', 'Share Brand'),
      copiedToastSuffix: s('copiedToastSuffix', 'link copied'),
      viewCartLabel: s('viewCartLabel', 'View Cart'),
      addCtaLabel: s('addCtaLabel', 'ADD'),
      optionsSuffix: s('optionsSuffix', 'options'),
      picksSuffix: s('picksSuffix', 'Picks'),
      minsSuffix: s('minsSuffix', 'mins'),
      itemsSuffix: s('itemsSuffix', 'items'),
      savePrefix: s('savePrefix', 'Save '),
      clearFiltersLabel: s('clearFiltersLabel', 'Clear filters'),
      viewAllPicksLabel: s('viewAllPicksLabel', 'View all picks'),
      emptyTitle: s('emptyTitle', 'No matching picks found'),
      emptySubtitle:
          s('emptySubtitle', 'Try clearing filters or browsing all aisles.'),
      retryLabel: s('retryLabel', 'Retry'),
      offSuffix: s('offSuffix', '% OFF'),
      selectVariantTitle: s('selectVariantTitle', 'Choose Pack Size'),
      storyTitle: s('storyTitle', 'Brand Story & Freshness Promise'),
      ratingsSuffix: s('ratingsSuffix', 'ratings'),
    );
  }
}

/// Precomputed brand product card model — zero sorting/formatting inside `build()`.
class BrandProductCardModel {
  const BrandProductCardModel({
    required this.product,
    required this.brandId,
    required this.unitLabel,
    required this.unitComparisonLabel,
    required this.discountPercent,
    required this.rating,
    required this.microTag,
    required this.dietType,
    required this.aisleIds,
    required this.bullets,
    required this.nutritionPills,
    required this.sellingPrice,
    required this.mrpPrice,
    required this.formattedSellingPrice,
    required this.formattedMrpPrice,
  });

  final ProductModel product;
  final String brandId;
  final String unitLabel;
  final String unitComparisonLabel;
  final int discountPercent;
  final double rating;
  final String microTag;
  final ProductDietType dietType;
  final List<String> aisleIds;
  final List<String> bullets;
  final List<String> nutritionPills;
  final double sellingPrice;
  final double mrpPrice;
  final String formattedSellingPrice;
  final String formattedMrpPrice;

  int get variantsCount => (product.productVariations ?? const []).length;
  bool get hasMultipleVariants => variantsCount > 1;
  bool get showMrp => mrpPrice > sellingPrice;

  factory BrandProductCardModel.fromJson(
    Map<String, dynamic> json, {
    String currencySymbol = '₹',
  }) {
    final productJson = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : json;
    final product = ProductModel.fromJson(productJson);
    final mrp = product.price;
    final offer = (product.salePrice ?? 0) > 0 ? product.salePrice! : mrp;
    final selling = offer <= mrp ? offer : mrp;
    final discount = mrp > selling && mrp > 0
        ? (((mrp - selling) / mrp) * 100).round()
        : 0;

    String fmtAmt(double v) =>
        v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(0);

    return BrandProductCardModel(
      product: product,
      brandId: (json['brandId'] ?? product.brand?.id ?? '').toString(),
      unitLabel: (json['unitLabel'] ?? '1 Pack').toString(),
      unitComparisonLabel: (json['unitComparisonLabel'] ?? '').toString(),
      discountPercent:
          int.tryParse('${json['discountPercent'] ?? discount}') ?? discount,
      rating: double.tryParse('${json['rating'] ?? 4.7}') ?? 4.7,
      microTag: (json['microTag'] ?? '').toString(),
      dietType: ProductDietType.parse(json['dietType'] ?? 'veg'),
      aisleIds: (json['aisleIds'] as List<dynamic>? ?? const ['all'])
          .map((e) => e.toString())
          .toList(growable: false),
      bullets: (json['bullets'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      nutritionPills: (json['nutritionPills'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      sellingPrice: selling,
      mrpPrice: mrp,
      formattedSellingPrice: '$currencySymbol${fmtAmt(selling)}',
      formattedMrpPrice: '$currencySymbol${fmtAmt(mrp)}',
    );
  }
}

class BrandProductsPageResult {
  const BrandProductsPageResult({
    required this.products,
    required this.page,
    required this.hasMore,
    required this.totalCount,
  });

  final List<BrandProductCardModel> products;
  final int page;
  final bool hasMore;
  final int totalCount;
}

class BrandStorefrontModel {
  const BrandStorefrontModel({
    required this.profile,
    required this.theme,
    this.marqueeItems = const [],
    this.aisles = const [],
    this.quickChips = const [],
    this.sortOptions = const [],
    required this.filtersMetadata,
    this.heroDrop,
    this.combos = const [],
    this.dealBuckets = const [],
    this.topRated = const [],
    this.layoutSections = const [],
    this.uiLabels = const BrandUiLabels(),
  });

  final BrandProfileModel profile;
  final BrandThemeConfig theme;
  final List<BrandMarqueeItem> marqueeItems;
  final List<BrandAisleTab> aisles;
  final List<BrandQuickChip> quickChips;
  final List<BrandSortOptionItem> sortOptions;
  final CategoryFiltersMetadata filtersMetadata;
  final BrandHeroDropDeal? heroDrop;
  final List<BrandComboKit> combos;
  final List<BrandDealBucket> dealBuckets;
  final List<BrandProductCardModel> topRated;
  final List<BrandLayoutSection> layoutSections;
  final BrandUiLabels uiLabels;

  List<BrandLayoutSection> get orderedVisibleSections {
    final list = layoutSections.where((s) => s.visible).toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  BrandStorefrontModel copyWith({
    BrandProfileModel? profile,
    BrandThemeConfig? theme,
  }) {
    return BrandStorefrontModel(
      profile: profile ?? this.profile,
      theme: theme ?? this.theme,
      marqueeItems: marqueeItems,
      aisles: aisles,
      quickChips: quickChips,
      sortOptions: sortOptions,
      filtersMetadata: filtersMetadata,
      heroDrop: heroDrop,
      combos: combos,
      dealBuckets: dealBuckets,
      topRated: topRated,
      layoutSections: layoutSections,
      uiLabels: uiLabels,
    );
  }

  factory BrandStorefrontModel.fromJson(
    Map<String, dynamic> json, {
    String currencySymbol = '₹',
  }) {
    final rawHeroDrop = json['heroDrop'];
    return BrandStorefrontModel(
      profile: BrandProfileModel.fromJson(
        json['profile'] is Map
            ? Map<String, dynamic>.from(json['profile'] as Map)
            : json,
      ),
      theme: BrandThemeConfig.fromJson(
        json['theme'] is Map
            ? Map<String, dynamic>.from(json['theme'] as Map)
            : const {},
      ),
      marqueeItems: (json['marqueeItems'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandMarqueeItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      aisles: (json['aisles'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandAisleTab.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      quickChips: (json['quickChips'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandQuickChip.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      sortOptions: (json['sortOptions'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (e) => BrandSortOptionItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(growable: false),
      filtersMetadata: json['filtersMetadata'] is Map
          ? CategoryFiltersMetadata.fromJson(
              Map<String, dynamic>.from(json['filtersMetadata'] as Map),
            )
          : CategoryFiltersMetadata.fromJson(const {}),
      heroDrop: rawHeroDrop is Map
          ? BrandHeroDropDeal.fromJson(
              Map<String, dynamic>.from(rawHeroDrop),
              currencySymbol: currencySymbol,
            )
          : null,
      combos: (json['combos'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandComboKit.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      dealBuckets: (json['dealBuckets'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => BrandDealBucket.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      topRated: (json['topRated'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (e) => BrandProductCardModel.fromJson(
              Map<String, dynamic>.from(e),
              currencySymbol: currencySymbol,
            ),
          )
          .toList(growable: false),
      layoutSections: (json['layoutSections'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (e) => BrandLayoutSection.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(growable: false),
      uiLabels: json['uiLabels'] is Map
          ? BrandUiLabels.fromJson(
              Map<String, dynamic>.from(json['uiLabels'] as Map),
            )
          : const BrandUiLabels(),
    );
  }
}
