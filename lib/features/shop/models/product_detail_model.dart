import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:flutter/material.dart';

/// Enum representing FSSAI/storefront dietary classification.
enum ProductDietType {
  veg,
  nonVeg,
  egg,
  none;

  static ProductDietType parse(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'veg':
        return ProductDietType.veg;
      case 'nonveg':
      case 'non_veg':
      case 'non-veg':
        return ProductDietType.nonVeg;
      case 'egg':
        return ProductDietType.egg;
      default:
        return ProductDietType.none;
    }
  }
}

/// Selling unit mode used for variant grouping & optional segmented toggle.
enum VariantUnitMode {
  weight,
  volume,
  piece,
  pack,
  bunch,
  combo;

  static VariantUnitMode parse(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'weight':
        return VariantUnitMode.weight;
      case 'volume':
        return VariantUnitMode.volume;
      case 'piece':
        return VariantUnitMode.piece;
      case 'pack':
        return VariantUnitMode.pack;
      case 'bunch':
        return VariantUnitMode.bunch;
      case 'combo':
        return VariantUnitMode.combo;
      default:
        return VariantUnitMode.pack;
    }
  }
}

class ProductMediaItem {
  const ProductMediaItem({
    required this.url,
    this.label = '',
    this.isVideo = false,
    this.durationLabel = '',
  });

  final String url;
  final String label;
  final bool isVideo;
  final String durationLabel;

  Map<String, dynamic> toJson() => {
        'url': url,
        'label': label,
        'isVideo': isVideo,
        'durationLabel': durationLabel,
      };

