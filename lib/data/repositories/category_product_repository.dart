import 'package:cartify/data/services/category_product_api_service.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:flutter/material.dart';

/// Repository contract for Category Product Listing data.
/// Switch between [MockCategoryProductRepository] and [RemoteCategoryProductRepository]
/// cleanly via [CategoryProductRepositoryProvider.create].
abstract class CategoryProductRepository {
  Future<List<SubCategoryModel>> fetchSubCategories(String categoryId);

  Future<List<CategoryBrandModel>> fetchShopByBrands(String categoryId);

  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
  });

  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
  });
}

class CategoryProductRepositoryProvider {
  CategoryProductRepositoryProvider._();

  /// Single-line toggle to switch between dummy catalog and live Node.js API.
  static bool useMock = true;

  static CategoryProductRepository create({
    Duration mockLatency = const Duration(milliseconds: 120),
    CategoryProductApiService? apiService,
  }) {
    if (useMock) {
      return MockCategoryProductRepository(simulatedLatency: mockLatency);
    }
    return RemoteCategoryProductRepository(
      apiService: apiService ?? CategoryProductApiService(),
    );
  }
}

class RemoteCategoryProductRepository implements CategoryProductRepository {
  RemoteCategoryProductRepository({CategoryProductApiService? apiService})
      : _apiService = apiService ?? CategoryProductApiService();

  final CategoryProductApiService _apiService;

  @override
  Future<List<SubCategoryModel>> fetchSubCategories(String categoryId) {
    return _apiService.getCategorySubCategories(categoryId: categoryId);
  }

  @override
  Future<List<CategoryBrandModel>> fetchShopByBrands(String categoryId) async {
    final meta = await _apiService.getCategoryFilters(categoryId: categoryId);
    return meta.brands
        .map(
          (b) => CategoryBrandModel(
            id: b.value,
            name: b.label,
            shortTag: b.label,
          ),
        )
        .toList();
  }

  @override
  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
  }) {
    return _apiService.getCategoryFilters(
      categoryId: categoryId,
      subCategoryId: subCategoryId,
    );
  }

  @override
  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
  }) {
    return _apiService.getCategoryProducts(
      categoryId: categoryId,
      subCategoryId: subCategoryId,
      filters: filters,
      page: page,
      limit: limit,
    );
  }
}

class MockCategoryProductRepository implements CategoryProductRepository {
  MockCategoryProductRepository({
    this.simulatedLatency = const Duration(milliseconds: 120),
  });

  final Duration simulatedLatency;

