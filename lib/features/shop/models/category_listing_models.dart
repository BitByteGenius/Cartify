import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum SortOption {
  relevance('relevance', 'Relevance (default)'),
  priceLowToHigh('price_asc', 'Price (low to high)'),
  priceHighToLow('price_desc', 'Price (high to low)'),
  ratingHighToLow('rating_desc', 'Rating (high to low)'),
  discountHighToLow('discount_desc', 'Discount (high to low)'),
  pricePer100gLowToHigh('price_per_100g_asc', 'Price per 100g\n(low to high)');

  const SortOption(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static SortOption fromApiValue(String? raw) {
    for (final option in SortOption.values) {
      if (option.apiValue == raw) return option;
    }
    return SortOption.relevance;
  }
}

enum FilterCategoryTab {
  sortBy('Sort By'),
  quantity('Quantity'),
  brand('Brand'),
  price('Price'),
  cutType('Cut Type'),
  boneContent('Bone Content'),
  skinContent('Skin Content'),
  pricePer100g('Price per 100g'),
  type('Type');

  const FilterCategoryTab(this.title);

  final String title;
}

class VariantOption {
  const VariantOption({
    required this.id,
    required this.label,
    required this.weightLabel,
    this.piecesLabel,
    required this.mrp,
    required this.price,
    required this.unitPriceLabel,
    this.stockCount = 20,
  });

  final String id;
  final String label;
  final String weightLabel;
  final String? piecesLabel;
  final double mrp;
  final double price;
  final String unitPriceLabel;
  final int stockCount;

  factory VariantOption.fromJson(Map<String, dynamic> json) {
    return VariantOption(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      label: (json['label'] ?? json['weightLabel'] ?? '').toString(),
      weightLabel: (json['weightLabel'] ?? json['label'] ?? '').toString(),
      piecesLabel: json['piecesLabel']?.toString(),
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      unitPriceLabel: (json['unitPriceLabel'] ?? '').toString(),
      stockCount: (json['stockCount'] as num?)?.toInt() ?? 20,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'weightLabel': weightLabel,
        'piecesLabel': piecesLabel,
        'mrp': mrp,
        'price': price,
        'unitPriceLabel': unitPriceLabel,
        'stockCount': stockCount,
      };
}

class NutritionTag {
  const NutritionTag({
    required this.label,
    this.isFrozenPill = false,
  });

  final String label;
  final bool isFrozenPill;

  factory NutritionTag.fromJson(Map<String, dynamic> json) {
    return NutritionTag(
      label: (json['label'] ?? '').toString(),
      isFrozenPill: json['isFrozenPill'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'isFrozenPill': isFrozenPill,
      };
}

class SubCategoryModel {
  const SubCategoryModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.imageUrl,
    this.fallbackIcon = Icons.category_outlined,
  });

  final String id;
  final String categoryId;
  final String name;
  final String imageUrl;
  final IconData fallbackIcon;

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? json['image'] ?? '').toString(),
    );
  }
}

class CategoryBrandModel {
  const CategoryBrandModel({
    required this.id,
    required this.name,
    required this.shortTag,
    this.logoImageUrl = '',
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.accentColor = const Color(0xFF1E3A8A),
  });

  final String id;
  final String name;
  final String shortTag;
  final String logoImageUrl;
  final Color backgroundColor;
  final Color accentColor;

  factory CategoryBrandModel.fromJson(Map<String, dynamic> json) {
    return CategoryBrandModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      shortTag: (json['shortTag'] ?? json['name'] ?? '').toString(),
      logoImageUrl: (json['logoImageUrl'] ?? json['image'] ?? '').toString(),
    );
  }
}

class FilterFacetOption {
  const FilterFacetOption({
    required this.value,
    required this.label,
    this.count = 0,
  });

  final String value;
  final String label;
  final int count;