  factory ProductMediaItem.fromJson(Map<String, dynamic> json) {
    return ProductMediaItem(
      url: (json['url'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      isVideo: json['isVideo'] == true,
      durationLabel: (json['durationLabel'] ?? '').toString(),
    );
  }
}

class ProductBrandInfo {
  const ProductBrandInfo({
    required this.id,
    required this.name,
    this.logoUrl = '',
    this.isVerified = false,
    this.route = '',
  });

  final String id;
  final String name;
  final String logoUrl;
  final bool isVerified;
  final String route;

  BrandModel toBrandModel() => BrandModel(
        id: id,
        name: name,
        image: logoUrl,
        isFeatured: true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logoUrl': logoUrl,
        'isVerified': isVerified,
        'route': route,
      };

  factory ProductBrandInfo.fromJson(Map<String, dynamic> json) {
    return ProductBrandInfo(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      logoUrl: (json['logoUrl'] ?? '').toString(),
      isVerified: json['isVerified'] == true,
      route: (json['route'] ?? '').toString(),
    );
  }
}

class ProductDeliveryInfo {
  const ProductDeliveryInfo({
    required this.etaMinutes,
    this.freshnessTag = '',
    this.returnPolicy = '',
    this.coldChainFlag = false,
    this.deliveryBadgeLabel = '',
    this.lowStockPrefix = '',
    this.lowStockSuffix = '',
  });

  final int etaMinutes;
  final String freshnessTag;
  final String returnPolicy;
  final bool coldChainFlag;
  final String deliveryBadgeLabel;
  final String lowStockPrefix;
  final String lowStockSuffix;

  Map<String, dynamic> toJson() => {
        'etaMinutes': etaMinutes,
        'freshnessTag': freshnessTag,
        'returnPolicy': returnPolicy,
        'coldChainFlag': coldChainFlag,
        'deliveryBadgeLabel': deliveryBadgeLabel,
        'lowStockPrefix': lowStockPrefix,
        'lowStockSuffix': lowStockSuffix,
      };

  factory ProductDeliveryInfo.fromJson(Map<String, dynamic> json) {
    return ProductDeliveryInfo(
      etaMinutes: int.tryParse('${json['etaMinutes'] ?? 15}') ?? 15,
      freshnessTag: (json['freshnessTag'] ?? '').toString(),
      returnPolicy: (json['returnPolicy'] ?? '').toString(),
      coldChainFlag: json['coldChainFlag'] == true,
      deliveryBadgeLabel: (json['deliveryBadgeLabel'] ?? '').toString(),
      lowStockPrefix: (json['lowStockPrefix'] ?? '').toString(),
      lowStockSuffix: (json['lowStockSuffix'] ?? '').toString(),
    );
  }
}

class ProductVariantModel {
  const ProductVariantModel({
    required this.variantId,
    required this.skuCode,
    required this.unitMode,
    required this.displayLabel,
    this.subLabel = '',
    this.netQuantityValue = 1.0,
    this.netQuantityUnit = '',
    this.allowCustomStep = false,
    this.minQty = 1.0,
    this.maxQty = 10.0,
    this.qtyStep = 1.0,
    required this.price,
    required this.mrp,
    this.priorPrice30d,
    this.discountPercent = 0,
    this.unitSalePriceLabel = '',
    this.isBestValue = false,
    this.badgeText = '',
    this.stockCount = 0,
    this.inStock = true,
    this.lowStockThreshold = 5,
    this.variantImages = const [],
  });

  final String variantId;
  final String skuCode;
  final VariantUnitMode unitMode;
  final String displayLabel;
  final String subLabel;
  final double netQuantityValue;
  final String netQuantityUnit;
  final bool allowCustomStep;
  final double minQty;
  final double maxQty;
  final double qtyStep;
  final double price;
  final double mrp;
  final double? priorPrice30d;
  final int discountPercent;
  final String unitSalePriceLabel;
  final bool isBestValue;
  final String badgeText;
  final int stockCount;
  final bool inStock;
  final int lowStockThreshold;
  final List<String> variantImages;

  double get savings => mrp > price ? mrp - price : 0.0;

  bool get isLowStock =>
      inStock && stockCount > 0 && stockCount <= lowStockThreshold;

  static String formatAmount(double v) =>
      v == v.truncateToDouble() ? '${v.toInt()}' : v.toStringAsFixed(2);

  static String computeUnitPriceLabel({
    required double price,
    required double netQuantityValue,
    required String netQuantityUnit,
    String currencySymbol = '₹',
  }) {
    if (price <= 0 || netQuantityValue <= 0) return '';
    final unit = netQuantityUnit.trim().toLowerCase();
    if (unit == 'g') {
      final per100g = (price / netQuantityValue) * 100.0;
      return '$currencySymbol${per100g.toStringAsFixed(1)} / 100 g';
    }
    if (unit == 'kg') {
      final per100g = (price / (netQuantityValue * 1000.0)) * 100.0;
      return '$currencySymbol${per100g.toStringAsFixed(1)} / 100 g';
    }
    if (unit == 'ml') {
      final per100ml = (price / netQuantityValue) * 100.0;
      return '$currencySymbol${per100ml.toStringAsFixed(1)} / 100 ml';
    }
    if (unit == 'l') {
      final perL = price / netQuantityValue;
      return '$currencySymbol${perL.toStringAsFixed(1)} / L';
    }
    if (unit == 'pc' || unit == 'pcs') {
      final perPc = price / netQuantityValue;
      return '$currencySymbol${perPc.toStringAsFixed(0)} / pc';
    }
    return '';
  }

  String resolvedUnitPriceLabel({String currencySymbol = '₹'}) {
    if (unitSalePriceLabel.trim().isNotEmpty) return unitSalePriceLabel;
    return computeUnitPriceLabel(
      price: price,
      netQuantityValue: netQuantityValue,
      netQuantityUnit: netQuantityUnit,
      currencySymbol: currencySymbol,
    );
  }

  ProductVariantModel copyWith({
    String? variantId,
    String? skuCode,
    VariantUnitMode? unitMode,
    String? displayLabel,
    String? subLabel,
    double? netQuantityValue,
    String? netQuantityUnit,
    bool? allowCustomStep,
    double? minQty,
    double? maxQty,
    double? qtyStep,
    double? price,
    double? mrp,
    double? priorPrice30d,
    int? discountPercent,
    String? unitSalePriceLabel,
    bool? isBestValue,
    String? badgeText,
    int? stockCount,
    bool? inStock,
    int? lowStockThreshold,
    List<String>? variantImages,
  }) {
    return ProductVariantModel(
      variantId: variantId ?? this.variantId,
      skuCode: skuCode ?? this.skuCode,
      unitMode: unitMode ?? this.unitMode,
      displayLabel: displayLabel ?? this.displayLabel,
      subLabel: subLabel ?? this.subLabel,
      netQuantityValue: netQuantityValue ?? this.netQuantityValue,
      netQuantityUnit: netQuantityUnit ?? this.netQuantityUnit,
      allowCustomStep: allowCustomStep ?? this.allowCustomStep,
      minQty: minQty ?? this.minQty,
      maxQty: maxQty ?? this.maxQty,
      qtyStep: qtyStep ?? this.qtyStep,
      price: price ?? this.price,
      mrp: mrp ?? this.mrp,
      priorPrice30d: priorPrice30d ?? this.priorPrice30d,
      discountPercent: discountPercent ?? this.discountPercent,
      unitSalePriceLabel: unitSalePriceLabel ?? this.unitSalePriceLabel,
      isBestValue: isBestValue ?? this.isBestValue,
      badgeText: badgeText ?? this.badgeText,
      stockCount: stockCount ?? this.stockCount,
      inStock: inStock ?? this.inStock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      variantImages: variantImages ?? this.variantImages,
    );
  }

  Map<String, dynamic> toJson() => {
        'variantId': variantId,
        'skuCode': skuCode,
        'unitMode': unitMode.name,
        'displayLabel': displayLabel,
        'subLabel': subLabel,
        'netQuantityValue': netQuantityValue,
        'netQuantityUnit': netQuantityUnit,
        'allowCustomStep': allowCustomStep,
        'minQty': minQty,
        'maxQty': maxQty,
        'qtyStep': qtyStep,
        'price': price,
        'mrp': mrp,
        'priorPrice30d': priorPrice30d,
        'discountPercent': discountPercent,
        'unitSalePriceLabel': unitSalePriceLabel,
        'isBestValue': isBestValue,
        'badgeText': badgeText,
        'stockCount': stockCount,
        'inStock': inStock,
        'lowStockThreshold': lowStockThreshold,
        'variantImages': variantImages,
      };

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    final price = double.tryParse('${json['price'] ?? 0}') ?? 0.0;
    final mrp = double.tryParse('${json['mrp'] ?? price}') ?? price;
    final rawDisc = int.tryParse('${json['discountPercent'] ?? 0}') ?? 0;
    final computedDisc = rawDisc > 0
        ? rawDisc
        : (mrp > price && mrp > 0 ? (((mrp - price) / mrp) * 100).round() : 0);

    return ProductVariantModel(
      variantId: (json['variantId'] ?? json['id'] ?? '').toString(),
      skuCode: (json['skuCode'] ?? json['sku'] ?? '').toString(),
      unitMode: VariantUnitMode.parse(json['unitMode']),
      displayLabel: (json['displayLabel'] ?? json['label'] ?? '').toString(),
      subLabel: (json['subLabel'] ?? '').toString(),
      netQuantityValue:
          double.tryParse('${json['netQuantityValue'] ?? 1}') ?? 1.0,
      netQuantityUnit: (json['netQuantityUnit'] ?? '').toString(),
      allowCustomStep: json['allowCustomStep'] == true,
      minQty: double.tryParse('${json['minQty'] ?? 1}') ?? 1.0,
      maxQty: double.tryParse('${json['maxQty'] ?? 10}') ?? 10.0,
      qtyStep: double.tryParse('${json['qtyStep'] ?? 1}') ?? 1.0,
      price: price,
      mrp: mrp,
      priorPrice30d: json['priorPrice30d'] != null
          ? double.tryParse('${json['priorPrice30d']}')
          : null,
      discountPercent: computedDisc,
      unitSalePriceLabel: (json['unitSalePriceLabel'] ?? '').toString(),
      isBestValue: json['isBestValue'] == true,
      badgeText: (json['badgeText'] ?? '').toString(),
      stockCount: int.tryParse('${json['stockCount'] ?? 0}') ?? 0,
      inStock: json['inStock'] != false,
      lowStockThreshold: int.tryParse('${json['lowStockThreshold'] ?? 5}') ?? 5,
      variantImages: (json['variantImages'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class ProductOfferModel {
  const ProductOfferModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.code = '',
    this.badgeText = '',
    this.accentColor = const Color(0xFF0C831F),
  });

  final String id;
  final String title;
  final String subtitle;
  final String code;
  final String badgeText;
  final Color accentColor;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'code': code,
        'badgeText': badgeText,
        'accentHex': promoColorToHex(accentColor),
      };

  factory ProductOfferModel.fromJson(Map<String, dynamic> json) {
    return ProductOfferModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      badgeText: (json['badgeText'] ?? '').toString(),
      accentColor: parsePromoColor(
        json['accentHex'],
        const Color(0xFF0C831F),
      ),
    );
  }
}

class ProductTrustBadge {
  const ProductTrustBadge({
    required this.iconKey,
    required this.label,
  });

  final String iconKey;
  final String label;

  Map<String, dynamic> toJson() => {'iconKey': iconKey, 'label': label};

  factory ProductTrustBadge.fromJson(Map<String, dynamic> json) {
    return ProductTrustBadge(
      iconKey: (json['iconKey'] ?? 'verified').toString(),
      label: (json['label'] ?? '').toString(),
    );
  }
}

class ProductHighlightTile {
  const ProductHighlightTile({
    required this.iconKey,
    required this.label,
    required this.value,
  });

  final String iconKey;
  final String label;
  final String value;

  Map<String, dynamic> toJson() => {
        'iconKey': iconKey,
        'label': label,
        'value': value,
      };

  factory ProductHighlightTile.fromJson(Map<String, dynamic> json) {
    return ProductHighlightTile(
      iconKey: (json['iconKey'] ?? 'info').toString(),
      label: (json['label'] ?? '').toString(),
      value: (json['value'] ?? '').toString(),
    );
  }
}

class ProductInfoBlock {
  const ProductInfoBlock({
    required this.id,
    required this.type,
    required this.title,
    this.summary = '',
    this.bullets = const [],
    this.ingredientsList = const [],
    this.isDefaultExpanded = false,
  });

  final String id;
  final String type; // about | ingredients | nutrition | storage | compliance
  final String title;
  final String summary;
  final List<String> bullets;
  final List<String> ingredientsList;
  final bool isDefaultExpanded;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'summary': summary,
        'bullets': bullets,
        'ingredientsList': ingredientsList,
        'isDefaultExpanded': isDefaultExpanded,
      };

  factory ProductInfoBlock.fromJson(Map<String, dynamic> json) {
    return ProductInfoBlock(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'about').toString(),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      bullets: (json['bullets'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      ingredientsList: (json['ingredientsList'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      isDefaultExpanded: json['isDefaultExpanded'] == true,
    );
  }
}

class NutritionRowModel {
  const NutritionRowModel({
    required this.label,
    required this.per100,
    required this.perServe,
    this.rdaPercent,
    this.accentColor = const Color(0xFF0C831F),
  });

  final String label;
  final String per100;
  final String perServe;
  final double? rdaPercent;
  final Color accentColor;

  Map<String, dynamic> toJson() => {
        'label': label,
        'per100': per100,
        'perServe': perServe,
        'rdaPercent': rdaPercent,
        'accentHex': promoColorToHex(accentColor),
      };

  factory NutritionRowModel.fromJson(Map<String, dynamic> json) {
    return NutritionRowModel(
      label: (json['label'] ?? '').toString(),
      per100: (json['per100'] ?? '').toString(),
      perServe: (json['perServe'] ?? '').toString(),
      rdaPercent: json['rdaPercent'] != null
          ? double.tryParse('${json['rdaPercent']}')
          : null,
      accentColor: parsePromoColor(
        json['accentHex'],
        const Color(0xFF0C831F),
      ),
    );
  }
}

class NutritionPanelModel {
  const NutritionPanelModel({
    required this.basisLabel,
    required this.servingSize,
    required this.servingsPerPack,
    required this.rows,
    this.allergenContains = const [],
    this.allergenMayContain = const [],
  });

  final String basisLabel;
  final String servingSize;
  final String servingsPerPack;
  final List<NutritionRowModel> rows;
  final List<String> allergenContains;
  final List<String> allergenMayContain;

  Map<String, dynamic> toJson() => {
        'basisLabel': basisLabel,
        'servingSize': servingSize,
        'servingsPerPack': servingsPerPack,
        'rows': rows.map((e) => e.toJson()).toList(),
        'allergenContains': allergenContains,
        'allergenMayContain': allergenMayContain,
      };

  factory NutritionPanelModel.fromJson(Map<String, dynamic> json) {
    final rawRows = json['rows'] as List<dynamic>? ?? const [];
    return NutritionPanelModel(
      basisLabel: (json['basisLabel'] ?? '').toString(),
      servingSize: (json['servingSize'] ?? '').toString(),
      servingsPerPack: (json['servingsPerPack'] ?? '').toString(),
      rows: rawRows
          .whereType<Map>()
          .map((e) => NutritionRowModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      allergenContains: (json['allergenContains'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      allergenMayContain:
          (json['allergenMayContain'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
    );
  }
}

class ComplianceDetailsModel {
  const ComplianceDetailsModel({
    this.fssaiLicense = '',
    this.fssaiLogoUrl = '',
    this.manufacturerName = '',
    this.manufacturerAddress = '',
    this.marketerName = '',
    this.marketerAddress = '',
    this.importerName = '',
    this.importerAddress = '',
    this.countryOfOrigin = '',
    this.mfgOrPackedDate = '',
    this.expiryOrUseByDate = '',
    this.shelfLife = '',
    this.batchCode = '',
    this.netQuantityDeclared = '',
    this.consumerCareInfo = '',
    this.instructionsForUse = '',
    this.disclaimer = '',
  });

  final String fssaiLicense;
  final String fssaiLogoUrl;
  final String manufacturerName;
  final String manufacturerAddress;
  final String marketerName;
  final String marketerAddress;
  final String importerName;
  final String importerAddress;
  final String countryOfOrigin;
  final String mfgOrPackedDate;
  final String expiryOrUseByDate;
  final String shelfLife;
  final String batchCode;
  final String netQuantityDeclared;
  final String consumerCareInfo;
  final String instructionsForUse;
  final String disclaimer;

  Map<String, dynamic> toJson() => {
        'fssaiLicense': fssaiLicense,
        'fssaiLogoUrl': fssaiLogoUrl,
        'manufacturerName': manufacturerName,
        'manufacturerAddress': manufacturerAddress,
        'marketerName': marketerName,
        'marketerAddress': marketerAddress,
        'importerName': importerName,
        'importerAddress': importerAddress,
        'countryOfOrigin': countryOfOrigin,
        'mfgOrPackedDate': mfgOrPackedDate,
        'expiryOrUseByDate': expiryOrUseByDate,
        'shelfLife': shelfLife,
        'batchCode': batchCode,
        'netQuantityDeclared': netQuantityDeclared,
        'consumerCareInfo': consumerCareInfo,
        'instructionsForUse': instructionsForUse,
        'disclaimer': disclaimer,
      };

  factory ComplianceDetailsModel.fromJson(Map<String, dynamic> json) {
    String s(String k) => (json[k] ?? '').toString();
    return ComplianceDetailsModel(
      fssaiLicense: s('fssaiLicense'),
      fssaiLogoUrl: s('fssaiLogoUrl'),
      manufacturerName: s('manufacturerName'),
      manufacturerAddress: s('manufacturerAddress'),
      marketerName: s('marketerName'),
      marketerAddress: s('marketerAddress'),
      importerName: s('importerName'),
      importerAddress: s('importerAddress'),
      countryOfOrigin: s('countryOfOrigin'),
      mfgOrPackedDate: s('mfgOrPackedDate'),
      expiryOrUseByDate: s('expiryOrUseByDate'),
      shelfLife: s('shelfLife'),
      batchCode: s('batchCode'),
      netQuantityDeclared: s('netQuantityDeclared'),
      consumerCareInfo: s('consumerCareInfo'),
      instructionsForUse: s('instructionsForUse'),
      disclaimer: s('disclaimer'),
    );
  }
}

class ProductBundleOffer {
  const ProductBundleOffer({
    required this.bundleId,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.bundlePrice,
    required this.originalTotal,
    required this.items,
  });

  final String bundleId;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final double bundlePrice;
  final double originalTotal;
  final List<ProductModel> items;

  double get savings =>
      originalTotal > bundlePrice ? originalTotal - bundlePrice : 0.0;

  factory ProductBundleOffer.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ProductBundleOffer(
      bundleId: (json['bundleId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      ctaLabel: (json['ctaLabel'] ?? '').toString(),
      bundlePrice: double.tryParse('${json['bundlePrice'] ?? 0}') ?? 0.0,
      originalTotal: double.tryParse('${json['originalTotal'] ?? 0}') ?? 0.0,
      items: rawItems
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class PdpLayoutSection {
  const PdpLayoutSection({
    required this.sectionKey,
    this.title = '',
    this.subtitle = '',
    this.ctaLabel = '',
    this.ctaRoute = '',
    this.visible = true,
    this.order = 0,
    this.styleConfig = const {},
  });

  final String sectionKey;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String ctaRoute;
  final bool visible;
  final int order;
  final Map<String, dynamic> styleConfig;

  Map<String, dynamic> toJson() => {
        'sectionKey': sectionKey,
        'title': title,
        'subtitle': subtitle,
        'ctaLabel': ctaLabel,
        'ctaRoute': ctaRoute,
        'visible': visible,
        'order': order,
        'styleConfig': styleConfig,
      };

  factory PdpLayoutSection.fromJson(Map<String, dynamic> json) {
    return PdpLayoutSection(
      sectionKey: (json['sectionKey'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      ctaLabel: (json['ctaLabel'] ?? '').toString(),
      ctaRoute: (json['ctaRoute'] ?? '').toString(),
      visible: json['visible'] != false,
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
      styleConfig: json['styleConfig'] is Map
          ? Map<String, dynamic>.from(json['styleConfig'] as Map)
          : const {},
    );
  }
}

class PdpUiLabels {
  const PdpUiLabels({
    required this.offSuffix,
    required this.mrpPrefix,
    required this.savePrefix,
    required this.priorLowPrefix,
    required this.inclusiveTaxesLabel,
    required this.ratingsSuffix,
    required this.inCartSuffix,
    required this.notifyMeLabel,
    required this.notifiedLabel,
    required this.outOfStockLabel,
    required this.seeSimilarLabel,
    required this.addToCartLabel,
    required this.viewCartLabel,
    required this.addCtaLabel,
    required this.highlightsTitle,
    required this.per100Header,
    required this.perServeHeader,
    required this.rdaHeader,
    required this.servingLabel,
    required this.containsLabel,
    required this.mayContainLabel,
    required this.writeReviewLabel,
    required this.submitReviewLabel,
    required this.rateProductLabel,
    required this.reviewHintLabel,
    required this.addPhotoLabel,
    required this.verifiedBuyerLabel,
    required this.boughtPrefix,
    required this.helpfulLabel,
    required this.noReviewsYetLabel,
    required this.noReviewsInviteLabel,
    required this.exploreBrandPrefix,
    required this.copyLabel,
    required this.copiedToastSuffix,
    required this.shareTooltip,
    required this.wishlistTooltip,
    required this.fssaiLicenseLabel,
    required this.manufacturerLabel,
    required this.marketerLabel,
    required this.importerLabel,
    required this.originLabel,
    required this.packedDateLabel,
    required this.expiryDateLabel,
    required this.shelfLifeLabel,
    required this.batchCodeLabel,
    required this.netQtyLabel,
    required this.consumerCareLabel,
    required this.usageInstructionsLabel,
    required this.unitModeLabels,
  });

  final String offSuffix;
  final String mrpPrefix;
  final String savePrefix;
  final String priorLowPrefix;
  final String inclusiveTaxesLabel;
  final String ratingsSuffix;
  final String inCartSuffix;
  final String notifyMeLabel;
  final String notifiedLabel;
  final String outOfStockLabel;
  final String seeSimilarLabel;
  final String addToCartLabel;
  final String viewCartLabel;
  final String addCtaLabel;
  final String highlightsTitle;
  final String per100Header;
  final String perServeHeader;
  final String rdaHeader;
  final String servingLabel;
  final String containsLabel;
  final String mayContainLabel;
  final String writeReviewLabel;
  final String submitReviewLabel;
  final String rateProductLabel;
  final String reviewHintLabel;
  final String addPhotoLabel;
  final String verifiedBuyerLabel;
  final String boughtPrefix;
  final String helpfulLabel;
  final String noReviewsYetLabel;
  final String noReviewsInviteLabel;
  final String exploreBrandPrefix;
  final String copyLabel;
  final String copiedToastSuffix;
  final String shareTooltip;
  final String wishlistTooltip;
  final String fssaiLicenseLabel;
  final String manufacturerLabel;
  final String marketerLabel;
  final String importerLabel;
  final String originLabel;
  final String packedDateLabel;
  final String expiryDateLabel;
  final String shelfLifeLabel;
  final String batchCodeLabel;
  final String netQtyLabel;
  final String consumerCareLabel;
  final String usageInstructionsLabel;
  final Map<String, String> unitModeLabels;

  static const PdpUiLabels empty = PdpUiLabels(
    offSuffix: '',
    mrpPrefix: '',
    savePrefix: '',
    priorLowPrefix: '',
    inclusiveTaxesLabel: '',
    ratingsSuffix: '',
    inCartSuffix: '',
    notifyMeLabel: '',
    notifiedLabel: '',
    outOfStockLabel: '',
    seeSimilarLabel: '',
    addToCartLabel: '',
    viewCartLabel: '',
    addCtaLabel: '',
    highlightsTitle: '',
    per100Header: '',
    perServeHeader: '',
    rdaHeader: '',
    servingLabel: '',
    containsLabel: '',
    mayContainLabel: '',
    writeReviewLabel: '',
    submitReviewLabel: '',
    rateProductLabel: '',
    reviewHintLabel: '',
    addPhotoLabel: '',
    verifiedBuyerLabel: '',
    boughtPrefix: '',
    helpfulLabel: '',
    noReviewsYetLabel: '',
    noReviewsInviteLabel: '',
    exploreBrandPrefix: '',
    copyLabel: '',
    copiedToastSuffix: '',
    shareTooltip: '',
    wishlistTooltip: '',
    fssaiLicenseLabel: '',
    manufacturerLabel: '',
    marketerLabel: '',
    importerLabel: '',
    originLabel: '',
    packedDateLabel: '',
    expiryDateLabel: '',
    shelfLifeLabel: '',
    batchCodeLabel: '',
    netQtyLabel: '',
    consumerCareLabel: '',
    usageInstructionsLabel: '',
    unitModeLabels: {},
  );

  factory PdpUiLabels.fromJson(Map<String, dynamic> json) {
    String s(String k) => (json[k] ?? '').toString();
    final rawModes = json['unitModeLabels'];
    final modeMap = <String, String>{};
    if (rawModes is Map) {
      for (final e in rawModes.entries) {
        modeMap[e.key.toString()] = e.value.toString();
      }
    }
    return PdpUiLabels(
      offSuffix: s('offSuffix'),
      mrpPrefix: s('mrpPrefix'),
      savePrefix: s('savePrefix'),
      priorLowPrefix: s('priorLowPrefix'),
      inclusiveTaxesLabel: s('inclusiveTaxesLabel'),
      ratingsSuffix: s('ratingsSuffix'),
      inCartSuffix: s('inCartSuffix'),
      notifyMeLabel: s('notifyMeLabel'),
      notifiedLabel: s('notifiedLabel'),
      outOfStockLabel: s('outOfStockLabel'),
      seeSimilarLabel: s('seeSimilarLabel'),
      addToCartLabel: s('addToCartLabel'),
      viewCartLabel: s('viewCartLabel'),
      addCtaLabel: s('addCtaLabel'),
      highlightsTitle: s('highlightsTitle'),
      per100Header: s('per100Header'),
      perServeHeader: s('perServeHeader'),
      rdaHeader: s('rdaHeader'),
      servingLabel: s('servingLabel'),
      containsLabel: s('containsLabel'),
      mayContainLabel: s('mayContainLabel'),
      writeReviewLabel: s('writeReviewLabel'),
      submitReviewLabel: s('submitReviewLabel'),
      rateProductLabel: s('rateProductLabel'),
      reviewHintLabel: s('reviewHintLabel'),
      addPhotoLabel: s('addPhotoLabel'),
      verifiedBuyerLabel: s('verifiedBuyerLabel'),
      boughtPrefix: s('boughtPrefix'),
      helpfulLabel: s('helpfulLabel'),
      noReviewsYetLabel: s('noReviewsYetLabel'),
      noReviewsInviteLabel: s('noReviewsInviteLabel'),
      exploreBrandPrefix: s('exploreBrandPrefix'),
      copyLabel: s('copyLabel'),
      copiedToastSuffix: s('copiedToastSuffix'),
      shareTooltip: s('shareTooltip'),
      wishlistTooltip: s('wishlistTooltip'),
      fssaiLicenseLabel: s('fssaiLicenseLabel'),
      manufacturerLabel: s('manufacturerLabel'),
      marketerLabel: s('marketerLabel'),
      importerLabel: s('importerLabel'),
      originLabel: s('originLabel'),
      packedDateLabel: s('packedDateLabel'),
      expiryDateLabel: s('expiryDateLabel'),
      shelfLifeLabel: s('shelfLifeLabel'),
      batchCodeLabel: s('batchCodeLabel'),
      netQtyLabel: s('netQtyLabel'),
      consumerCareLabel: s('consumerCareLabel'),
      usageInstructionsLabel: s('usageInstructionsLabel'),
      unitModeLabels: modeMap,
    );
  }
}

class ProductDetailModel {
  const ProductDetailModel({
    required this.id,
    required this.slug,
    required this.categoryId,
    required this.categoryName,
    required this.brand,
    required this.sellerLabel,
    required this.title,
    required this.subtitle,
    required this.dietType,
    required this.mediaGallery,
    required this.ratingSummary,
    required this.deliveryInfo,
    required this.variants,
    this.offers = const [],
    this.trustBadges = const [],
    this.highlights = const [],
    this.infoBlocks = const [],
    this.nutritionPanel,
    this.complianceDetails,
    this.isWishlisted = false,
    this.bundleOffer,
    this.layoutSections = const [],
    this.heroBadgeText = '',
    this.uiLabels = PdpUiLabels.empty,
  });

  final String id;
  final String slug;
  final String categoryId;
  final String categoryName;
  final ProductBrandInfo brand;
  final String sellerLabel;
  final String title;
  final String subtitle;
  final ProductDietType dietType;
  final List<ProductMediaItem> mediaGallery;
  final ProductReviewsSummary ratingSummary;
  final ProductDeliveryInfo deliveryInfo;
  final List<ProductVariantModel> variants;
  final List<ProductOfferModel> offers;
  final List<ProductTrustBadge> trustBadges;
  final List<ProductHighlightTile> highlights;
  final List<ProductInfoBlock> infoBlocks;
  final NutritionPanelModel? nutritionPanel;
  final ComplianceDetailsModel? complianceDetails;
  final bool isWishlisted;
  final ProductBundleOffer? bundleOffer;
  final List<PdpLayoutSection> layoutSections;
  final String heroBadgeText;
  final PdpUiLabels uiLabels;

  List<PdpLayoutSection> get orderedVisibleSections {
    final visible = layoutSections.where((s) => s.visible).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return visible;
  }

  ProductDetailModel copyWith({
    String? id,
    String? slug,
    String? categoryId,
    String? categoryName,
    ProductBrandInfo? brand,
    String? sellerLabel,
    String? title,
    String? subtitle,
    ProductDietType? dietType,
    List<ProductMediaItem>? mediaGallery,
    ProductReviewsSummary? ratingSummary,
    ProductDeliveryInfo? deliveryInfo,
    List<ProductVariantModel>? variants,
    List<ProductOfferModel>? offers,
    List<ProductTrustBadge>? trustBadges,
    List<ProductHighlightTile>? highlights,
    List<ProductInfoBlock>? infoBlocks,
    NutritionPanelModel? nutritionPanel,
    ComplianceDetailsModel? complianceDetails,
    bool? isWishlisted,
    ProductBundleOffer? bundleOffer,
    List<PdpLayoutSection>? layoutSections,
    String? heroBadgeText,
    PdpUiLabels? uiLabels,
  }) {
    return ProductDetailModel(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      brand: brand ?? this.brand,
      sellerLabel: sellerLabel ?? this.sellerLabel,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      dietType: dietType ?? this.dietType,
      mediaGallery: mediaGallery ?? this.mediaGallery,
      ratingSummary: ratingSummary ?? this.ratingSummary,
      deliveryInfo: deliveryInfo ?? this.deliveryInfo,
      variants: variants ?? this.variants,
      offers: offers ?? this.offers,
      trustBadges: trustBadges ?? this.trustBadges,
      highlights: highlights ?? this.highlights,
      infoBlocks: infoBlocks ?? this.infoBlocks,
      nutritionPanel: nutritionPanel ?? this.nutritionPanel,
      complianceDetails: complianceDetails ?? this.complianceDetails,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      bundleOffer: bundleOffer ?? this.bundleOffer,
      layoutSections: layoutSections ?? this.layoutSections,
      heroBadgeText: heroBadgeText ?? this.heroBadgeText,
      uiLabels: uiLabels ?? this.uiLabels,
    );
  }

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['mediaGallery'] as List<dynamic>? ?? const [];
    final rawVariants = json['variants'] as List<dynamic>? ?? const [];
    final rawOffers = json['offers'] as List<dynamic>? ?? const [];
    final rawTrust = json['trustBadges'] as List<dynamic>? ?? const [];
    final rawHighlights = json['highlights'] as List<dynamic>? ?? const [];
    final rawInfo = json['infoBlocks'] as List<dynamic>? ?? const [];
    final rawLayout = json['layoutSections'] as List<dynamic>? ?? const [];

    return ProductDetailModel(
      id: (json['id'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? '').toString(),
      categoryName: (json['categoryName'] ?? '').toString(),
      brand: json['brand'] is Map
          ? ProductBrandInfo.fromJson(
              Map<String, dynamic>.from(json['brand'] as Map),
            )
          : const ProductBrandInfo(id: '', name: ''),
      sellerLabel: (json['sellerLabel'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      dietType: ProductDietType.parse(json['dietType']),
      mediaGallery: rawMedia
          .whereType<Map>()
          .map((e) => ProductMediaItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      ratingSummary: json['ratingSummary'] is Map
          ? ProductReviewsSummary.fromJson(
              Map<String, dynamic>.from(json['ratingSummary'] as Map),
            )
          : ProductReviewsSummary.empty,
      deliveryInfo: json['deliveryInfo'] is Map
          ? ProductDeliveryInfo.fromJson(
              Map<String, dynamic>.from(json['deliveryInfo'] as Map),
            )
          : const ProductDeliveryInfo(etaMinutes: 15),
      variants: rawVariants
          .whereType<Map>()
          .map(
            (e) => ProductVariantModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      offers: rawOffers
          .whereType<Map>()
          .map((e) => ProductOfferModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      trustBadges: rawTrust
          .whereType<Map>()
          .map((e) => ProductTrustBadge.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      highlights: rawHighlights
          .whereType<Map>()
          .map(
            (e) => ProductHighlightTile.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      infoBlocks: rawInfo
          .whereType<Map>()
          .map((e) => ProductInfoBlock.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      nutritionPanel: json['nutritionPanel'] is Map
          ? NutritionPanelModel.fromJson(
              Map<String, dynamic>.from(json['nutritionPanel'] as Map),
            )
          : null,
      complianceDetails: json['complianceDetails'] is Map
          ? ComplianceDetailsModel.fromJson(
              Map<String, dynamic>.from(json['complianceDetails'] as Map),
            )
          : null,
      isWishlisted: json['isWishlisted'] == true,
      bundleOffer: json['bundleOffer'] is Map
          ? ProductBundleOffer.fromJson(
              Map<String, dynamic>.from(json['bundleOffer'] as Map),
            )
          : null,
      layoutSections: rawLayout
          .whereType<Map>()
          .map((e) => PdpLayoutSection.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      heroBadgeText: (json['heroBadgeText'] ?? '').toString(),
      uiLabels: json['uiLabels'] is Map
          ? PdpUiLabels.fromJson(
              Map<String, dynamic>.from(json['uiLabels'] as Map),
            )
          : PdpUiLabels.empty,
    );
  }
}
