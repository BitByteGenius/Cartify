import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/controllers/product/product_controller.dart';
import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/screens/all_products/all_products.dart';
import 'package:cartify/features/shop/screens/sub_category/sub_categories.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BestsellerCollageItem {
  const BestsellerCollageItem({
    required this.title,
    required this.moreLabel,
    required this.images,
    this.fallbackIcon = Icons.local_grocery_store_outlined,
  });

  final String title;
  final String moreLabel;
  final List<String> images;
  final IconData fallbackIcon;
}

class HomeShowcaseCategoryItem {
  const HomeShowcaseCategoryItem({
    required this.title,
    required this.imageUrl,
    this.fallbackIcon = Icons.category_outlined,
  });

  final String title;
  final String imageUrl;
  final IconData fallbackIcon;
}

class PastelStoreItem {
  const PastelStoreItem({
    required this.title,
    required this.backgroundColor,
    required this.imageUrl,
    this.fallbackIcon = Icons.storefront_outlined,
  });

  final String title;
  final Color backgroundColor;
  final String imageUrl;
  final IconData fallbackIcon;
}

class PopularCuisineItem {
  const PopularCuisineItem({
    required this.title,
    required this.imageUrl,
  });

  final String title;
  final String imageUrl;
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
          '$title freshly prepared by $restaurantName and delivered hot via OjiKart Express.',
    );
  }
}

class HomeShowcaseData {
  HomeShowcaseData._();

  static const List<BestsellerCollageItem> bestsellers = [
    BestsellerCollageItem(
      title: 'Chips & Namkeen',
      moreLabel: '+344 more',
      fallbackIcon: Icons.fastfood_outlined,
      images: [
        'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1613919113640-25732ec5e61f?w=300&q=80&auto=format&fit=crop',
      ],
    ),
    BestsellerCollageItem(
      title: 'Drinks & Juices',
      moreLabel: '+176 more',
      fallbackIcon: Icons.local_drink_outlined,
      images: [
        'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1581636625402-29b2a704ef13?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=300&q=80&auto=format&fit=crop',
      ],
    ),
    BestsellerCollageItem(
      title: 'Dairy & Bread',
      moreLabel: '+17 more',
      fallbackIcon: Icons.breakfast_dining_outlined,
      images: [
        'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=300&q=80&auto=format&fit=crop',
      ],
    ),
    BestsellerCollageItem(
      title: 'Bakery & Biscuits',
      moreLabel: '+168 more',
      fallbackIcon: Icons.cookie_outlined,
      images: [
        'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1590080874088-eec64895b423?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1618923850107-d1a234d7a73a?w=300&q=80&auto=format&fit=crop',
      ],
    ),
    BestsellerCollageItem(
      title: 'Vegetables & Fruits',
      moreLabel: '+121 more',
      fallbackIcon: Icons.eco_outlined,
      images: [
        'https://images.unsplash.com/photo-1566385101042-1a0aa0c12e8c?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=300&q=80&auto=format&fit=crop',
      ],
    ),
    BestsellerCollageItem(
      title: 'Oil, Ghee & Masala',
      moreLabel: '+123 more',
      fallbackIcon: Icons.rice_bowl_outlined,
      images: [
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1532336414038-cf19250c5757?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=300&q=80&auto=format&fit=crop',
      ],
    ),
  ];

  static const List<HomeShowcaseCategoryItem> groceryKitchenItems = [
    HomeShowcaseCategoryItem(
      title: 'Vegetables & Fruits',
      imageUrl:
          'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.eco_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Atta, Rice & Dal',
      imageUrl:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.rice_bowl_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Oil, Ghee & Masala',
      imageUrl:
          'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.water_drop_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Dairy, Bread & Eggs',
      imageUrl:
          'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.egg_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Bakery & Biscuits',
      imageUrl:
          'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.cookie_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Dry Fruits & Cereals',
      imageUrl:
          'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.grain_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Chicken, Meat & Fish',
      imageUrl:
          'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.set_meal_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Kitchenware & Appliances',
      imageUrl:
          'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.kitchen_outlined,
    ),
  ];

  static const List<HomeShowcaseCategoryItem> snacksDrinksItems = [
    HomeShowcaseCategoryItem(
      title: 'Chips & Namkeen',
      imageUrl:
          'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.fastfood_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Sweets & Chocolates',
      imageUrl:
          'https://images.unsplash.com/photo-1511381939415-e44015466834?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.cake_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Drinks & Juices',
      imageUrl:
          'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.local_drink_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Tea, Coffee & Milk Drinks',
      imageUrl:
          'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.coffee_outlined,
    ),
  ];

