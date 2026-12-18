import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:flutter/material.dart';

IconData resolveShowcaseIconKey(String key) {
  switch (key.toLowerCase().trim()) {
    case 'fastfood':
      return Icons.fastfood_outlined;
    case 'local_drink':
      return Icons.local_drink_outlined;
    case 'breakfast_dining':
      return Icons.breakfast_dining_outlined;
    case 'cookie':
      return Icons.cookie_outlined;
    case 'eco':
      return Icons.eco_outlined;
    case 'rice_bowl':
      return Icons.rice_bowl_outlined;
    case 'water_drop':
      return Icons.water_drop_outlined;
    case 'egg':
      return Icons.egg_outlined;
    case 'grain':
      return Icons.grain_outlined;
    case 'set_meal':
      return Icons.set_meal_outlined;
    case 'kitchen':
      return Icons.kitchen_outlined;
    case 'cake':
      return Icons.cake_outlined;
    case 'coffee':
      return Icons.coffee_outlined;
    case 'soap':
      return Icons.soap_outlined;
    case 'face_retouching_natural':
      return Icons.face_retouching_natural_outlined;
    case 'spa':
      return Icons.spa_outlined;
    case 'brush':
      return Icons.brush_outlined;
    case 'health_and_safety':
      return Icons.health_and_safety_outlined;
    case 'child_care':
      return Icons.child_care_outlined;
    case 'medical_services':
      return Icons.medical_services_outlined;
    case 'favorite_border':
      return Icons.favorite_border_rounded;
    case 'home':
      return Icons.home_outlined;
    case 'cleaning_services':
      return Icons.cleaning_services_outlined;
    case 'devices_other':
      return Icons.devices_other_outlined;
    case 'edit':
      return Icons.edit_outlined;
    case 'ac_unit':
      return Icons.ac_unit_rounded;
    case 'luggage':
      return Icons.luggage_outlined;
    case 'camera_alt':
      return Icons.camera_alt_outlined;
    case 'sports_basketball':
      return Icons.sports_basketball_outlined;
    case 'self_improvement':
      return Icons.self_improvement_outlined;
    case 'pets':
      return Icons.pets_outlined;
    case 'checkroom':
      return Icons.checkroom_outlined;
    case 'toys':
      return Icons.toys_outlined;
    case 'menu_book':
      return Icons.menu_book_outlined;
    case 'local_pharmacy':
      return Icons.local_pharmacy_outlined;
    case 'card_giftcard':
      return Icons.card_giftcard_outlined;
    case 'diamond':
      return Icons.diamond_outlined;
    default:
      return Icons.category_outlined;
  }
}

class BestsellerCollageItem {
  const BestsellerCollageItem({
    required this.title,
    required this.moreLabel,
    required this.images,
    this.categoryId,
    this.fallbackIconKey = 'local_grocery_store',
    this.fallbackIcon = Icons.local_grocery_store_outlined,
  });

  final String title;
  final String moreLabel;
  final List<String> images;
  final String? categoryId;
  final String fallbackIconKey;
  final IconData fallbackIcon;

  factory BestsellerCollageItem.fromJson(Map<String, dynamic> json) {
    final iconKey = (json['fallbackIconKey'] ?? 'local_grocery_store').toString();
    final rawImages = json['images'] as List<dynamic>? ?? const [];
    return BestsellerCollageItem(
      title: (json['title'] ?? '').toString(),
      moreLabel: (json['moreLabel'] ?? '').toString(),
      images: rawImages.map((e) => e.toString()).toList(),
      categoryId: json['categoryId']?.toString(),
      fallbackIconKey: iconKey,
      fallbackIcon: resolveShowcaseIconKey(iconKey),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'moreLabel': moreLabel,
        'images': images,
        if (categoryId != null) 'categoryId': categoryId,
        'fallbackIconKey': fallbackIconKey,
      };
}

class HomeShowcaseCategoryItem {
  const HomeShowcaseCategoryItem({
    required this.title,
    required this.imageUrl,
    this.categoryId,
    this.fallbackIconKey = 'category',
    this.fallbackIcon = Icons.category_outlined,
  });