  static String normalizeCategoryKey(String categoryId, [String? categoryName]) {
    final combined = '$categoryId ${categoryName ?? ''}'.toLowerCase();
    if (combined.contains('chicken') ||
        combined.contains('meat') ||
        combined.contains('fish')) {
      return 'chicken_meat_fish';
    }
    if (combined.contains('vegetable') || combined.contains('fruit')) {
      return 'vegetables_fruits';
    }
    if (combined.contains('dairy') ||
        combined.contains('bread') ||
        combined.contains('egg')) {
      return 'dairy_bread';
    }
    if (combined.contains('chips') ||
        combined.contains('namkeen') ||
        combined.contains('snack') ||
        combined.contains('chocolate')) {
      return 'snacks_chips';
    }
    if (combined.contains('drink') ||
        combined.contains('juice') ||
        combined.contains('tea') ||
        combined.contains('coffee')) {
      return 'drinks_juices';
    }
    if (combined.contains('beauty') ||
        combined.contains('skin') ||
        combined.contains('hair') ||
        combined.contains('bath') ||
        combined.contains('pharma')) {
      return 'beauty_personal_care';
    }
    return combined
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  @override
  Future<List<SubCategoryModel>> fetchSubCategories(String categoryId) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final key = normalizeCategoryKey(categoryId);
    if (key == 'chicken_meat_fish') {
      return const [
        SubCategoryModel(
          id: 'chicken',
          categoryId: 'chicken_meat_fish',
          name: 'Chicken',
          imageUrl:
              'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=240&q=80&auto=format&fit=crop',
          fallbackIcon: Icons.set_meal_outlined,
        ),
        SubCategoryModel(
          id: 'mutton',
          categoryId: 'chicken_meat_fish',
          name: 'Mutton',
          imageUrl:
              'https://images.unsplash.com/photo-1603048297172-c92544798d5a?w=240&q=80&auto=format&fit=crop',
          fallbackIcon: Icons.kebab_dining_outlined,
        ),
        SubCategoryModel(
          id: 'fish_seafood',
          categoryId: 'chicken_meat_fish',
          name: 'Fish &\nSeafood',
          imageUrl:
              'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=240&q=80&auto=format&fit=crop',
          fallbackIcon: Icons.water_outlined,
        ),
        SubCategoryModel(
          id: 'cold_cuts',
          categoryId: 'chicken_meat_fish',
          name: 'Sausages\n& Cuts',
          imageUrl:
              'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=240&q=80&auto=format&fit=crop',
          fallbackIcon: Icons.fastfood_outlined,
        ),
        SubCategoryModel(
          id: 'eggs',
          categoryId: 'chicken_meat_fish',
          name: 'Fresh\nEggs',
          imageUrl:
              'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=240&q=80&auto=format&fit=crop',
          fallbackIcon: Icons.egg_outlined,
        ),
      ];
    }

    if (key == 'vegetables_fruits') {
      return const [
        SubCategoryModel(
          id: 'all',
          categoryId: 'vegetables_fruits',
          name: 'All Fresh',
          imageUrl:
              'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'vegetables',
          categoryId: 'vegetables_fruits',
          name: 'Fresh\nVeggies',
          imageUrl:
              'https://images.unsplash.com/photo-1566385101042-1a0aa0c12e8c?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'fruits',
          categoryId: 'vegetables_fruits',
          name: 'Seasonal\nFruits',
          imageUrl:
              'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'leafy',
          categoryId: 'vegetables_fruits',
          name: 'Herbs &\nLeafy',
          imageUrl:
              'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'exotic',
          categoryId: 'vegetables_fruits',
          name: 'Exotic\nProduce',
          imageUrl:
              'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=240&q=80&auto=format&fit=crop',
        ),
      ];
    }

    if (key == 'snacks_chips') {
      return const [
        SubCategoryModel(
          id: 'all',
          categoryId: 'snacks_chips',
          name: 'All\nSnacks',
          imageUrl:
              'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'chips',
          categoryId: 'snacks_chips',
          name: 'Chips &\nCrisps',
          imageUrl:
              'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'namkeen',
          categoryId: 'snacks_chips',
          name: 'Indian\nNamkeen',
          imageUrl:
              'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?w=240&q=80&auto=format&fit=crop',
        ),
        SubCategoryModel(
          id: 'chocolates',
          categoryId: 'snacks_chips',
          name: 'Sweets &\nChocos',
          imageUrl:
              'https://images.unsplash.com/photo-1549007994-cb92caebd54b?w=240&q=80&auto=format&fit=crop',
        ),
      ];
    }

    return [
      SubCategoryModel(
        id: 'all',
        categoryId: categoryId,
        name: 'Top Picks',
        imageUrl:
            'https://images.unsplash.com/photo-1542838132-92c53300491e?w=240&q=80&auto=format&fit=crop',
      ),
      SubCategoryModel(
        id: 'bestsellers',
        categoryId: categoryId,
        name: 'Best\nSellers',
        imageUrl:
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=240&q=80&auto=format&fit=crop',
      ),
      SubCategoryModel(
        id: 'combos',
        categoryId: categoryId,
        name: 'Value\nPacks',
        imageUrl:
            'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=240&q=80&auto=format&fit=crop',
      ),
      SubCategoryModel(
        id: 'organic',
        categoryId: categoryId,
        name: 'Organic\nChoice',
        imageUrl:
            'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=240&q=80&auto=format&fit=crop',
      ),
    ];
  }

  @override
  Future<List<CategoryBrandModel>> fetchShopByBrands(String categoryId) async {
    final key = normalizeCategoryKey(categoryId);
    if (key == 'chicken_meat_fish') {
      return const [
        CategoryBrandModel(
          id: 'Godrej',
          name: 'Godrej',
          shortTag: 'Godrej',
          backgroundColor: Color(0xFFFFFFFF),
          accentColor: Color(0xFF1F2937),
        ),
        CategoryBrandModel(
          id: 'Total',
          name: 'Total',
          shortTag: 'TOTAL',
          backgroundColor: Color(0xFFFFFFFF),
          accentColor: Color(0xFF1D4ED8),
        ),
        CategoryBrandModel(
          id: 'Meatzza',
          name: 'Meatzza',
          shortTag: 'MEATZZA',
          backgroundColor: Color(0xFF991B2C),
          accentColor: Color(0xFFFFFFFF),
        ),
        CategoryBrandModel(
          id: 'Total Chicken',
          name: 'Total\nChicken',
          shortTag: 'TOTAL',
          backgroundColor: Color(0xFFFFFFFF),
          accentColor: Color(0xFF047857),
        ),
        CategoryBrandModel(
          id: 'Licious',
          name: 'Licious',
          shortTag: 'LICIOUS',
          backgroundColor: Color(0xFFE11D48),
          accentColor: Color(0xFFFFFFFF),
        ),
      ];
    }

    final products = _buildCatalogForCategory(categoryId, categoryId);
    final seen = <String>{};
    final palette = [
      (const Color(0xFFFFFFFF), const Color(0xFF1E3A8A)),
      (const Color(0xFF0C831F), const Color(0xFFFFFFFF)),
      (const Color(0xFF111827), const Color(0xFFFFFFFF)),
      (const Color(0xFFFFFFFF), const Color(0xFFB45309)),
    ];
    final brands = <CategoryBrandModel>[];
    for (final p in products) {
      if (seen.add(p.brandName)) {
        final pair = palette[brands.length % palette.length];
        brands.add(
          CategoryBrandModel(
            id: p.brandName,
            name: p.brandName,
            shortTag: p.brandName.toUpperCase(),
            backgroundColor: pair.$1,
            accentColor: pair.$2,
          ),
        );
      }
    }
    return brands;
  }