  factory FilterFacetOption.fromJson(Map<String, dynamic> json) {
    return FilterFacetOption(
      value: (json['value'] ?? json['id'] ?? '').toString(),
      label: (json['label'] ?? json['value'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class CategoryFiltersMetadata {
  const CategoryFiltersMetadata({
    required this.availableTabs,
    required this.quantities,
    required this.brands,
    required this.priceRanges,
    required this.cutTypes,
    required this.boneContents,
    required this.skinContents,
    required this.pricePer100gRanges,
    required this.types,
  });

  final List<FilterCategoryTab> availableTabs;
  final List<FilterFacetOption> quantities;
  final List<FilterFacetOption> brands;
  final List<FilterFacetOption> priceRanges;
  final List<FilterFacetOption> cutTypes;
  final List<FilterFacetOption> boneContents;
  final List<FilterFacetOption> skinContents;
  final List<FilterFacetOption> pricePer100gRanges;
  final List<FilterFacetOption> types;

  List<FilterFacetOption> optionsForTab(FilterCategoryTab tab) {
    switch (tab) {
      case FilterCategoryTab.sortBy:
        return const [];
      case FilterCategoryTab.quantity:
        return quantities;
      case FilterCategoryTab.brand:
        return brands;
      case FilterCategoryTab.price:
        return priceRanges;
      case FilterCategoryTab.cutType:
        return cutTypes;
      case FilterCategoryTab.boneContent:
        return boneContents;
      case FilterCategoryTab.skinContent:
        return skinContents;
      case FilterCategoryTab.pricePer100g:
        return pricePer100gRanges;
      case FilterCategoryTab.type:
        return types;
    }
  }

  factory CategoryFiltersMetadata.fromJson(Map<String, dynamic> json) {
    List<FilterFacetOption> parseList(String key) {
      final raw = json[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => FilterFacetOption.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return CategoryFiltersMetadata(
      availableTabs: FilterCategoryTab.values,
      quantities: parseList('quantities'),
      brands: parseList('brands'),
      priceRanges: parseList('priceRanges'),
      cutTypes: parseList('cutTypes'),
      boneContents: parseList('boneContents'),
      skinContents: parseList('skinContents'),
      pricePer100gRanges: parseList('pricePer100gRanges'),
      types: parseList('types'),
    );
  }
}

class FilterState {
  const FilterState({
    this.sortBy = SortOption.relevance,
    this.quantities = const <String>{},
    this.brands = const <String>{},
    this.priceRanges = const <String>{},
    this.cutTypes = const <String>{},
    this.boneContents = const <String>{},
    this.skinContents = const <String>{},
    this.pricePer100gRanges = const <String>{},
    this.types = const <String>{},
  });

  final SortOption sortBy;
  final Set<String> quantities;
  final Set<String> brands;
  final Set<String> priceRanges;
  final Set<String> cutTypes;
  final Set<String> boneContents;
  final Set<String> skinContents;
  final Set<String> pricePer100gRanges;
  final Set<String> types;

  static const FilterState empty = FilterState();

  bool get isDefault =>
      sortBy == SortOption.relevance && activeMultiSelectCount == 0;

  int get activeMultiSelectCount =>
      quantities.length +
      brands.length +
      priceRanges.length +
      cutTypes.length +
      boneContents.length +
      skinContents.length +
      pricePer100gRanges.length +
      types.length;

  int get activeFilterCount =>
      activeMultiSelectCount + (sortBy == SortOption.relevance ? 0 : 1);

  Set<String> selectedValuesForTab(FilterCategoryTab tab) {
    switch (tab) {
      case FilterCategoryTab.sortBy:
        return const <String>{};
      case FilterCategoryTab.quantity:
        return quantities;
      case FilterCategoryTab.brand:
        return brands;
      case FilterCategoryTab.price:
        return priceRanges;
      case FilterCategoryTab.cutType:
        return cutTypes;
      case FilterCategoryTab.boneContent:
        return boneContents;
      case FilterCategoryTab.skinContent:
        return skinContents;
      case FilterCategoryTab.pricePer100g:
        return pricePer100gRanges;
      case FilterCategoryTab.type:
        return types;
    }
  }

  FilterState withSort(SortOption option) => copyWith(sortBy: option);

  FilterState withToggledOption(FilterCategoryTab tab, String value) {
    final current = Set<String>.from(selectedValuesForTab(tab));
    if (current.contains(value)) {
      current.remove(value);
    } else {
      current.add(value);
    }
    switch (tab) {
      case FilterCategoryTab.sortBy:
        return this;
      case FilterCategoryTab.quantity:
        return copyWith(quantities: Set<String>.unmodifiable(current));
      case FilterCategoryTab.brand:
        return copyWith(brands: Set<String>.unmodifiable(current));
      case FilterCategoryTab.price:
        return copyWith(priceRanges: Set<String>.unmodifiable(current));
      case FilterCategoryTab.cutType:
        return copyWith(cutTypes: Set<String>.unmodifiable(current));
      case FilterCategoryTab.boneContent:
        return copyWith(boneContents: Set<String>.unmodifiable(current));
      case FilterCategoryTab.skinContent:
        return copyWith(skinContents: Set<String>.unmodifiable(current));
      case FilterCategoryTab.pricePer100g:
        return copyWith(pricePer100gRanges: Set<String>.unmodifiable(current));
      case FilterCategoryTab.type:
        return copyWith(types: Set<String>.unmodifiable(current));
    }
  }

  FilterState clearAll() => FilterState.empty;

  FilterState copyWith({
    SortOption? sortBy,
    Set<String>? quantities,
    Set<String>? brands,
    Set<String>? priceRanges,
    Set<String>? cutTypes,
    Set<String>? boneContents,
    Set<String>? skinContents,
    Set<String>? pricePer100gRanges,
    Set<String>? types,
  }) {
    return FilterState(
      sortBy: sortBy ?? this.sortBy,
      quantities: quantities ?? this.quantities,
      brands: brands ?? this.brands,
      priceRanges: priceRanges ?? this.priceRanges,
      cutTypes: cutTypes ?? this.cutTypes,
      boneContents: boneContents ?? this.boneContents,
      skinContents: skinContents ?? this.skinContents,
      pricePer100gRanges: pricePer100gRanges ?? this.pricePer100gRanges,
      types: types ?? this.types,
    );
  }

  Map<String, dynamic> toQueryParameters({
    String? subCategoryId,
    int page = 1,
    int limit = 12,
  }) {
    final params = <String, dynamic>{
      'sort': sortBy.apiValue,
      'page': page,
      'limit': limit,
    };
    if (subCategoryId != null && subCategoryId.isNotEmpty) {
      params['subCategoryId'] = subCategoryId;
    }
    if (quantities.isNotEmpty) {
      params['quantity'] = quantities.join(',');
    }
    if (brands.isNotEmpty) {
      params['brand'] = brands.join(',');
    }
    if (priceRanges.isNotEmpty) {
      final bounds = _extractMinMaxPrice(priceRanges);
      if (bounds.$1 != null) params['minPrice'] = bounds.$1;
      if (bounds.$2 != null) params['maxPrice'] = bounds.$2;
    }
    if (cutTypes.isNotEmpty) params['cutType'] = cutTypes.join(',');
    if (boneContents.isNotEmpty) params['boneContent'] = boneContents.join(',');
    if (skinContents.isNotEmpty) params['skinContent'] = skinContents.join(',');
    if (pricePer100gRanges.isNotEmpty) {
      params['pricePer100g'] = pricePer100gRanges.join(',');
    }
    if (types.isNotEmpty) params['type'] = types.join(',');
    return params;
  }

  static (int?, int?) _extractMinMaxPrice(Set<String> ranges) {
    int? minP;
    int? maxP;
    for (final range in ranges) {
      switch (range) {
        case 'under_100':
          minP = minP == null ? 0 : (0 < minP ? 0 : minP);
          maxP = maxP == null ? 100 : (100 > maxP ? 100 : maxP);
          break;
        case '100_200':
          minP = minP == null ? 100 : (100 < minP ? 100 : minP);
          maxP = maxP == null ? 200 : (200 > maxP ? 200 : maxP);
          break;
        case '200_350':
          minP = minP == null ? 200 : (200 < minP ? 200 : minP);
          maxP = maxP == null ? 350 : (350 > maxP ? 350 : maxP);
          break;
        case 'above_350':
          minP = minP == null ? 350 : (350 < minP ? 350 : minP);
          maxP = null;
          break;
      }
    }
    return (minP, maxP);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FilterState &&
        other.sortBy == sortBy &&
        setEquals(other.quantities, quantities) &&
        setEquals(other.brands, brands) &&
        setEquals(other.priceRanges, priceRanges) &&
        setEquals(other.cutTypes, cutTypes) &&
        setEquals(other.boneContents, boneContents) &&
        setEquals(other.skinContents, skinContents) &&
        setEquals(other.pricePer100gRanges, pricePer100gRanges) &&
        setEquals(other.types, types);
  }

  @override
  int get hashCode => Object.hash(
        sortBy,
        Object.hashAllUnordered(quantities),
        Object.hashAllUnordered(brands),
        Object.hashAllUnordered(priceRanges),
        Object.hashAllUnordered(cutTypes),
        Object.hashAllUnordered(boneContents),
        Object.hashAllUnordered(skinContents),
        Object.hashAllUnordered(pricePer100gRanges),
        Object.hashAllUnordered(types),
      );
}

class CategoryProductItem {
  const CategoryProductItem({
    required this.id,
    required this.categoryId,
    required this.subCategoryId,
    required this.title,
    required this.brandName,
    required this.weightLabel,
    this.piecesLabel,
    required this.mrp,
    required this.offerPrice,
    required this.unitPriceLabel,
    required this.pricePer100g,
    required this.images,
    this.isVeg = true,
    this.isFrozen = false,
    this.nutritionTags = const <NutritionTag>[],
    this.rating = 4.6,
    this.reviewCount = 1200,
    this.deliveryMinutes = 17,
    this.lowStockLeft,
    this.variants = const <VariantOption>[],
    this.cutType = 'Standard',
    this.boneContent = 'Bone-in',
    this.skinContent = 'Skinless',
    this.productType = 'Fresh',
    this.quantityBucket = '500 g',
    this.description,
  });

  final String id;
  final String categoryId;
  final String subCategoryId;
  final String title;
  final String brandName;
  final String weightLabel;
  final String? piecesLabel;
  final double mrp;
  final double offerPrice;
  final String unitPriceLabel;
  final double pricePer100g;
  final List<String> images;
  final bool isVeg;
  final bool isFrozen;
  final List<NutritionTag> nutritionTags;
  final double rating;
  final int reviewCount;
  final int deliveryMinutes;
  final int? lowStockLeft;
  final List<VariantOption> variants;
  final String cutType;
  final String boneContent;
  final String skinContent;
  final String productType;
  final String quantityBucket;
  final String? description;

  int get discountPercent =>
      mrp > offerPrice ? (((mrp - offerPrice) / mrp) * 100).floor() : 0;

  String get formattedReviewCount {
    final s = reviewCount.toString();
    if (s.length <= 3) return s;
    final buf = StringBuffer();
    var count = 0;
    for (var i = s.length - 1; i >= 0; i--) {
      buf.write(s[i]);
      count++;
      if (count % 3 == 0 && i != 0) buf.write(',');
    }
    return buf.toString().split('').reversed.join();
  }

  ProductModel toProductModel({VariantOption? selectedVariant}) {
    final activeVariant = selectedVariant;
    final price = activeVariant?.price ?? offerPrice;
    final listMrp = activeVariant?.mrp ?? mrp;
    final effectiveWeight = activeVariant?.weightLabel ?? weightLabel;
    return ProductModel(
      id: activeVariant != null ? '${id}_${activeVariant.id}' : id,
      title: activeVariant != null ? '$title ($effectiveWeight)' : title,
      stock: lowStockLeft ?? 25,
      price: listMrp,
      salePrice: price,
      thumbnail: images.isNotEmpty ? images.first : '',
      images: images,
      categoryId: categoryId,
      productType: variants.length > 1 ? 'variable' : 'single',
      brand: BrandModel(
        id: 'brand_${brandName.toLowerCase().replaceAll(' ', '_')}',
        name: brandName,
        image: '',
        isFeatured: true,
      ),
      description: description ??
          '$title ($effectiveWeight) by $brandName. Hygienically packed & delivered in $deliveryMinutes mins via OjiKart Express.',
    );
  }

  factory CategoryProductItem.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final imageList = rawImages is List
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[];
    final rawTags = json['nutritionTags'];
    final tagList = rawTags is List
        ? rawTags
            .whereType<Map>()
            .map((e) => NutritionTag.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <NutritionTag>[];
    final rawVariants = json['variants'];
    final variantList = rawVariants is List
        ? rawVariants
            .whereType<Map>()
            .map((e) => VariantOption.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <VariantOption>[];

    return CategoryProductItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? '').toString(),
      subCategoryId: (json['subCategoryId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      brandName: (json['brandName'] ?? 'OjiKart').toString(),
      weightLabel: (json['weightLabel'] ?? '500 g').toString(),
      piecesLabel: json['piecesLabel']?.toString(),
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0.0,
      offerPrice: (json['offerPrice'] as num?)?.toDouble() ?? 0.0,
      unitPriceLabel: (json['unitPriceLabel'] ?? '').toString(),
      pricePer100g: (json['pricePer100g'] as num?)?.toDouble() ?? 0.0,
      images: imageList,
      isVeg: json['isVeg'] as bool? ?? true,
      isFrozen: json['isFrozen'] as bool? ?? false,
      nutritionTags: tagList,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 100,
      deliveryMinutes: (json['deliveryMinutes'] as num?)?.toInt() ?? 17,
      lowStockLeft: (json['lowStockLeft'] as num?)?.toInt(),
      variants: variantList,
      cutType: (json['cutType'] ?? 'Standard').toString(),
      boneContent: (json['boneContent'] ?? 'Boneless').toString(),
      skinContent: (json['skinContent'] ?? 'Skinless').toString(),
      productType: (json['productType'] ?? 'Fresh').toString(),
      quantityBucket: (json['quantityBucket'] ?? '500 g').toString(),
      description: json['description']?.toString(),
    );
  }
}

class PaginatedCategoryProductsResponse {
  const PaginatedCategoryProductsResponse({
    required this.items,
    required this.page,
    required this.limit,
    required this.totalCount,
    required this.hasMore,
  });

  final List<CategoryProductItem> items;
  final int page;
  final int limit;
  final int totalCount;
  final bool hasMore;
}
