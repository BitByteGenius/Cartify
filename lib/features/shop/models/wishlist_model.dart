import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:cartify/features/shop/models/product_variation_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final NumberFormat _inrFmt = NumberFormat('#,##0', 'en_IN');

String formatWishlistCurrency(double amount, {String symbol = '₹'}) {
  final rounded = amount.round();
  return '$symbol${_inrFmt.format(rounded)}';
}

enum WishlistStockStatus {
  inStock,
  lowStock,
  outOfStock;

  static WishlistStockStatus parse(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'lowstock':
      case 'low_stock':
        return WishlistStockStatus.lowStock;
      case 'outofstock':
      case 'out_of_stock':
        return WishlistStockStatus.outOfStock;
      default:
        return WishlistStockStatus.inStock;
    }
  }

  String toApiValue() {
    switch (this) {
      case WishlistStockStatus.lowStock:
        return 'lowStock';
      case WishlistStockStatus.outOfStock:
        return 'outOfStock';
      case WishlistStockStatus.inStock:
        return 'inStock';
    }
  }
}

class WishlistVariantModel {
  const WishlistVariantModel({
    required this.variantId,
    required this.label,
    required this.price,
    required this.mrp,
    required this.discountPercent,
    required this.unitSalePriceLabel,
    this.stockCount = 20,
    this.inStock = true,
    this.imageUrl = '',
    this.formattedPrice = '',
    this.formattedMrp = '',
  });

  final String variantId;
  final String label;
  final double price;
  final double mrp;
  final int discountPercent;
  final String unitSalePriceLabel;
  final int stockCount;
  final bool inStock;
  final String imageUrl;
  final String formattedPrice;
  final String formattedMrp;

  bool get showMrp => mrp > price && price > 0;

  WishlistVariantModel copyWith({
    String? variantId,
    String? label,
    double? price,
    double? mrp,
    int? discountPercent,
    String? unitSalePriceLabel,
    int? stockCount,
    bool? inStock,
    String? imageUrl,
  }) {
    final nextPrice = price ?? this.price;
    final nextMrp = mrp ?? this.mrp;
    final nextDisc = discountPercent ??
        (nextMrp > nextPrice && nextMrp > 0
            ? (((nextMrp - nextPrice) / nextMrp) * 100).round()
            : this.discountPercent);
    return WishlistVariantModel(
      variantId: variantId ?? this.variantId,
      label: label ?? this.label,
      price: nextPrice,
      mrp: nextMrp,
      discountPercent: nextDisc,
      unitSalePriceLabel: unitSalePriceLabel ?? this.unitSalePriceLabel,
      stockCount: stockCount ?? this.stockCount,
      inStock: inStock ?? this.inStock,
      imageUrl: imageUrl ?? this.imageUrl,
      formattedPrice: formatWishlistCurrency(nextPrice),
      formattedMrp: formatWishlistCurrency(nextMrp),
    );
  }

  factory WishlistVariantModel.fromJson(Map<String, dynamic> json) {
    final sell = double.tryParse('${json['price'] ?? 0}') ?? 0.0;
    final mrpVal = double.tryParse('${json['mrp'] ?? sell}') ?? sell;
    final effectiveMrp = mrpVal >= sell ? mrpVal : sell;
    final computedDisc = effectiveMrp > sell && effectiveMrp > 0
        ? (((effectiveMrp - sell) / effectiveMrp) * 100).round()
        : 0;
    final stock = int.tryParse('${json['stockCount'] ?? 20}') ?? 20;
    final inStockFlag = json['inStock'] is bool
        ? json['inStock'] as bool
        : stock > 0;

    return WishlistVariantModel(
      variantId: '${json['variantId'] ?? json['id'] ?? ''}',
      label: '${json['label'] ?? ''}',
      price: sell,
      mrp: effectiveMrp,
      discountPercent:
          int.tryParse('${json['discountPercent'] ?? computedDisc}') ??
              computedDisc,
      unitSalePriceLabel: '${json['unitSalePriceLabel'] ?? ''}',
      stockCount: stock,
      inStock: inStockFlag,
      imageUrl: '${json['imageUrl'] ?? ''}',
      formattedPrice: formatWishlistCurrency(sell),
      formattedMrp: formatWishlistCurrency(effectiveMrp),
    );
  }