  @override
  Future<CategoryFiltersMetadata> fetchFiltersMetadata(
    String categoryId, {
    String? subCategoryId,
  }) async {
    final allProducts = _buildCatalogForCategory(categoryId, categoryId);
    final scoped = (subCategoryId == null ||
            subCategoryId.isEmpty ||
            subCategoryId == 'all')
        ? allProducts
        : allProducts
            .where((p) => p.subCategoryId == subCategoryId)
            .toList();
    final source = scoped.isNotEmpty ? scoped : allProducts;

    List<FilterFacetOption> buildFacet(String Function(CategoryProductItem) pick) {
      final counts = <String, int>{};
      for (final item in source) {
        final val = pick(item);
        counts[val] = (counts[val] ?? 0) + 1;
      }
      return counts.entries
          .map((e) => FilterFacetOption(value: e.key, label: e.key, count: e.value))
          .toList();
    }

    return CategoryFiltersMetadata(
      availableTabs: FilterCategoryTab.values,
      quantities: buildFacet((p) => p.quantityBucket),
      brands: buildFacet((p) => p.brandName),
      priceRanges: const [
        FilterFacetOption(value: 'under_100', label: 'Under ₹100', count: 3),
        FilterFacetOption(value: '100_200', label: '₹100 - ₹200', count: 4),
        FilterFacetOption(value: '200_350', label: '₹200 - ₹350', count: 3),
        FilterFacetOption(value: 'above_350', label: 'Above ₹350', count: 2),
      ],
      cutTypes: buildFacet((p) => p.cutType),
      boneContents: buildFacet((p) => p.boneContent),
      skinContents: buildFacet((p) => p.skinContent),
      pricePer100gRanges: const [
        FilterFacetOption(value: 'under_30', label: 'Under ₹30 / 100g', count: 3),
        FilterFacetOption(value: '30_50', label: '₹30 - ₹50 / 100g', count: 4),
        FilterFacetOption(value: 'above_50', label: 'Above ₹50 / 100g', count: 2),
      ],
      types: buildFacet((p) => p.productType),
    );
  }

