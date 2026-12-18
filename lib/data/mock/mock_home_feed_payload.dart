/// Structured mock JSON payload mirroring `GET /api/v1/home/feed`.
const Map<String, dynamic> mockHomeFeedJson = {
  'bestsellersTitle': 'Bestsellers',
  'bestsellers': [
    {
      'title': 'Chips & Namkeen',
      'moreLabel': '+344 more',
      'fallbackIconKey': 'fastfood',
      'images': [
        'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1613919113640-25732ec5e61f?w=300&q=80&auto=format&fit=crop',
      ],
    },
    {
      'title': 'Drinks & Juices',
      'moreLabel': '+176 more',
      'fallbackIconKey': 'local_drink',
      'images': [
        'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1581636625402-29b2a704ef13?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=300&q=80&auto=format&fit=crop',
      ],
    },
    {
      'title': 'Dairy & Bread',
      'moreLabel': '+17 more',
      'fallbackIconKey': 'breakfast_dining',
      'images': [
        'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=300&q=80&auto=format&fit=crop',
      ],
    },
    {
      'title': 'Bakery & Biscuits',
      'moreLabel': '+168 more',
      'fallbackIconKey': 'cookie',
      'images': [
        'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1590080874088-eec64895b423?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1618923850107-d1a234d7a73a?w=300&q=80&auto=format&fit=crop',
      ],
    },
    {
      'title': 'Vegetables & Fruits',
      'moreLabel': '+121 more',
      'fallbackIconKey': 'eco',
      'images': [
        'https://images.unsplash.com/photo-1566385101042-1a0aa0c12e8c?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=300&q=80&auto=format&fit=crop',
      ],
    },
    {
      'title': 'Oil, Ghee & Masala',
      'moreLabel': '+123 more',
      'fallbackIconKey': 'rice_bowl',
      'images': [
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1532336414038-cf19250c5757?w=300&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=300&q=80&auto=format&fit=crop',
      ],
    },
  ],
  'popularCuisinesTitle': 'Popular Cuisines',
  'popularCuisines': [
    {
      'title': 'Burger',
      'imageUrl':
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300&q=80&auto=format&fit=crop',
    },
    {
      'title': 'Pizza',
      'imageUrl':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300&q=80&auto=format&fit=crop',
    },
    {
      'title': 'Biryani',
      'imageUrl':
          'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300&q=80&auto=format&fit=crop',
    },
    {
      'title': 'Cake',
      'imageUrl':
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=300&q=80&auto=format&fit=crop',
    },
    {
      'title': 'Roll',
      'imageUrl':
          'https://images.unsplash.com/photo-1626700051175-6818013e1d4f?w=300&q=80&auto=format&fit=crop',
    },
    {
      'title': 'Momos',
      'imageUrl':
          'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=300&q=80&auto=format&fit=crop',
    },
  ],
  'trendingDishesTitle': 'Trending dishes near you',
  'trendingDishes': [
    {
      'id': 'dish_sweet_corn_pizza',
      'title': 'Sweet Corn Pizza 7 Inch',
      'mrp': 139.0,
      'offerPrice': 58.0,
      'rating': 4.1,
      'reviewCountLabel': '2.7K+',
      'restaurantName': 'Pizza Wings',
      'isVeg': true,
      'imageUrl':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&q=80&auto=format&fit=crop',
    },
    {
      'id': 'dish_veg_chowmein',
      'title': 'Veg Chowmein',
      'mrp': 90.20,
      'offerPrice': 39.0,
      'rating': 3.9,
      'reviewCountLabel': '866',
      'restaurantName': 'Meera hut',
      'isVeg': true,
      'imageUrl':
          'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=400&q=80&auto=format&fit=crop',
    },
    {
      'id': 'dish_chicken_biryani',
      'title': 'Chicken Biryani (400gm)',
      'mrp': 199.0,
      'offerPrice': 59.0,
      'rating': 3.0,
      'reviewCountLabel': '914',
      'restaurantName': 'Heaven Meal Express',
      'isVeg': false,
      'imageUrl':
          'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=400&q=80&auto=format&fit=crop',
    },
    {
      'id': 'dish_crispy_chicken_burger',
      'title': 'Crispy Chicken Burger',
      'mrp': 99.0,
      'offerPrice': 49.0,
      'rating': 4.1,
      'reviewCountLabel': '1.2K+',
      'restaurantName': 'Burger King',
      'isVeg': false,
      'imageUrl':
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&q=80&auto=format&fit=crop',
    },
  ],
  'categoryGridGroups': [
    {
      'id': 'grocery_kitchen',
      'title': 'Grocery & Kitchen',
      'items': [
        {
          'title': 'Vegetables & Fruits',
          'imageUrl':
              'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'eco',
        },
        {
          'title': 'Atta, Rice & Dal',
          'imageUrl':
              'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'rice_bowl',
        },
        {
          'title': 'Oil, Ghee & Masala',
          'imageUrl':
              'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'water_drop',
        },
        {
          'title': 'Dairy, Bread & Eggs',
          'imageUrl':
              'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'egg',
        },
        {
          'title': 'Bakery & Biscuits',
          'imageUrl':
              'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'cookie',
        },
        {
          'title': 'Dry Fruits & Cereals',
          'imageUrl':
              'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'grain',
        },
        {
          'title': 'Chicken, Meat & Fish',
          'imageUrl':
              'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'set_meal',
        },
        {
          'title': 'Kitchenware & Appliances',
          'imageUrl':
              'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'kitchen',
        },
      ],
    },
    {
      'id': 'snacks_drinks',
      'title': 'Snacks & Drinks',
      'items': [
        {
          'title': 'Chips & Namkeen',
          'imageUrl':
              'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'fastfood',
        },
        {
          'title': 'Sweets & Chocolates',
          'imageUrl':
              'https://images.unsplash.com/photo-1511381939415-e44015466834?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'cake',
        },
        {
          'title': 'Drinks & Juices',
          'imageUrl':
              'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'local_drink',
        },
        {
          'title': 'Tea, Coffee & Milk Drinks',
          'imageUrl':
              'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'coffee',
        },
      ],
    },
    {
      'id': 'beauty_personal_care',
      'title': 'Beauty & Personal Care',
      'items': [
        {
          'title': 'Bath & Body',
          'imageUrl':
              'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'soap',
        },
        {
          'title': 'Hair',
          'imageUrl':
              'https://images.unsplash.com/photo-1526947425960-945c6e72858f?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'face_retouching_natural',
        },
        {
          'title': 'Skin & Face',
          'imageUrl':
              'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'spa',
        },
        {
          'title': 'Beauty & Cosmetics',
          'imageUrl':
              'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'brush',
        },
        {
          'title': 'Feminine Hygiene',
          'imageUrl':
              'https://images.unsplash.com/photo-1583947215259-38e31be8751f?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'health_and_safety',
        },
        {
          'title': 'Baby Care',
          'imageUrl':
              'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'child_care',
        },
        {
          'title': 'Health & Pharma',
          'imageUrl':
              'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'medical_services',
        },
        {
          'title': 'Sexual Wellness',
          'imageUrl':
              'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'favorite_border',
        },
      ],
    },
    {
      'id': 'household_essentials',
      'title': 'Household Essentials',
      'items': [
        {
          'title': 'Home & Lifestyle',
          'imageUrl':
              'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'home',
        },
        {
          'title': 'Cleaners & Repellents',
          'imageUrl':
              'https://images.unsplash.com/photo-1584813470613-5b1c1cad3d69?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'cleaning_services',
        },
        {
          'title': 'Electronics',
          'imageUrl':
              'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'devices_other',
        },
        {
          'title': 'Stationery & Games',
          'imageUrl':
              'https://images.unsplash.com/photo-1513542789411-b6a5d4f31634?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'edit',
        },
      ],
    },
  ],
  'storeGridGroups': [
    {
      'id': 'stores_spotlight',
      'title': 'Stores in spotlight',
      'items': [
        {
          'title': 'Winter\nStore',
          'backgroundColor': '#E4F2FC',
          'imageUrl':
              'https://images.unsplash.com/photo-1576871337622-98d48d1cf531?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'ac_unit',
        },
        {
          'title': 'Travel\nStore',
          'backgroundColor': '#DCF6E6',
          'imageUrl':
              'https://images.unsplash.com/photo-1565026057447-bc90a3dceb87?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'luggage',
        },
        {
          'title': 'Hobby\nStore',
          'backgroundColor': '#F0E5FA',
          'imageUrl':
              'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'camera_alt',
        },
        {
          'title': 'Sports\nStore',
          'backgroundColor': '#E3F5E4',
          'imageUrl':
              'https://images.unsplash.com/photo-1519861531473-9200262188bf?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'sports_basketball',
        },
      ],
    },
    {
      'id': 'lifestyle_picks',
      'title': 'Picks for your lifestyle',
      'items': [
        {
          'title': 'Spiritual\nNeeds',
          'backgroundColor': '#F8F2DF',
          'imageUrl':
              'https://images.unsplash.com/photo-1602523961358-f9f03dd557db?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'self_improvement',
        },
        {
          'title': 'Pet Store',
          'backgroundColor': '#ECF0DC',
          'imageUrl':
              'https://images.unsplash.com/photo-1589924691995-400dc9ecc119?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'pets',
        },
        {
          'title': 'Fashion\nBasics',
          'backgroundColor': '#E9F2FB',
          'imageUrl':
              'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'checkroom',
        },
        {
          'title': 'Toy Store',
          'backgroundColor': '#FBEBE4',
          'imageUrl':
              'https://images.unsplash.com/photo-1566576912321-d58ddd7a6088?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'toys',
        },
        {
          'title': 'Book Store',
          'backgroundColor': '#F1F3F5',
          'imageUrl':
              'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'menu_book',
        },
        {
          'title': 'Pharma\nStore',
          'backgroundColor': '#E5F3F8',
          'imageUrl':
              'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'local_pharmacy',
        },
        {
          'title': 'E-Gifts\nStore',
          'backgroundColor': '#F7F1DF',
          'imageUrl':
              'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'card_giftcard',
        },
        {
          'title': 'Jewellery\nStore',
          'backgroundColor': '#FAEBF0',
          'imageUrl':
              'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=300&q=80&auto=format&fit=crop',
          'fallbackIconKey': 'diamond',
        },
      ],
    },
  ],
};