  Map<String, dynamic> toJson() => {
        'variantId': variantId,
        'label': label,
        'price': price,
        'mrp': mrp,
        'discountPercent': discountPercent,
        'unitSalePriceLabel': unitSalePriceLabel,
        'stockCount': stockCount,
        'inStock': inStock,
        'imageUrl': imageUrl,
      };
}

class WishlistCollectionModel {
  const WishlistCollectionModel({
    required this.id,
    required this.name,
    this.iconKey = 'favorite',
    this.accentColor = const Color(0xFF0C831F),
    this.itemCount = 0,
    this.isSystem = false,
    this.previewImages = const [],
  });

  final String id;
  final String name;
  final String iconKey;
  final Color accentColor;
  final int itemCount;
  final bool isSystem;
  final List<String> previewImages;

  WishlistCollectionModel copyWith({
    String? id,
    String? name,
    String? iconKey,
    Color? accentColor,
    int? itemCount,
    bool? isSystem,
    List<String>? previewImages,
  }) {
    return WishlistCollectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      accentColor: accentColor ?? this.accentColor,
      itemCount: itemCount ?? this.itemCount,
      isSystem: isSystem ?? this.isSystem,
      previewImages: previewImages ?? this.previewImages,
    );
  }

  factory WishlistCollectionModel.fromJson(Map<String, dynamic> json) {
    final previews = (json['previewImages'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((u) => u.isNotEmpty)
        .toList(growable: false);
    return WishlistCollectionModel(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      iconKey: '${json['iconKey'] ?? 'favorite'}',
      accentColor: parsePromoColor(
        json['accentHex'] ?? json['accentColor'],
        const Color(0xFF0C831F),
      ),
      itemCount: int.tryParse('${json['itemCount'] ?? 0}') ?? 0,
      isSystem: json['isSystem'] == true,
      previewImages: previews,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'accentHex': promoColorToHex(accentColor),
        'itemCount': itemCount,
        'isSystem': isSystem,
        'previewImages': previewImages,
      };
}

class WishlistItemModel {
  const WishlistItemModel({
    required this.productId,
    required this.brandId,
    required this.brandName,
    this.brandVerified = true,
    this.brandLogoUrl = '',
    required this.title,
    this.categoryId = '',
    this.categoryLabel = '',
    required this.imageUrl,
    this.imageStyle = 'photo',
    this.dietType = ProductDietType.veg,
    required this.savedAt,
    required this.savedAtPrice,
    required this.selectedVariant,
    this.variants = const [],
    this.priceDropAmount = 0.0,
    this.stockStatus = WishlistStockStatus.inStock,
    this.lowStockCount = 0,
    this.etaMinutes = 14,
    this.collectionIds = const ['all'],
    this.optionalNote = '',
    this.popularityScore = 80,
    this.formattedDropLabel = '',
    this.urgencyLabel = '',
  });

  final String productId;
  final String brandId;
  final String brandName;
  final bool brandVerified;
  final String brandLogoUrl;
  final String title;
  final String categoryId;
  final String categoryLabel;
  final String imageUrl;
  final String imageStyle;
  final ProductDietType dietType;
  final DateTime savedAt;
  final double savedAtPrice;
  final WishlistVariantModel selectedVariant;
  final List<WishlistVariantModel> variants;
  final double priceDropAmount;
  final WishlistStockStatus stockStatus;
  final int lowStockCount;
  final int etaMinutes;
  final List<String> collectionIds;
  final String optionalNote;
  final int popularityScore;
  final String formattedDropLabel;
  final String urgencyLabel;

  bool get isOutOfStock => stockStatus == WishlistStockStatus.outOfStock;
  bool get isLowStock => stockStatus == WishlistStockStatus.lowStock;
  bool get isInStock => stockStatus != WishlistStockStatus.outOfStock;
  bool get hasPriceDrop => priceDropAmount > 0.5;
  bool get hasMultipleVariants => variants.length > 1;
  bool get isCutout => imageStyle.toLowerCase() == 'cutout';

  String get activeImage =>
      selectedVariant.imageUrl.isNotEmpty ? selectedVariant.imageUrl : imageUrl;

  BrandModel get brandModel => BrandModel(
        id: brandId,
        name: brandName,
        image: brandLogoUrl,
        isFeatured: true,
      );

  ProductModel toProductModel() {
    final vars = variants
        .map(
          (v) => ProductVariationModel(
            id: v.variantId,
            sku: v.variantId,
            image: v.imageUrl.isNotEmpty ? v.imageUrl : imageUrl,
            description: v.label,
            price: v.mrp,
            salePrice: v.price,
            stock: v.stockCount,
            attributeValues: {'Pack': v.label},
          ),
        )
        .toList(growable: false);
    return ProductModel(
      id: productId,
      sku: productId.toUpperCase(),
      title: title,
      stock: isOutOfStock ? 0 : (lowStockCount > 0 ? lowStockCount : 24),
      price: selectedVariant.mrp,
      salePrice: selectedVariant.price,
      thumbnail: activeImage,
      images: [activeImage],
      isFeatured: true,
      brand: brandModel,
      categoryId: categoryId,
      productType: hasMultipleVariants ? 'variable' : 'single',
      productVariations: vars.isNotEmpty ? vars : null,
      description: optionalNote.isNotEmpty
          ? optionalNote
          : '$title by $brandName (${selectedVariant.label}).',
    );
  }

  WishlistItemModel copyWith({
    String? productId,
    String? brandId,
    String? brandName,
    bool? brandVerified,
    String? brandLogoUrl,
    String? title,
    String? categoryId,
    String? categoryLabel,
    String? imageUrl,
    String? imageStyle,
    ProductDietType? dietType,
    DateTime? savedAt,
    double? savedAtPrice,
    WishlistVariantModel? selectedVariant,
    List<WishlistVariantModel>? variants,
    double? priceDropAmount,
    WishlistStockStatus? stockStatus,
    int? lowStockCount,
    int? etaMinutes,
    List<String>? collectionIds,
    String? optionalNote,
    int? popularityScore,
  }) {
    final nextVariant = selectedVariant ?? this.selectedVariant;
    final nextSavedAt = savedAtPrice ?? this.savedAtPrice;
    final nextDrop = priceDropAmount ??
        ((nextSavedAt - nextVariant.price) > 0
            ? (nextSavedAt - nextVariant.price)
            : 0.0);
    final nextStatus = stockStatus ??
        (!nextVariant.inStock
            ? WishlistStockStatus.outOfStock
            : nextVariant.stockCount > 0 && nextVariant.stockCount <= 5
                ? WishlistStockStatus.lowStock
                : this.stockStatus);
    final nextLow = lowStockCount ??
        (nextStatus == WishlistStockStatus.lowStock
            ? (nextVariant.stockCount > 0 ? nextVariant.stockCount : 3)
            : this.lowStockCount);

    return WishlistItemModel(
      productId: productId ?? this.productId,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      brandVerified: brandVerified ?? this.brandVerified,
      brandLogoUrl: brandLogoUrl ?? this.brandLogoUrl,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      imageUrl: imageUrl ?? this.imageUrl,
      imageStyle: imageStyle ?? this.imageStyle,
      dietType: dietType ?? this.dietType,
      savedAt: savedAt ?? this.savedAt,
      savedAtPrice: nextSavedAt,
      selectedVariant: nextVariant,
      variants: variants ?? this.variants,
      priceDropAmount: nextDrop,
      stockStatus: nextStatus,
      lowStockCount: nextLow,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      collectionIds: collectionIds ?? this.collectionIds,
      optionalNote: optionalNote ?? this.optionalNote,
      popularityScore: popularityScore ?? this.popularityScore,
      formattedDropLabel:
          nextDrop > 0.5 ? '↓ ${formatWishlistCurrency(nextDrop)} DROP' : '',
      urgencyLabel: nextStatus == WishlistStockStatus.lowStock && nextLow > 0
          ? 'Only $nextLow left'
          : '',
    );
  }

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    final rawVariants = (json['variants'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => WishlistVariantModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);

    final selectedRaw = json['selectedVariant'];
    final selected = selectedRaw is Map
        ? WishlistVariantModel.fromJson(Map<String, dynamic>.from(selectedRaw))
        : (rawVariants.isNotEmpty
            ? rawVariants.first
            : WishlistVariantModel(
                variantId: '${json['productId'] ?? ''}_def',
                label: '${json['unitLabel'] ?? '1 pack'}',
                price: double.tryParse('${json['price'] ?? 0}') ?? 0.0,
                mrp: double.tryParse('${json['mrp'] ?? 0}') ?? 0.0,
                discountPercent: 0,
                unitSalePriceLabel: '${json['unitSalePriceLabel'] ?? ''}',
              ));

    final variantsList =
        rawVariants.isNotEmpty ? rawVariants : [selected];
    final savedPrice =
        double.tryParse('${json['savedAtPrice'] ?? selected.price}') ??
            selected.price;
    final explicitDrop = json['priceDropAmount'] != null
        ? double.tryParse('${json['priceDropAmount']}')
        : null;
    final computedDrop = explicitDrop ??
        ((savedPrice - selected.price) > 0
            ? (savedPrice - selected.price)
            : 0.0);

    final status = WishlistStockStatus.parse(json['stockStatus']);
    final lowCount = int.tryParse('${json['lowStockCount'] ?? 0}') ?? 0;

    final cols = (json['collectionIds'] as List<dynamic>? ?? const ['all'])
        .map((e) => e.toString())
        .toList();
    if (!cols.contains('all')) cols.insert(0, 'all');

    return WishlistItemModel(
      productId: '${json['productId'] ?? json['id'] ?? ''}',
      brandId: '${json['brandId'] ?? 'farmtobucket'}',
      brandName: '${json['brandName'] ?? 'FarmToBucket Fresh'}',
      brandVerified: json['brandVerified'] != false,
      brandLogoUrl: '${json['brandLogoUrl'] ?? ''}',
      title: '${json['title'] ?? ''}',
      categoryId: '${json['categoryId'] ?? ''}',
      categoryLabel: '${json['categoryLabel'] ?? ''}',
      imageUrl: '${json['imageUrl'] ?? ''}',
      imageStyle: '${json['imageStyle'] ?? 'photo'}',
      dietType: ProductDietType.parse(json['dietType'] ?? 'veg'),
      savedAt: DateTime.tryParse('${json['savedAt'] ?? ''}') ??
          DateTime(2026, 12, 18),
      savedAtPrice: savedPrice,
      selectedVariant: selected,
      variants: variantsList,
      priceDropAmount: computedDrop,
      stockStatus: status,
      lowStockCount: lowCount,
      etaMinutes: int.tryParse('${json['etaMinutes'] ?? 14}') ?? 14,
      collectionIds: cols,
      optionalNote: '${json['optionalNote'] ?? ''}',
      popularityScore: int.tryParse('${json['popularityScore'] ?? 80}') ?? 80,
      formattedDropLabel: computedDrop > 0.5
          ? '↓ ${formatWishlistCurrency(computedDrop)} DROP'
          : '',
      urgencyLabel: status == WishlistStockStatus.lowStock && lowCount > 0
          ? 'Only $lowCount left'
          : '',
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'brandId': brandId,
        'brandName': brandName,
        'brandVerified': brandVerified,
        'brandLogoUrl': brandLogoUrl,
        'title': title,
        'categoryId': categoryId,
        'categoryLabel': categoryLabel,
        'imageUrl': imageUrl,
        'imageStyle': imageStyle,
        'dietType': dietType.name,
        'savedAt': savedAt.toIso8601String(),
        'savedAtPrice': savedAtPrice,
        'selectedVariant': selectedVariant.toJson(),
        'variants': variants.map((v) => v.toJson()).toList(),
        'priceDropAmount': priceDropAmount,
        'stockStatus': stockStatus.toApiValue(),
        'lowStockCount': lowStockCount,
        'etaMinutes': etaMinutes,
        'collectionIds': collectionIds,
        'optionalNote': optionalNote,
        'popularityScore': popularityScore,
      };
}

class WishlistSummaryModel {
  const WishlistSummaryModel({
    this.totalItems = 0,
    this.inStockCount = 0,
    this.priceDroppedCount = 0,
    this.totalSavingsSinceSaved = 0.0,
    this.estimatedInStockSubtotal = 0.0,
    this.totalMrpSavings = 0.0,
    this.formattedSubtotal = '₹0',
    this.formattedMrpSavings = '₹0',
    this.formattedDropSavings = '₹0',
  });

  final int totalItems;
  final int inStockCount;
  final int priceDroppedCount;
  final double totalSavingsSinceSaved;
  final double estimatedInStockSubtotal;
  final double totalMrpSavings;
  final String formattedSubtotal;
  final String formattedMrpSavings;
  final String formattedDropSavings;

  factory WishlistSummaryModel.fromItems(List<WishlistItemModel> items) {
    var inStock = 0;
    var dropped = 0;
    var dropSavings = 0.0;
    var subtotal = 0.0;
    var mrpSavings = 0.0;

    for (final item in items) {
      if (item.hasPriceDrop) {
        dropped++;
        dropSavings += item.priceDropAmount;
      }
      if (item.isInStock) {
        inStock++;
        subtotal += item.selectedVariant.price;
      }
      final diff = item.selectedVariant.mrp - item.selectedVariant.price;
      if (diff > 0) mrpSavings += diff;
    }

    return WishlistSummaryModel(
      totalItems: items.length,
      inStockCount: inStock,
      priceDroppedCount: dropped,
      totalSavingsSinceSaved: dropSavings,
      estimatedInStockSubtotal: subtotal,
      totalMrpSavings: mrpSavings,
      formattedSubtotal: formatWishlistCurrency(subtotal),
      formattedMrpSavings: formatWishlistCurrency(mrpSavings),
      formattedDropSavings: formatWishlistCurrency(dropSavings),
    );
  }

  factory WishlistSummaryModel.fromJson(Map<String, dynamic> json) {
    final total = int.tryParse('${json['totalItems'] ?? 0}') ?? 0;
    final inStock = int.tryParse('${json['inStockCount'] ?? 0}') ?? 0;
    final dropped = int.tryParse('${json['priceDroppedCount'] ?? 0}') ?? 0;
    final dropSave =
        double.tryParse('${json['totalSavingsSinceSaved'] ?? 0}') ?? 0.0;
    final sub =
        double.tryParse('${json['estimatedInStockSubtotal'] ?? 0}') ?? 0.0;
    final mrpSave = double.tryParse('${json['totalMrpSavings'] ?? 0}') ?? 0.0;
    return WishlistSummaryModel(
      totalItems: total,
      inStockCount: inStock,
      priceDroppedCount: dropped,
      totalSavingsSinceSaved: dropSave,
      estimatedInStockSubtotal: sub,
      totalMrpSavings: mrpSave,
      formattedSubtotal: formatWishlistCurrency(sub),
      formattedMrpSavings: formatWishlistCurrency(mrpSave),
      formattedDropSavings: formatWishlistCurrency(dropSave),
    );
  }
}

class WishlistSortOption {
  const WishlistSortOption({
    required this.key,
    required this.label,
    this.subtitle = '',
    this.iconKey = 'star',
  });

  final String key;
  final String label;
  final String subtitle;
  final String iconKey;

  factory WishlistSortOption.fromJson(Map<String, dynamic> json) {
    return WishlistSortOption(
      key: '${json['key'] ?? 'recent'}',
      label: '${json['label'] ?? 'Recently Saved'}',
      subtitle: '${json['subtitle'] ?? ''}',
      iconKey: '${json['iconKey'] ?? 'star'}',
    );
  }
}

class WishlistUiLabels {
  const WishlistUiLabels({
    this.screenTitle = 'Wishlist',
    this.savedSuffix = 'saved',
    this.offMrpSuffix = 'off MRP',
    this.newListLabel = 'New',
    this.createListTooltip = 'Create list',
    this.createListTitle = 'Create New List',
    this.renameListTitle = 'Rename List',
    this.listNameHint = 'e.g., Sunday Brunch, Smoothies...',
    this.saveListLabel = 'Save List',
    this.renameLabel = 'Rename',
    this.shareListLabel = 'Share List',
    this.deleteListLabel = 'Delete List',
    this.searchHint = 'Search saved items or brands...',
    this.addAllLabel = 'Add All',
    this.selectLabel = 'Select',
    this.cancelSelectLabel = 'Done',
    this.addSelectedPrefix = 'Add',
    this.moveToListLabel = 'Move to List',
    this.removeLabel = 'Remove',
    this.sortLabel = 'Sort',
    this.inStockFilterLabel = 'In Stock',
    this.priceDroppedFilterLabel = 'Price Dropped',
    this.offersFilterLabel = 'Offers',
    this.addCtaLabel = 'ADD',
    this.notifyMeLabel = 'Notify Me',
    this.notifiedLabel = 'Notified ✓',
    this.swapLabel = 'Swap',
    this.outOfStockLabel = 'Out of stock',
    this.chooseVariantTitle = 'Choose Pack Size',
    this.addNoteLabel = 'Add Note',
    this.openBrandLabel = 'Open Brand Store',
    this.noteHint = 'Add a quick note (e.g., for weekend halwa)',
    this.saveNoteLabel = 'Save Note',
    this.swapTitle = 'Similar In-Stock Picks',
    this.buyAgainTitle = 'Buy Again',
    this.pairedTitle = 'Pairs With Your Wishlist',
    this.emptyTitle = 'Your wishlist is waiting',
    this.emptySubtitle =
        'Save your daily staples, snacks & fresh picks for one-tap reordering.',
    this.emptyCollectionTitle = 'No items in this list yet',
    this.emptyCollectionSubtitle =
        'Move saved products here or browse essentials to build this list.',
    this.emptyFilteredTitle = 'No matching saved items',
    this.emptyFilteredSubtitle =
        'Try clearing filters or searching a different item.',
    this.exploreCtaLabel = 'Explore Essentials',
    this.clearFiltersLabel = 'Clear Filters',
    this.removedMessage = 'Removed from Wishlist',
    this.undoLabel = 'Undo',
    this.viewCartLabel = 'View Cart',
    this.itemsSuffix = 'items',
    this.minsSuffix = 'mins',
    this.offSuffix = '% OFF',
    this.readySuffix = 'ready',
    this.priceDroppedBannerSuffix = 'price dropped',
    this.saveMorePrefix = 'Save ',
    this.retryLabel = 'Retry',
  });

  final String screenTitle;
  final String savedSuffix;
  final String offMrpSuffix;
  final String newListLabel;
  final String createListTooltip;
  final String createListTitle;
  final String renameListTitle;
  final String listNameHint;
  final String saveListLabel;
  final String renameLabel;
  final String shareListLabel;
  final String deleteListLabel;
  final String searchHint;
  final String addAllLabel;
  final String selectLabel;
  final String cancelSelectLabel;
  final String addSelectedPrefix;
  final String moveToListLabel;
  final String removeLabel;
  final String sortLabel;
  final String inStockFilterLabel;
  final String priceDroppedFilterLabel;
  final String offersFilterLabel;
  final String addCtaLabel;
  final String notifyMeLabel;
  final String notifiedLabel;
  final String swapLabel;
  final String outOfStockLabel;
  final String chooseVariantTitle;
  final String addNoteLabel;
  final String openBrandLabel;
  final String noteHint;
  final String saveNoteLabel;
  final String swapTitle;
  final String buyAgainTitle;
  final String pairedTitle;
  final String emptyTitle;
  final String emptySubtitle;
  final String emptyCollectionTitle;
  final String emptyCollectionSubtitle;
  final String emptyFilteredTitle;
  final String emptyFilteredSubtitle;
  final String exploreCtaLabel;
  final String clearFiltersLabel;
  final String removedMessage;
  final String undoLabel;
  final String viewCartLabel;
  final String itemsSuffix;
  final String minsSuffix;
  final String offSuffix;
  final String readySuffix;
  final String priceDroppedBannerSuffix;
  final String saveMorePrefix;
  final String retryLabel;

  factory WishlistUiLabels.fromJson(Map<String, dynamic> json) {
    String s(String k, String fallback) {
      final val = json[k]?.toString() ?? '';
      return val.isNotEmpty ? val : fallback;
    }

    return WishlistUiLabels(
      screenTitle: s('screenTitle', 'Wishlist'),
      savedSuffix: s('savedSuffix', 'saved'),
      offMrpSuffix: s('offMrpSuffix', 'off MRP'),
      newListLabel: s('newListLabel', 'New'),
      createListTooltip: s('createListTooltip', 'Create list'),
      createListTitle: s('createListTitle', 'Create New List'),
      renameListTitle: s('renameListTitle', 'Rename List'),
      listNameHint: s('listNameHint', 'e.g., Sunday Brunch, Smoothies...'),
      saveListLabel: s('saveListLabel', 'Save List'),
      renameLabel: s('renameLabel', 'Rename'),
      shareListLabel: s('shareListLabel', 'Share List'),
      deleteListLabel: s('deleteListLabel', 'Delete List'),
      searchHint: s('searchHint', 'Search saved items or brands...'),
      addAllLabel: s('addAllLabel', 'Add All'),
      selectLabel: s('selectLabel', 'Select'),
      cancelSelectLabel: s('cancelSelectLabel', 'Done'),
      addSelectedPrefix: s('addSelectedPrefix', 'Add'),
      moveToListLabel: s('moveToListLabel', 'Move to List'),
      removeLabel: s('removeLabel', 'Remove'),
      sortLabel: s('sortLabel', 'Sort'),
      inStockFilterLabel: s('inStockFilterLabel', 'In Stock'),
      priceDroppedFilterLabel: s('priceDroppedFilterLabel', 'Price Dropped'),
      offersFilterLabel: s('offersFilterLabel', 'Offers'),
      addCtaLabel: s('addCtaLabel', 'ADD'),
      notifyMeLabel: s('notifyMeLabel', 'Notify Me'),
      notifiedLabel: s('notifiedLabel', 'Notified ✓'),
      swapLabel: s('swapLabel', 'Swap'),
      outOfStockLabel: s('outOfStockLabel', 'Out of stock'),
      chooseVariantTitle: s('chooseVariantTitle', 'Choose Pack Size'),
      addNoteLabel: s('addNoteLabel', 'Add Note'),
      openBrandLabel: s('openBrandLabel', 'Open Brand Store'),
      noteHint: s('noteHint', 'Add a quick note (e.g., for weekend halwa)'),
      saveNoteLabel: s('saveNoteLabel', 'Save Note'),
      swapTitle: s('swapTitle', 'Similar In-Stock Picks'),
      buyAgainTitle: s('buyAgainTitle', 'Buy Again'),
      pairedTitle: s('pairedTitle', 'Pairs With Your Wishlist'),
      emptyTitle: s('emptyTitle', 'Your wishlist is waiting'),
      emptySubtitle: s(
        'emptySubtitle',
        'Save your daily staples, snacks & fresh picks for one-tap reordering.',
      ),
      emptyCollectionTitle:
          s('emptyCollectionTitle', 'No items in this list yet'),
      emptyCollectionSubtitle: s(
        'emptyCollectionSubtitle',
        'Move saved products here or browse essentials to build this list.',
      ),
      emptyFilteredTitle:
          s('emptyFilteredTitle', 'No matching saved items'),
      emptyFilteredSubtitle: s(
        'emptyFilteredSubtitle',
        'Try clearing filters or searching a different item.',
      ),
      exploreCtaLabel: s('exploreCtaLabel', 'Explore Essentials'),
      clearFiltersLabel: s('clearFiltersLabel', 'Clear Filters'),
      removedMessage: s('removedMessage', 'Removed from Wishlist'),
      undoLabel: s('undoLabel', 'Undo'),
      viewCartLabel: s('viewCartLabel', 'View Cart'),
      itemsSuffix: s('itemsSuffix', 'items'),
      minsSuffix: s('minsSuffix', 'mins'),
      offSuffix: s('offSuffix', '% OFF'),
      readySuffix: s('readySuffix', 'ready'),
      priceDroppedBannerSuffix:
          s('priceDroppedBannerSuffix', 'price dropped'),
      saveMorePrefix: s('saveMorePrefix', 'Save '),
      retryLabel: s('retryLabel', 'Retry'),
    );
  }
}

class WishlistPageResult {
  const WishlistPageResult({
    required this.items,
    required this.summary,
    this.nextCursor = '',
    this.hasMore = false,
  });

  final List<WishlistItemModel> items;
  final WishlistSummaryModel summary;
  final String nextCursor;
  final bool hasMore;
}

class WishlistFeedResponse {
  const WishlistFeedResponse({
    required this.collections,
    required this.items,
    required this.summary,
    required this.uiLabels,
    required this.sortOptions,
    this.buyAgain = const [],
    this.pairedWithSaved = const [],
    this.nextCursor = '',
    this.hasMore = false,
  });

  final List<WishlistCollectionModel> collections;
  final List<WishlistItemModel> items;
  final WishlistSummaryModel summary;
  final WishlistUiLabels uiLabels;
  final List<WishlistSortOption> sortOptions;
  final List<WishlistItemModel> buyAgain;
  final List<WishlistItemModel> pairedWithSaved;
  final String nextCursor;
  final bool hasMore;
}
