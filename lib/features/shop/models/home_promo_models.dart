import 'package:cartify/features/shop/models/category_model.dart';
import 'package:flutter/material.dart';

/// Parses hex (`#RRGGBB`, `#AARRGGBB`, `0xFF...`) or `rgba(r, g, b, a)` strings
/// into a [Color], falling back to [fallback] if parsing fails.
Color parsePromoColor(dynamic value, Color fallback) {
  if (value is Color) return value;
  if (value is int) return Color(value);
  if (value is! String) return fallback;

  final raw = value.trim();
  if (raw.isEmpty) return fallback;

  if (raw.startsWith('#')) {
    final hex = raw.substring(1);
    if (hex.length == 6) {
      final parsed = int.tryParse('FF$hex', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (hex.length == 8) {
      final parsed = int.tryParse(hex, radix: 16);
      if (parsed != null) return Color(parsed);
    }
  } else if (raw.toLowerCase().startsWith('0x')) {
    final parsed = int.tryParse(raw.substring(2), radix: 16);
    if (parsed != null) return Color(parsed);
  } else if (raw.toLowerCase().startsWith('rgba(') && raw.endsWith(')')) {
    final inner = raw.substring(5, raw.length - 1);
    final parts = inner.split(',').map((e) => e.trim()).toList();
    if (parts.length == 4) {
      final r = int.tryParse(parts[0]);
      final g = int.tryParse(parts[1]);
      final b = int.tryParse(parts[2]);
      final a = double.tryParse(parts[3]);
      if (r != null && g != null && b != null && a != null) {
        return Color.fromRGBO(
          r.clamp(0, 255),
          g.clamp(0, 255),
          b.clamp(0, 255),
          a.clamp(0.0, 1.0),
        );
      }
    }
  }

  return fallback;
}

/// Converts a [Color] to an `#AARRGGBB` hex string for API serialization.
String promoColorToHex(Color color) {
  final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return '#$argb';
}

/// Data-driven model for a tab inside [DynamicCategoryTabBar].
/// Links seamlessly with [CategoryModel] from Popular Categories while
/// supporting backend-driven icon keys, remote icon URLs, labels, and routes.
class HeaderTabModel {
  const HeaderTabModel({
    required this.id,
    required this.title,
    required this.iconKey,
    this.iconUrl,
    this.categoryId,
    this.isDefault = false,
    this.sortOrder = 0,
    this.badgeText,
    this.targetRoute,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String iconKey;
  final String? iconUrl;
  final String? categoryId;
  final bool isDefault;
  final int sortOrder;
  final String? badgeText;
  final String? targetRoute;
  final bool isActive;

  bool get isAllTab =>
      isDefault || id.toLowerCase() == 'all' || (categoryId == null || categoryId!.isEmpty);

  /// Maps an existing [CategoryModel] from Popular Categories into a [HeaderTabModel].
  factory HeaderTabModel.fromCategory(
    CategoryModel category, {
    String? overrideTitle,
    String? overrideIconKey,
    int sortOrder = 0,
  }) {
    return HeaderTabModel(
      id: category.id,
      title: overrideTitle ?? category.name,
      iconKey: overrideIconKey ?? inferIconKey(category.id, category.name),
      iconUrl: null,
      categoryId: category.id,
      isDefault: false,
      sortOrder: sortOrder,
      isActive: category.isActive,
    );
  }

  /// Infers a clean vector icon key from a category's ID or display name.
  static String inferIconKey(String id, String name) {
    final text = '$id $name'.toLowerCase();
    if (text == 'all' || text.contains('all_grid')) return 'all_grid';
    if (text.contains('fruit') || text.contains('veg')) return 'fruits_veg';
    if (text.contains('dairy') || text.contains('milk') || text.contains('egg')) {
      return 'dairy';
    }
    if (text.contains('bakery') || text.contains('bread') || text.contains('cake')) {
      return 'bakery';
    }
    if (text.contains('pantry') || text.contains('rice') || text.contains('grain')) {
      return 'pantry';
    }
    if (text.contains('beverage') ||
        text.contains('drink') ||
        text.contains('juice') ||
        text.contains('tea') ||
        text.contains('coffee')) {
      return 'beverages';
    }
    if (text.contains('snack') ||
        text.contains('nut') ||
        text.contains('chip')) {
      return 'snacks';
    }
    if (text.contains('spice') || text.contains('masala')) return 'spices';
    if (text.contains('household') || text.contains('clean')) return 'household';
    if (text.contains('offer') || text.contains('deal')) return 'offers';
    return 'category';
  }

  HeaderTabModel copyWith({
    String? id,
    String? title,
    String? iconKey,
    String? iconUrl,
    String? categoryId,
    bool? isDefault,
    int? sortOrder,
    String? badgeText,
    String? targetRoute,
    bool? isActive,
  }) {
    return HeaderTabModel(
      id: id ?? this.id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      iconUrl: iconUrl ?? this.iconUrl,
      categoryId: categoryId ?? this.categoryId,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
      badgeText: badgeText ?? this.badgeText,
      targetRoute: targetRoute ?? this.targetRoute,
      isActive: isActive ?? this.isActive,
    );
  }

  factory HeaderTabModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id'] ?? '').toString();
    final title = (json['title'] ?? json['name'] ?? '').toString();
    final iconKey = (json['iconKey'] ?? json['icon'] ?? '').toString();
    return HeaderTabModel(
      id: id,
      title: title,
      iconKey: iconKey.isNotEmpty ? iconKey : inferIconKey(id, title),
      iconUrl: json['iconUrl']?.toString(),
      categoryId: json['categoryId']?.toString(),
      isDefault: json['isDefault'] as bool? ?? (id == 'all'),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      badgeText: json['badgeText']?.toString(),
      targetRoute: json['targetRoute']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'iconKey': iconKey,
      if (iconUrl != null) 'iconUrl': iconUrl,
      if (categoryId != null) 'categoryId': categoryId,
      'isDefault': isDefault,
      'sortOrder': sortOrder,
      if (badgeText != null) 'badgeText': badgeText,
      if (targetRoute != null) 'targetRoute': targetRoute,
      'isActive': isActive,
    };
  }
}

/// Data-driven configuration for the crimson/magenta container,
/// hero greeting (`Welcome, foodie!`), and shared Bento card palette.
class HeroSectionConfig {
  const HeroSectionConfig({
    this.prefixText = 'Welcome,',
    this.highlightText = 'foodie!',
    this.prefixColor = const Color(0xFFFFFFFF),
    this.highlightColor = const Color(0xFFFFE135),
    this.containerGradientStart = const Color(0xFFD11157),
    this.containerGradientEnd = const Color(0xFFC60E50),
    this.cardBackgroundColor = const Color(0xFF96093E),
    this.bottomRadius = 24.0,
    this.prefixFontSize = 29.0,
    this.highlightFontSize = 32.0,
    this.highlightFontFamily = 'Kaushan Script',
  });

  final String prefixText;
  final String highlightText;
  final Color prefixColor;
  final Color highlightColor;
  final Color containerGradientStart;
  final Color containerGradientEnd;
  final Color cardBackgroundColor;
  final double bottomRadius;
  final double prefixFontSize;
  final double highlightFontSize;
  final String highlightFontFamily;

  static const HeroSectionConfig defaultConfig = HeroSectionConfig();

  HeroSectionConfig copyWith({
    String? prefixText,
    String? highlightText,
    Color? prefixColor,
    Color? highlightColor,
    Color? containerGradientStart,
    Color? containerGradientEnd,
    Color? cardBackgroundColor,
    double? bottomRadius,
    double? prefixFontSize,
    double? highlightFontSize,
    String? highlightFontFamily,
  }) {
    return HeroSectionConfig(
      prefixText: prefixText ?? this.prefixText,
      highlightText: highlightText ?? this.highlightText,
      prefixColor: prefixColor ?? this.prefixColor,
      highlightColor: highlightColor ?? this.highlightColor,
      containerGradientStart:
          containerGradientStart ?? this.containerGradientStart,
      containerGradientEnd: containerGradientEnd ?? this.containerGradientEnd,
      cardBackgroundColor: cardBackgroundColor ?? this.cardBackgroundColor,
      bottomRadius: bottomRadius ?? this.bottomRadius,
      prefixFontSize: prefixFontSize ?? this.prefixFontSize,
      highlightFontSize: highlightFontSize ?? this.highlightFontSize,
      highlightFontFamily: highlightFontFamily ?? this.highlightFontFamily,
    );
  }

  factory HeroSectionConfig.fromJson(Map<String, dynamic> json) {
    return HeroSectionConfig(
      prefixText: (json['prefixText'] ?? 'Welcome,').toString(),
      highlightText: (json['highlightText'] ?? 'foodie!').toString(),
      prefixColor: parsePromoColor(
        json['prefixColor'],
        const Color(0xFFFFFFFF),
      ),
      highlightColor: parsePromoColor(
        json['highlightColor'],
        const Color(0xFFFFE135),
      ),
      containerGradientStart: parsePromoColor(
        json['containerGradientStart'],
        const Color(0xFFD11157),
      ),
      containerGradientEnd: parsePromoColor(
        json['containerGradientEnd'],
        const Color(0xFFC60E50),
      ),
      cardBackgroundColor: parsePromoColor(
        json['cardBackgroundColor'],
        const Color(0xFF96093E),
      ),
      bottomRadius: (json['bottomRadius'] as num?)?.toDouble() ?? 24.0,
      prefixFontSize: (json['prefixFontSize'] as num?)?.toDouble() ?? 29.0,
      highlightFontSize:
          (json['highlightFontSize'] as num?)?.toDouble() ?? 32.0,
      highlightFontFamily:
          (json['highlightFontFamily'] ?? 'Kaushan Script').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prefixText': prefixText,
      'highlightText': highlightText,
      'prefixColor': promoColorToHex(prefixColor),
      'highlightColor': promoColorToHex(highlightColor),
      'containerGradientStart': promoColorToHex(containerGradientStart),
      'containerGradientEnd': promoColorToHex(containerGradientEnd),
      'cardBackgroundColor': promoColorToHex(cardBackgroundColor),
      'bottomRadius': bottomRadius,
      'prefixFontSize': prefixFontSize,
      'highlightFontSize': highlightFontSize,
      'highlightFontFamily': highlightFontFamily,
    };
  }
}

/// Placement slot inside the asymmetric 2-column Bento grid.
enum PromoBannerSlot {
  leftLarge,
  rightTop,
  rightBottom;

  static PromoBannerSlot fromString(dynamic raw) {
    final val = (raw ?? '').toString().toLowerCase().trim();
    switch (val) {
      case 'left_large':
      case 'leftlarge':
      case 'left':
        return PromoBannerSlot.leftLarge;
      case 'right_top':
      case 'righttop':
        return PromoBannerSlot.rightTop;
      case 'right_bottom':
      case 'rightbottom':
        return PromoBannerSlot.rightBottom;
      default:
        return PromoBannerSlot.leftLarge;
    }
  }
}

/// Data-driven Bento promotional banner card model.
class PromoBannerModel {
  const PromoBannerModel({
    required this.id,
    required this.slot,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.titleColor = const Color(0xFFFFE135),
    this.subtitleColor = const Color(0xEBFFFFFF),
    this.backgroundColor = const Color(0xFF96093E),
    this.badgeHighlightText,
    this.brandAccentText,
    this.fallbackIconKey = 'offer',
    this.isTransparentAsset = false,
    this.targetRoute,
    this.categoryId,
    this.offerId,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final PromoBannerSlot slot;
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color titleColor;
  final Color subtitleColor;
  final Color backgroundColor;
  final String? badgeHighlightText;
  final String? brandAccentText;
  final String fallbackIconKey;
  final bool isTransparentAsset;
  final String? targetRoute;
  final String? categoryId;
  final String? offerId;
  final int sortOrder;
  final bool isActive;

  PromoBannerModel copyWith({
    String? id,
    PromoBannerSlot? slot,
    String? title,
    String? subtitle,
    String? imageUrl,
    Color? titleColor,
    Color? subtitleColor,
    Color? backgroundColor,
    String? badgeHighlightText,
    String? brandAccentText,
    String? fallbackIconKey,
    bool? isTransparentAsset,
    String? targetRoute,
    String? categoryId,
    String? offerId,
    int? sortOrder,
    bool? isActive,
  }) {
    return PromoBannerModel(
      id: id ?? this.id,
      slot: slot ?? this.slot,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      titleColor: titleColor ?? this.titleColor,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      badgeHighlightText: badgeHighlightText ?? this.badgeHighlightText,
      brandAccentText: brandAccentText ?? this.brandAccentText,
      fallbackIconKey: fallbackIconKey ?? this.fallbackIconKey,
      isTransparentAsset: isTransparentAsset ?? this.isTransparentAsset,
      targetRoute: targetRoute ?? this.targetRoute,
      categoryId: categoryId ?? this.categoryId,
      offerId: offerId ?? this.offerId,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  factory PromoBannerModel.fromJson(Map<String, dynamic> json) {
    return PromoBannerModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      slot: PromoBannerSlot.fromString(json['slot']),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      titleColor: parsePromoColor(
        json['titleColor'],
        const Color(0xFFFFE135),
      ),
      subtitleColor: parsePromoColor(
        json['subtitleColor'],
        const Color(0xEBFFFFFF),
      ),
      backgroundColor: parsePromoColor(
        json['backgroundColor'],
        const Color(0xFF96093E),
      ),
      badgeHighlightText: json['badgeHighlightText']?.toString(),
      brandAccentText: json['brandAccentText']?.toString(),
      fallbackIconKey: (json['fallbackIconKey'] ?? 'offer').toString(),
      isTransparentAsset: json['isTransparentAsset'] as bool? ?? false,
      targetRoute: json['targetRoute']?.toString(),
      categoryId: json['categoryId']?.toString(),
      offerId: json['offerId']?.toString(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slot': slot.name,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'titleColor': promoColorToHex(titleColor),
      'subtitleColor': promoColorToHex(subtitleColor),
      'backgroundColor': promoColorToHex(backgroundColor),
      if (badgeHighlightText != null) 'badgeHighlightText': badgeHighlightText,
      if (brandAccentText != null) 'brandAccentText': brandAccentText,
      'fallbackIconKey': fallbackIconKey,
      'isTransparentAsset': isTransparentAsset,
      if (targetRoute != null) 'targetRoute': targetRoute,
      if (categoryId != null) 'categoryId': categoryId,
      if (offerId != null) 'offerId': offerId,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }
}

/// Complete dynamic configuration payload for the OjiKart top promo header.
class HomePromoConfig {
  const HomePromoConfig({
    required this.tabs,
    required this.heroConfig,
    required this.bentoBanners,
  });

  final List<HeaderTabModel> tabs;
  final HeroSectionConfig heroConfig;
  final List<PromoBannerModel> bentoBanners;

  factory HomePromoConfig.fromJson(Map<String, dynamic> json) {
    final rawTabs = json['tabs'] as List<dynamic>? ?? const [];
    final rawBanners = json['bentoBanners'] as List<dynamic>? ??
        json['banners'] as List<dynamic>? ??
        const [];
    final rawHero = json['heroConfig'] as Map<String, dynamic>? ??
        json['hero'] as Map<String, dynamic>? ??
        const <String, dynamic>{};

    return HomePromoConfig(
      tabs: rawTabs
          .whereType<Map>()
          .map((item) => HeaderTabModel.fromJson(Map<String, dynamic>.from(item)))
          .where((t) => t.isActive)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      heroConfig: HeroSectionConfig.fromJson(rawHero),
      bentoBanners: rawBanners
          .whereType<Map>()
          .map((item) => PromoBannerModel.fromJson(Map<String, dynamic>.from(item)))
          .where((b) => b.isActive)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tabs': tabs.map((t) => t.toJson()).toList(),
      'heroConfig': heroConfig.toJson(),
      'bentoBanners': bentoBanners.map((b) => b.toJson()).toList(),
    };
  }
}