  final String title;
  final String imageUrl;
  final String? categoryId;
  final String fallbackIconKey;
  final IconData fallbackIcon;

  factory HomeShowcaseCategoryItem.fromJson(Map<String, dynamic> json) {
    final iconKey = (json['fallbackIconKey'] ?? 'category').toString();
    return HomeShowcaseCategoryItem(
      title: (json['title'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      categoryId: json['categoryId']?.toString(),
      fallbackIconKey: iconKey,
      fallbackIcon: resolveShowcaseIconKey(iconKey),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'imageUrl': imageUrl,
        if (categoryId != null) 'categoryId': categoryId,
        'fallbackIconKey': fallbackIconKey,
      };
}

class PastelStoreItem {
  const PastelStoreItem({
    required this.title,
    required this.backgroundColor,
    required this.imageUrl,
    this.categoryId,
    this.fallbackIconKey = 'storefront',
    this.fallbackIcon = Icons.storefront_outlined,
  });

  final String title;
  final Color backgroundColor;
  final String imageUrl;
  final String? categoryId;
  final String fallbackIconKey;
  final IconData fallbackIcon;

  factory PastelStoreItem.fromJson(Map<String, dynamic> json) {
    final iconKey = (json['fallbackIconKey'] ?? 'storefront').toString();
    return PastelStoreItem(
      title: (json['title'] ?? '').toString(),
      backgroundColor: parsePromoColor(
        json['backgroundColor'],
        const Color(0xFFE4F2FC),
      ),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      categoryId: json['categoryId']?.toString(),
      fallbackIconKey: iconKey,
      fallbackIcon: resolveShowcaseIconKey(iconKey),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'backgroundColor': promoColorToHex(backgroundColor),
        'imageUrl': imageUrl,
        if (categoryId != null) 'categoryId': categoryId,
        'fallbackIconKey': fallbackIconKey,
      };
}

class PopularCuisineItem {
  const PopularCuisineItem({
    required this.title,
    required this.imageUrl,
    this.categoryId,
  });

  final String title;
  final String imageUrl;
  final String? categoryId;

  factory PopularCuisineItem.fromJson(Map<String, dynamic> json) {
    return PopularCuisineItem(
      title: (json['title'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      categoryId: json['categoryId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'imageUrl': imageUrl,
        if (categoryId != null) 'categoryId': categoryId,
      };
}

class TrendingDishItem {
  const TrendingDishItem({
    required this.id,
    required this.title,
    required this.mrp,
    required this.offerPrice,
    required this.rating,
    required this.reviewCountLabel,
    required this.restaurantName,
    required this.imageUrl,
    this.isVeg = true,
  });

  final String id;
  final String title;
  final double mrp;
  final double offerPrice;
  final double rating;
  final String reviewCountLabel;
  final String restaurantName;
  final String imageUrl;
  final bool isVeg;

  factory TrendingDishItem.fromJson(Map<String, dynamic> json) {
    return TrendingDishItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      offerPrice: (json['offerPrice'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCountLabel: (json['reviewCountLabel'] ?? '').toString(),
      restaurantName: (json['restaurantName'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      isVeg: json['isVeg'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mrp': mrp,
        'offerPrice': offerPrice,
        'rating': rating,
        'reviewCountLabel': reviewCountLabel,
        'restaurantName': restaurantName,
        'imageUrl': imageUrl,
        'isVeg': isVeg,
      };

  ProductModel toProductModel() {
    return ProductModel(
      id: id,
      title: title,
      stock: 50,
      price: mrp,
      salePrice: offerPrice,
      thumbnail: imageUrl,
      images: [imageUrl],
      productType: 'single',
      brand: BrandModel(
        id: 'store_${restaurantName.toLowerCase().replaceAll(' ', '_')}',
        name: restaurantName,
        image: '',
        isFeatured: true,
      ),
      description:
          '$title freshly prepared by $restaurantName and delivered fast.',
    );
  }
}

class HomeCategoryGridGroup {
  const HomeCategoryGridGroup({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<HomeShowcaseCategoryItem> items;

  factory HomeCategoryGridGroup.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return HomeCategoryGridGroup(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      items: rawItems
          .whereType<Map>()
          .map((e) => HomeShowcaseCategoryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'items': items.map((e) => e.toJson()).toList(),
      };
}

class HomeStoreGridGroup {
  const HomeStoreGridGroup({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<PastelStoreItem> items;

  factory HomeStoreGridGroup.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return HomeStoreGridGroup(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      items: rawItems
          .whereType<Map>()
          .map((e) => PastelStoreItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'items': items.map((e) => e.toJson()).toList(),
      };
}

/// Complete Server-Driven UI payload for the Home screen storefront sections.
class HomeFeedModel {
  const HomeFeedModel({
    required this.bestsellersTitle,
    required this.bestsellers,
    required this.popularCuisinesTitle,
    required this.popularCuisines,
    required this.trendingDishesTitle,
    required this.trendingDishes,
    required this.categoryGridGroups,
    required this.storeGridGroups,
  });

  final String bestsellersTitle;
  final List<BestsellerCollageItem> bestsellers;
  final String popularCuisinesTitle;
  final List<PopularCuisineItem> popularCuisines;
  final String trendingDishesTitle;
  final List<TrendingDishItem> trendingDishes;
  final List<HomeCategoryGridGroup> categoryGridGroups;
  final List<HomeStoreGridGroup> storeGridGroups;

  static const HomeFeedModel empty = HomeFeedModel(
    bestsellersTitle: 'Bestsellers',
    bestsellers: [],
    popularCuisinesTitle: 'Popular Cuisines',
    popularCuisines: [],
    trendingDishesTitle: 'Trending dishes near you',
    trendingDishes: [],
    categoryGridGroups: [],
    storeGridGroups: [],
  );

  bool get isCompletelyEmpty =>
      bestsellers.isEmpty &&
      popularCuisines.isEmpty &&
      trendingDishes.isEmpty &&
      categoryGridGroups.isEmpty &&
      storeGridGroups.isEmpty;

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    final rawBestsellers = json['bestsellers'] as List<dynamic>? ?? const [];
    final rawCuisines = json['popularCuisines'] as List<dynamic>? ?? const [];
    final rawTrending = json['trendingDishes'] as List<dynamic>? ?? const [];
    final rawCatGroups = json['categoryGridGroups'] as List<dynamic>? ?? const [];
    final rawStoreGroups = json['storeGridGroups'] as List<dynamic>? ?? const [];

    return HomeFeedModel(
      bestsellersTitle: (json['bestsellersTitle'] ?? 'Bestsellers').toString(),
      bestsellers: rawBestsellers
          .whereType<Map>()
          .map((e) => BestsellerCollageItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      popularCuisinesTitle:
          (json['popularCuisinesTitle'] ?? 'Popular Cuisines').toString(),
      popularCuisines: rawCuisines
          .whereType<Map>()
          .map((e) => PopularCuisineItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      trendingDishesTitle:
          (json['trendingDishesTitle'] ?? 'Trending dishes near you')
              .toString(),
      trendingDishes: rawTrending
          .whereType<Map>()
          .map((e) => TrendingDishItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      categoryGridGroups: rawCatGroups
          .whereType<Map>()
          .map((e) => HomeCategoryGridGroup.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      storeGridGroups: rawStoreGroups
          .whereType<Map>()
          .map((e) => HomeStoreGridGroup.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'bestsellersTitle': bestsellersTitle,
        'bestsellers': bestsellers.map((e) => e.toJson()).toList(),
        'popularCuisinesTitle': popularCuisinesTitle,
        'popularCuisines': popularCuisines.map((e) => e.toJson()).toList(),
        'trendingDishesTitle': trendingDishesTitle,
        'trendingDishes': trendingDishes.map((e) => e.toJson()).toList(),
        'categoryGridGroups': categoryGridGroups.map((e) => e.toJson()).toList(),
        'storeGridGroups': storeGridGroups.map((e) => e.toJson()).toList(),
      };
}