  static const List<HomeShowcaseCategoryItem> beautyPersonalCareItems = [
    HomeShowcaseCategoryItem(
      title: 'Bath & Body',
      imageUrl:
          'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.soap_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Hair',
      imageUrl:
          'https://images.unsplash.com/photo-1526947425960-945c6e72858f?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.face_retouching_natural_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Skin & Face',
      imageUrl:
          'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.spa_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Beauty & Cosmetics',
      imageUrl:
          'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.brush_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Feminine Hygiene',
      imageUrl:
          'https://images.unsplash.com/photo-1583947215259-38e31be8751f?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.health_and_safety_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Baby Care',
      imageUrl:
          'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.child_care_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Health & Pharma',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.medical_services_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Sexual Wellness',
      imageUrl:
          'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.favorite_border_rounded,
    ),
  ];

  static const List<HomeShowcaseCategoryItem> householdEssentialsItems = [
    HomeShowcaseCategoryItem(
      title: 'Home & Lifestyle',
      imageUrl:
          'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.home_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Cleaners & Repellents',
      imageUrl:
          'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.cleaning_services_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Electronics',
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.devices_other_outlined,
    ),
    HomeShowcaseCategoryItem(
      title: 'Stationery & Games',
      imageUrl:
          'https://images.unsplash.com/photo-1513542789411-b6a5d4f31634?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.edit_outlined,
    ),
  ];

  static const List<PastelStoreItem> storesInSpotlight = [
    PastelStoreItem(
      title: 'Winter\nStore',
      backgroundColor: Color(0xFFE4F2FC),
      imageUrl:
          'https://images.unsplash.com/photo-1576871337622-98d48d1cf531?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.ac_unit_rounded,
    ),
    PastelStoreItem(
      title: 'Travel\nStore',
      backgroundColor: Color(0xFFDCF6E6),
      imageUrl:
          'https://images.unsplash.com/photo-1565026057447-bc90a3dceb87?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.luggage_outlined,
    ),
    PastelStoreItem(
      title: 'Hobby\nStore',
      backgroundColor: Color(0xFFF0E5FA),
      imageUrl:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.camera_alt_outlined,
    ),
    PastelStoreItem(
      title: 'Sports\nStore',
      backgroundColor: Color(0xFFE3F5E4),
      imageUrl:
          'https://images.unsplash.com/photo-1519861531473-9200262188bf?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.sports_basketball_outlined,
    ),
  ];

  static const List<PastelStoreItem> lifestylePicks = [
    PastelStoreItem(
      title: 'Spiritual\nNeeds',
      backgroundColor: Color(0xFFF8F2DF),
      imageUrl:
          'https://images.unsplash.com/photo-1602523961358-f9f03dd557db?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.self_improvement_outlined,
    ),
    PastelStoreItem(
      title: 'Pet Store',
      backgroundColor: Color(0xFFECF0DC),
      imageUrl:
          'https://images.unsplash.com/photo-1589924691995-400dc9ecc119?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.pets_outlined,
    ),
    PastelStoreItem(
      title: 'Fashion\nBasics',
      backgroundColor: Color(0xFFE9F2FB),
      imageUrl:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.checkroom_outlined,
    ),
    PastelStoreItem(
      title: 'Toy Store',
      backgroundColor: Color(0xFFFBEBE4),
      imageUrl:
          'https://images.unsplash.com/photo-1566576912321-d58ddd7a6088?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.toys_outlined,
    ),
    PastelStoreItem(
      title: 'Book Store',
      backgroundColor: Color(0xFFF1F3F5),
      imageUrl:
          'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.menu_book_outlined,
    ),
    PastelStoreItem(
      title: 'Pharma\nStore',
      backgroundColor: Color(0xFFE5F3F8),
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.local_pharmacy_outlined,
    ),
    PastelStoreItem(
      title: 'E-Gifts\nStore',
      backgroundColor: Color(0xFFF7F1DF),
      imageUrl:
          'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.card_giftcard_outlined,
    ),
    PastelStoreItem(
      title: 'Jewellery\nStore',
      backgroundColor: Color(0xFFFAEBF0),
      imageUrl:
          'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=300&q=80&auto=format&fit=crop',
      fallbackIcon: Icons.diamond_outlined,
    ),
  ];