  @override
  Future<PaginatedCategoryProductsResponse> fetchCategoryProducts({
    required String categoryId,
    String? categoryName,
    String? subCategoryId,
    FilterState filters = FilterState.empty,
    int page = 1,
    int limit = 12,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    var results = _buildCatalogForCategory(
      categoryId,
      categoryName ?? categoryId,
    );

    if (subCategoryId != null &&
        subCategoryId.isNotEmpty &&
        subCategoryId != 'all') {
      final subMatches =
          results.where((p) => p.subCategoryId == subCategoryId).toList();
      results = subMatches;
    }

    // Apply all filters faithfully
    if (filters.quantities.isNotEmpty) {
      results = results
          .where((p) => filters.quantities.contains(p.quantityBucket))
          .toList();
    }
    if (filters.brands.isNotEmpty) {
      results =
          results.where((p) => filters.brands.contains(p.brandName)).toList();
    }
    if (filters.priceRanges.isNotEmpty) {
      results = results.where((p) {
        for (final bucket in filters.priceRanges) {
          if (bucket == 'under_100' && p.offerPrice < 100) return true;
          if (bucket == '100_200' &&
              p.offerPrice >= 100 &&
              p.offerPrice <= 200) {
            return true;
          }
          if (bucket == '200_350' &&
              p.offerPrice > 200 &&
              p.offerPrice <= 350) {
            return true;
          }
          if (bucket == 'above_350' && p.offerPrice > 350) return true;
        }
        return false;
      }).toList();
    }
    if (filters.cutTypes.isNotEmpty) {
      results =
          results.where((p) => filters.cutTypes.contains(p.cutType)).toList();
    }
    if (filters.boneContents.isNotEmpty) {
      results = results
          .where((p) => filters.boneContents.contains(p.boneContent))
          .toList();
    }
    if (filters.skinContents.isNotEmpty) {
      results = results
          .where((p) => filters.skinContents.contains(p.skinContent))
          .toList();
    }
    if (filters.pricePer100gRanges.isNotEmpty) {
      results = results.where((p) {
        for (final bucket in filters.pricePer100gRanges) {
          if (bucket == 'under_30' && p.pricePer100g < 30) return true;
          if (bucket == '30_50' && p.pricePer100g >= 30 && p.pricePer100g <= 50) {
            return true;
          }
          if (bucket == 'above_50' && p.pricePer100g > 50) return true;
        }
        return false;
      }).toList();
    }
    if (filters.types.isNotEmpty) {
      results =
          results.where((p) => filters.types.contains(p.productType)).toList();
    }

    // Apply Sorting
    switch (filters.sortBy) {
      case SortOption.relevance:
        break;
      case SortOption.priceLowToHigh:
        results.sort((a, b) => a.offerPrice.compareTo(b.offerPrice));
        break;
      case SortOption.priceHighToLow:
        results.sort((a, b) => b.offerPrice.compareTo(a.offerPrice));
        break;
      case SortOption.ratingHighToLow:
        results.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.discountHighToLow:
        results.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      case SortOption.pricePer100gLowToHigh:
        results.sort((a, b) => a.pricePer100g.compareTo(b.pricePer100g));
        break;
    }

    final totalCount = results.length;
    final start = (page - 1) * limit;
    if (start >= totalCount) {
      return PaginatedCategoryProductsResponse(
        items: const [],
        page: page,
        limit: limit,
        totalCount: totalCount,
        hasMore: false,
      );
    }

    final end = (start + limit).clamp(0, totalCount);
    final pagedItems = results.sublist(start, end);

    return PaginatedCategoryProductsResponse(
      items: pagedItems,
      page: page,
      limit: limit,
      totalCount: totalCount,
      hasMore: end < totalCount,
    );
  }

  List<CategoryProductItem> _buildCatalogForCategory(
    String categoryId,
    String categoryName,
  ) {
    final key = normalizeCategoryKey(categoryId, categoryName);
    if (key == 'chicken_meat_fish') {
      return _chickenMeatFishCatalog;
    }
    if (key == 'vegetables_fruits') {
      return _vegetablesFruitsCatalog;
    }
    if (key == 'snacks_chips') {
      return _snacksCatalog;
    }
    return _buildGenericCatalog(categoryId, categoryName);
  }

  static const List<CategoryProductItem> _chickenMeatFishCatalog = [
    CategoryProductItem(
      id: 'cmf_total_frozen_curry_cut',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Total Frozen Chicken Curry Cut',
      brandName: 'Total',
      weightLabel: '500 g',
      mrp: 185,
      offerPrice: 167,
      unitPriceLabel: '₹33.4/100 g',
      pricePer100g: 33.4,
      isVeg: false,
      isFrozen: true,
      nutritionTags: [NutritionTag(label: '19g Protein / 100g')],
      rating: 4.8,
      reviewCount: 9156,
      deliveryMinutes: 17,
      cutType: 'Curry Cut',
      boneContent: 'Bone-in',
      skinContent: 'Skinless',
      productType: 'Frozen',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1615937657715-bc7b4b7962c1?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_total_precut_curry',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Total Chicken - Precut Chicken Curry Cut',
      brandName: 'Total Chicken',
      weightLabel: '400 g',
      piecesLabel: '9 - 11 pcs',
      mrp: 150,
      offerPrice: 129,
      unitPriceLabel: '₹32.3/100 g',
      pricePer100g: 32.3,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [
        NutritionTag(label: '99 kcal / 100g'),
        NutritionTag(label: '18g Protein / 100g'),
      ],
      rating: 4.7,
      reviewCount: 14412,
      deliveryMinutes: 17,
      lowStockLeft: 3,
      cutType: 'Curry Cut',
      boneContent: 'Bone-in',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '400 g',
      variants: [
        VariantOption(
          id: '400g',
          label: '400 g Pack',
          weightLabel: '400 g',
          piecesLabel: '9 - 11 pcs',
          mrp: 150,
          price: 129,
          unitPriceLabel: '₹32.3/100 g',
          stockCount: 3,
        ),
        VariantOption(
          id: '800g',
          label: '800 g Family Pack',
          weightLabel: '800 g',
          piecesLabel: '18 - 22 pcs',
          mrp: 290,
          price: 249,
          unitPriceLabel: '₹31.1/100 g',
          stockCount: 9,
        ),
      ],
      images: [
        'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_total_chicken_liver',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Total Chicken - Chicken Liver',
      brandName: 'Total Chicken',
      weightLabel: '400 g',
      mrp: 100,
      offerPrice: 89,
      unitPriceLabel: '₹22.3/100 g',
      pricePer100g: 22.3,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [
        NutritionTag(label: '104 kcal / 100g'),
        NutritionTag(label: '14g Protein / 100g'),
      ],
      rating: 4.5,
      reviewCount: 7874,
      deliveryMinutes: 17,
      lowStockLeft: 2,
      cutType: 'Offal & Cubes',
      boneContent: 'Boneless',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '400 g',
      variants: [
        VariantOption(
          id: '400g',
          label: '400 g Pouch',
          weightLabel: '400 g',
          mrp: 100,
          price: 89,
          unitPriceLabel: '₹22.3/100 g',
          stockCount: 2,
        ),
        VariantOption(
          id: '250g',
          label: '250 g Trial Pack',
          weightLabel: '250 g',
          mrp: 68,
          price: 59,
          unitPriceLabel: '₹23.6/100 g',
          stockCount: 12,
        ),
      ],
      images: [
        'https://images.unsplash.com/photo-1615937657715-bc7b4b7962c1?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_meatzza_chicken_breast',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Meatzza Boneless Frozen Raw Chicken Breast (Antibiotic Free)',
      brandName: 'Meatzza',
      weightLabel: '500 g',
      piecesLabel: '4 - 5 pcs',
      mrp: 305,
      offerPrice: 305,
      unitPriceLabel: '₹61/100 g',
      pricePer100g: 61.0,
      isVeg: false,
      isFrozen: true,
      nutritionTags: [NutritionTag(label: '21g Protein / 100g')],
      rating: 4.8,
      reviewCount: 13622,
      deliveryMinutes: 17,
      cutType: 'Breast Fillet',
      boneContent: 'Boneless',
      skinContent: 'Skinless',
      productType: 'Frozen',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_godrej_real_good_curry',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Godrej Real Good Chicken Curry Cut (Skinless)',
      brandName: 'Godrej',
      weightLabel: '500 g',
      piecesLabel: '12 - 14 pcs',
      mrp: 195,
      offerPrice: 159,
      unitPriceLabel: '₹31.8/100 g',
      pricePer100g: 31.8,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [
        NutritionTag(label: '110 kcal / 100g'),
        NutritionTag(label: '19g Protein / 100g'),
      ],
      rating: 4.6,
      reviewCount: 6420,
      deliveryMinutes: 16,
      cutType: 'Curry Cut',
      boneContent: 'Bone-in',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_licious_tangdi',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Licious Chicken Drumsticks (Tangdi - Skinless)',
      brandName: 'Licious',
      weightLabel: '500 g',
      piecesLabel: '4 - 5 pcs',
      mrp: 249,
      offerPrice: 219,
      unitPriceLabel: '₹43.8/100 g',
      pricePer100g: 43.8,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [
        NutritionTag(label: '122 kcal / 100g'),
        NutritionTag(label: '18g Protein / 100g'),
      ],
      rating: 4.9,
      reviewCount: 18410,
      deliveryMinutes: 17,
      cutType: 'Drumsticks',
      boneContent: 'Bone-in',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '500 g',
      variants: [
        VariantOption(
          id: '500g',
          label: '500 g Pack',
          weightLabel: '500 g',
          piecesLabel: '4 - 5 pcs',
          mrp: 249,
          price: 219,
          unitPriceLabel: '₹43.8/100 g',
        ),
        VariantOption(
          id: '1kg',
          label: '1 kg Value Pack',
          weightLabel: '1 kg',
          piecesLabel: '8 - 10 pcs',
          mrp: 480,
          price: 410,
          unitPriceLabel: '₹41.0/100 g',
        ),
      ],
      images: [
        'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1615937657715-bc7b4b7962c1?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_total_keema',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'chicken',
      title: 'Total Frozen Chicken Mince (Keema)',
      brandName: 'Total',
      weightLabel: '450 g',
      mrp: 230,
      offerPrice: 199,
      unitPriceLabel: '₹44.2/100 g',
      pricePer100g: 44.2,
      isVeg: false,
      isFrozen: true,
      nutritionTags: [NutritionTag(label: '20g Protein / 100g')],
      rating: 4.6,
      reviewCount: 4120,
      deliveryMinutes: 18,
      cutType: 'Mince & Cubes',
      boneContent: 'Boneless',
      skinContent: 'Skinless',
      productType: 'Frozen',
      quantityBucket: '400 g',
      images: [
        'https://images.unsplash.com/photo-1615937657715-bc7b4b7962c1?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_godrej_seekh',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'cold_cuts',
      title: 'Godrej Yummiez Classic Chicken Seekh Kabab',
      brandName: 'Godrej',
      weightLabel: '300 g',
      piecesLabel: '6 pcs',
      mrp: 225,
      offerPrice: 179,
      unitPriceLabel: '₹59.6/100 g',
      pricePer100g: 59.6,
      isVeg: false,
      isFrozen: true,
      nutritionTags: [NutritionTag(label: '16g Protein / 100g')],
      rating: 4.7,
      reviewCount: 5390,
      deliveryMinutes: 15,
      cutType: 'Ready to Cook',
      boneContent: 'Boneless',
      skinContent: 'Skinless',
      productType: 'Frozen',
      quantityBucket: '300 g',
      images: [
        'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_mutton_curry',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'mutton',
      title: 'Licious Rich Goat Curry Cut (Tender Pieces)',
      brandName: 'Licious',
      weightLabel: '500 g',
      piecesLabel: '14 - 16 pcs',
      mrp: 549,
      offerPrice: 499,
      unitPriceLabel: '₹99.8/100 g',
      pricePer100g: 99.8,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [NutritionTag(label: '21g Protein / 100g')],
      rating: 4.8,
      reviewCount: 8290,
      deliveryMinutes: 19,
      cutType: 'Curry Cut',
      boneContent: 'Bone-in',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1603048297172-c92544798d5a?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_fish_rohu',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'fish_seafood',
      title: 'Total Fresh Rohu Bengali Curry Cut',
      brandName: 'Total',
      weightLabel: '500 g',
      piecesLabel: '6 - 8 pcs',
      mrp: 295,
      offerPrice: 249,
      unitPriceLabel: '₹49.8/100 g',
      pricePer100g: 49.8,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [NutritionTag(label: '17g Protein / 100g')],
      rating: 4.6,
      reviewCount: 3820,
      deliveryMinutes: 18,
      cutType: 'Curry Cut',
      boneContent: 'Bone-in',
      skinContent: 'With Skin',
      productType: 'Fresh Chilled',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'cmf_fresh_eggs',
      categoryId: 'chicken_meat_fish',
      subCategoryId: 'eggs',
      title: 'OjiKart Farm Fresh Classic White Eggs (12 pcs)',
      brandName: 'Godrej',
      weightLabel: '12 pcs',
      mrp: 120,
      offerPrice: 98,
      unitPriceLabel: '₹8.1/pc',
      pricePer100g: 16.0,
      isVeg: false,
      isFrozen: false,
      nutritionTags: [NutritionTag(label: '13g Protein / 100g')],
      rating: 4.8,
      reviewCount: 22140,
      deliveryMinutes: 14,
      cutType: 'Standard',
      boneContent: 'Boneless',
      skinContent: 'Skinless',
      productType: 'Fresh Chilled',
      quantityBucket: '12 pcs',
      images: [
        'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=450&q=80&auto=format&fit=crop',
      ],
    ),
  ];

  static const List<CategoryProductItem> _vegetablesFruitsCatalog = [
    CategoryProductItem(
      id: 'vf_organic_tomato',
      categoryId: 'vegetables_fruits',
      subCategoryId: 'vegetables',
      title: 'Fresh Hybrid Red Tomato (Desi)',
      brandName: 'OjiKart Farms',
      weightLabel: '500 g',
      mrp: 48,
      offerPrice: 36,
      unitPriceLabel: '₹7.2/100 g',
      pricePer100g: 7.2,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '18 kcal / 100g')],
      rating: 4.7,
      reviewCount: 11240,
      deliveryMinutes: 12,
      cutType: 'Whole',
      boneContent: 'Not Applicable',
      skinContent: 'Natural',
      productType: 'Organic',
      quantityBucket: '500 g',
      images: [
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=450&q=80&auto=format&fit=crop',
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'vf_onion_nasik',
      categoryId: 'vegetables_fruits',
      subCategoryId: 'vegetables',
      title: 'Nashik Red Onion (Kanda)',
      brandName: 'OjiKart Farms',
      weightLabel: '1 kg',
      mrp: 68,
      offerPrice: 52,
      unitPriceLabel: '₹5.2/100 g',
      pricePer100g: 5.2,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '40 kcal / 100g')],
      rating: 4.8,
      reviewCount: 19310,
      deliveryMinutes: 12,
      cutType: 'Whole',
      boneContent: 'Not Applicable',
      skinContent: 'Natural',
      productType: 'Fresh Farm',
      quantityBucket: '1 kg',
      images: [
        'https://images.unsplash.com/photo-1508747703725-719777637510?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'vf_royal_gala_apple',
      categoryId: 'vegetables_fruits',
      subCategoryId: 'fruits',
      title: 'Royal Gala Imported Apples (4 pcs)',
      brandName: 'FreshHarvest',
      weightLabel: '500 g',
      piecesLabel: '4 pcs',
      mrp: 199,
      offerPrice: 164,
      unitPriceLabel: '₹32.8/100 g',
      pricePer100g: 32.8,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '52 kcal / 100g')],
      rating: 4.9,
      reviewCount: 8420,
      deliveryMinutes: 14,
      lowStockLeft: 4,
      cutType: 'Whole',
      boneContent: 'Not Applicable',
      skinContent: 'Natural',
      productType: 'Imported',
      quantityBucket: '500 g',
      variants: [
        VariantOption(
          id: '500g',
          label: '500 g (4 pcs)',
          weightLabel: '500 g',
          piecesLabel: '4 pcs',
          mrp: 199,
          price: 164,
          unitPriceLabel: '₹32.8/100 g',
        ),
        VariantOption(
          id: '1kg',
          label: '1 kg (8 pcs)',
          weightLabel: '1 kg',
          piecesLabel: '8 pcs',
          mrp: 380,
          price: 310,
          unitPriceLabel: '₹31.0/100 g',
        ),
      ],
      images: [
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'vf_baby_spinach',
      categoryId: 'vegetables_fruits',
      subCategoryId: 'leafy',
      title: 'Hydroponic Baby Spinach (Cleaned Palak)',
      brandName: 'GreenLeaf',
      weightLabel: '250 g',
      mrp: 65,
      offerPrice: 49,
      unitPriceLabel: '₹19.6/100 g',
      pricePer100g: 19.6,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '3g Protein / 100g')],
      rating: 4.7,
      reviewCount: 4190,
      deliveryMinutes: 13,
      cutType: 'Cleaned Leaves',
      boneContent: 'Not Applicable',
      skinContent: 'Natural',
      productType: 'Organic',
      quantityBucket: '250 g',
      images: [
        'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'vf_avocado',
      categoryId: 'vegetables_fruits',
      subCategoryId: 'exotic',
      title: 'Hass Avocado Ready-to-Eat',
      brandName: 'FreshHarvest',
      weightLabel: '200 g',
      piecesLabel: '1 pc',
      mrp: 145,
      offerPrice: 119,
      unitPriceLabel: '₹59.5/100 g',
      pricePer100g: 59.5,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '160 kcal / 100g')],
      rating: 4.8,
      reviewCount: 6200,
      deliveryMinutes: 15,
      cutType: 'Whole',
      boneContent: 'Not Applicable',
      skinContent: 'Natural',
      productType: 'Imported',
      quantityBucket: '250 g',
      images: [
        'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=450&q=80&auto=format&fit=crop',
      ],
    ),
  ];