  static const List<PopularCuisineItem> popularCuisines = [
    PopularCuisineItem(
      title: 'Burger',
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300&q=80&auto=format&fit=crop',
    ),
    PopularCuisineItem(
      title: 'Pizza',
      imageUrl:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80&auto=format&fit=crop',
    ),
    PopularCuisineItem(
      title: 'Biryani',
      imageUrl:
          'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300&q=80&auto=format&fit=crop',
    ),
    PopularCuisineItem(
      title: 'Cake',
      imageUrl:
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=300&q=80&auto=format&fit=crop',
    ),
    PopularCuisineItem(
      title: 'Roll',
      imageUrl:
          'https://images.unsplash.com/photo-1626700051175-6818013e1d4f?w=300&q=80&auto=format&fit=crop',
    ),
    PopularCuisineItem(
      title: 'Momos',
      imageUrl:
          'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=300&q=80&auto=format&fit=crop',
    ),
  ];

  static const List<TrendingDishItem> trendingDishes = [
    TrendingDishItem(
      id: 'dish_sweet_corn_pizza',
      title: 'Sweet Corn Pizza 7 Inch',
      mrp: 139,
      offerPrice: 58,
      rating: 4.1,
      reviewCountLabel: '2.7K+',
      restaurantName: 'Pizza Wings',
      isVeg: true,
      imageUrl:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&q=80&auto=format&fit=crop',
    ),
    TrendingDishItem(
      id: 'dish_veg_chowmein',
      title: 'Veg Chowmein',
      mrp: 90.20,
      offerPrice: 39,
      rating: 3.9,
      reviewCountLabel: '866',
      restaurantName: 'Meera hut',
      isVeg: true,
      imageUrl:
          'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=400&q=80&auto=format&fit=crop',
    ),
    TrendingDishItem(
      id: 'dish_chicken_biryani',
      title: 'Chicken Biryani (400gm)',
      mrp: 199,
      offerPrice: 59,
      rating: 3.0,
      reviewCountLabel: '914',
      restaurantName: 'Heaven Meal Express',
      isVeg: false,
      imageUrl:
          'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=400&q=80&auto=format&fit=crop',
    ),
    TrendingDishItem(
      id: 'dish_crispy_chicken_burger',
      title: 'Crispy Chicken Burger',
      mrp: 99,
      offerPrice: 49,
      rating: 4.1,
      reviewCountLabel: '1.2K+',
      restaurantName: 'Burger King',
      isVeg: false,
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&q=80&auto=format&fit=crop',
    ),
  ];

  static void navigateForSectionItem(String rawTitle) {
    final cleanTitle = rawTitle.replaceAll('\n', ' ').trim();
    final lower = cleanTitle.toLowerCase();

    if (Get.isRegistered<CategoryController>()) {
      final categories = CategoryController.instance.allCategories;
      CategoryModel? matchedCat;
      for (final c in categories) {
        final nameLower = c.name.toLowerCase();
        if (nameLower == lower ||
            lower.contains(nameLower) ||
            nameLower.contains(lower.split(' ').first)) {
          matchedCat = c;
          break;
        }
      }
      if (matchedCat != null) {
        Get.to(() => SubCategoriesScreen(category: matchedCat));
        return;
      }
    }

    List<ProductModel> products = const [];
    if (Get.isRegistered<ProductController>()) {
      final pool = ProductController.instance.catalogPool;
      final tokens = lower
          .split(RegExp(r'[\s,&]+'))
          .where((t) => t.length > 2)
          .toList();
      final filtered = pool
          .where(
            (p) => tokens.any(
              (tok) =>
                  p.title.toLowerCase().contains(tok) ||
                  (p.description?.toLowerCase().contains(tok) ?? false),
            ),
          )
          .toList();
      products = filtered.isNotEmpty ? filtered : pool.toList();
    }

    Get.to(() => AllProducts(title: cleanTitle, products: products));
  }
}

class ShowcaseCachedImage extends StatelessWidget {
  const ShowcaseCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.shopping_bag_outlined,
    this.iconColor = const Color(0xFF4B5563),
    this.memCacheWidth = 360,
  });

  final String imageUrl;
  final BoxFit fit;
  final IconData fallbackIcon;
  final Color iconColor;
  final int memCacheWidth;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return Center(
        child: Icon(fallbackIcon, color: iconColor, size: 26),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      memCacheWidth: memCacheWidth,
      fadeInDuration: const Duration(milliseconds: 140),
      placeholder: (_, _) => Container(
        color: Colors.black.withValues(alpha: 0.03),
      ),
      errorWidget: (_, _, _) => Center(
        child: Icon(fallbackIcon, color: iconColor, size: 24),
      ),
    );
  }
}