  static const List<CategoryProductItem> _snacksCatalog = [
    CategoryProductItem(
      id: 'snk_lays_classic',
      categoryId: 'snacks_chips',
      subCategoryId: 'chips',
      title: 'Lay’s India’s Magic Masala Potato Chips',
      brandName: 'Lay’s',
      weightLabel: '90 g',
      mrp: 50,
      offerPrice: 45,
      unitPriceLabel: '₹50/100 g',
      pricePer100g: 50.0,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '532 kcal / 100g')],
      rating: 4.8,
      reviewCount: 28910,
      deliveryMinutes: 11,
      cutType: 'Standard',
      boneContent: 'Not Applicable',
      skinContent: 'Not Applicable',
      productType: 'Packaged Snack',
      quantityBucket: '90 g',
      variants: [
        VariantOption(
          id: '90g',
          label: '90 g Party Pack',
          weightLabel: '90 g',
          mrp: 50,
          price: 45,
          unitPriceLabel: '₹50/100 g',
        ),
        VariantOption(
          id: '165g',
          label: '165 g Family Pack',
          weightLabel: '165 g',
          mrp: 90,
          price: 78,
          unitPriceLabel: '₹47.2/100 g',
        ),
      ],
      images: [
        'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'snk_haldiram_bhujia',
      categoryId: 'snacks_chips',
      subCategoryId: 'namkeen',
      title: 'Haldiram’s Aloo Bhujia Crispy Namkeen',
      brandName: 'Haldiram’s',
      weightLabel: '400 g',
      mrp: 110,
      offerPrice: 96,
      unitPriceLabel: '₹24/100 g',
      pricePer100g: 24.0,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '9g Protein / 100g')],
      rating: 4.9,
      reviewCount: 19450,
      deliveryMinutes: 12,
      cutType: 'Standard',
      boneContent: 'Not Applicable',
      skinContent: 'Not Applicable',
      productType: 'Indian Namkeen',
      quantityBucket: '400 g',
      images: [
        'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'snk_dairy_milk_silk',
      categoryId: 'snacks_chips',
      subCategoryId: 'chocolates',
      title: 'Cadbury Dairy Milk Silk Hazelnut Chocolate Bar',
      brandName: 'Cadbury',
      weightLabel: '143 g',
      mrp: 195,
      offerPrice: 175,
      unitPriceLabel: '₹122/100 g',
      pricePer100g: 122.0,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '7g Protein / 100g')],
      rating: 4.9,
      reviewCount: 16210,
      deliveryMinutes: 12,
      cutType: 'Bar',
      boneContent: 'Not Applicable',
      skinContent: 'Not Applicable',
      productType: 'Chocolate',
      quantityBucket: '150 g',
      images: [
        'https://images.unsplash.com/photo-1549007994-cb92caebd54b?w=450&q=80&auto=format&fit=crop',
      ],
    ),
    CategoryProductItem(
      id: 'snk_pringles_original',
      categoryId: 'snacks_chips',
      subCategoryId: 'chips',
      title: 'Pringles Original Salted Potato Crisps',
      brandName: 'Pringles',
      weightLabel: '107 g',
      mrp: 125,
      offerPrice: 109,
      unitPriceLabel: '₹101/100 g',
      pricePer100g: 101.0,
      isVeg: true,
      nutritionTags: [NutritionTag(label: '518 kcal / 100g')],
      rating: 4.7,
      reviewCount: 9320,
      deliveryMinutes: 14,
      lowStockLeft: 5,
      cutType: 'Tube Pack',
      boneContent: 'Not Applicable',
      skinContent: 'Not Applicable',
      productType: 'Packaged Snack',
      quantityBucket: '100 g',
      images: [
        'https://images.unsplash.com/photo-1621939514649-280e2ee25f60?w=450&q=80&auto=format&fit=crop',
      ],
    ),
  ];

  List<CategoryProductItem> _buildGenericCatalog(
    String categoryId,
    String categoryName,
  ) {
    final cleanName = categoryName.replaceAll('\n', ' ').trim();
    const images = [
      'https://images.unsplash.com/photo-1542838132-92c53300491e?w=450&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=450&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=450&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=450&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=450&q=80&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=450&q=80&auto=format&fit=crop',
    ];
    const brands = ['OjiKart Select', 'Tata Sampann', 'Organic India', 'Amul'];
    const buckets = ['500 g', '250 g', '1 kg', '400 g'];

    return List.generate(8, (i) {
      final mrp = 120.0 + (i * 35);
      final price = (mrp * 0.86).roundToDouble();
      final weight = buckets[i % buckets.length];
      final per100 = double.parse((price / 4.5).toStringAsFixed(1));
      return CategoryProductItem(
        id: '${categoryId}_item_$i',
        categoryId: categoryId,
        subCategoryId: i < 4 ? 'bestsellers' : (i % 2 == 0 ? 'combos' : 'organic'),
        title: '$cleanName Signature Pack #${i + 1}',
        brandName: brands[i % brands.length],
        weightLabel: weight,
        piecesLabel: i.isOdd ? '${4 + i} units' : null,
        mrp: mrp,
        offerPrice: price,
        unitPriceLabel: '₹$per100/100 g',
        pricePer100g: per100,
        isVeg: true,
        nutritionTags: [
          NutritionTag(label: '${120 + i * 10} kcal / 100g'),
          NutritionTag(label: '${6 + i}g Protein / 100g'),
        ],
        rating: 4.5 + (i % 4) * 0.1,
        reviewCount: 2400 + i * 870,
        deliveryMinutes: 14 + (i % 4),
        lowStockLeft: i == 1 ? 3 : null,
        cutType: i.isEven ? 'Classic Pack' : 'Family Pack',
        boneContent: 'Not Applicable',
        skinContent: 'Sealed Pack',
        productType: i.isEven ? 'Premium' : 'Organic',
        quantityBucket: weight,
        variants: i == 1
            ? [
                VariantOption(
                  id: 'std',
                  label: weight,
                  weightLabel: weight,
                  mrp: mrp,
                  price: price,
                  unitPriceLabel: '₹$per100/100 g',
                ),
                VariantOption(
                  id: 'xl',
                  label: '1 kg Value',
                  weightLabel: '1 kg',
                  mrp: mrp * 1.8,
                  price: price * 1.7,
                  unitPriceLabel: '₹${(per100 * 0.9).toStringAsFixed(1)}/100 g',
                ),
              ]
            : const [],
        images: [images[i % images.length], images[(i + 1) % images.length]],
      );
    });
  }
}
