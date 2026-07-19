import 'package:cartify/features/shop/models/brand_model.dart';
import 'package:cartify/features/shop/models/product_attributes_model.dart';
import 'package:cartify/features/shop/models/product_variation_model.dart';

class ProductModel {
  String id;
  int stock;
  String? sku;
  double price;
  String title;
  DateTime? date;
  double? salePrice;
  String thumbnail;
  bool? isFeatured;
  BrandModel? brand;
  String? description;
  String? categoryId;
  List<String>? images;
  String productType;
  List<ProductAttributeModel>? productAttributes;
  List<ProductVariationModel>? productVariations;

  ProductModel({
    required this.id,
    required this.title,
    required this.stock,
    required this.price,
    required this.thumbnail,
    required this.productType,
    this.sku,
    this.brand,
    this.date,
    this.images,
    this.salePrice = 0.0,
    this.isFeatured,
    this.categoryId,
    this.description,
    this.productAttributes,
    this.productVariations,
  });

  // Create Empty func for clean code
  static ProductModel empty() => ProductModel(
        id: '',
        title: '',
        stock: 0,
        price: 0,
        thumbnail: '',
        productType: '',
      );

  //Json format
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'SKU': sku,
      'Title': title,
      'Stock': stock,
      'Price': price,
      'Images': images ?? [],
      'Thumbnail': thumbnail,
      'SalePrice': salePrice,
      'IsFeatured': isFeatured,
      'CategoryId': categoryId,
      'Brand': brand?.toJson(),
      'Description': description,
      'ProductType': productType,
      'ProductAttributes': productAttributes != null
          ? productAttributes!.map((e) => e.toJson()).toList()
          : [],
      'ProductVariations': productVariations != null
          ? productVariations!.map((e) => e.toJson()).toList()
          : [],
    };
  }

  // Map Json-oriented map to model
  factory ProductModel.fromJson(Map<String, dynamic> json, [String? id]) {
    if (json.isEmpty) return ProductModel.empty();
    return ProductModel(
      id: id ?? json['id'] ?? json['_id'] ?? json['Id'] ?? '',
      sku: json['SKU'] ?? json['sku'],
      title: json['Title'] ?? json['title'] ?? '',
      stock: json['Stock'] ?? json['stock'] ?? 0,
      isFeatured: json['IsFeatured'] ?? json['isFeatured'] ?? false,
      price: double.parse((json['Price'] ?? json['price'] ?? 0.0).toString()),
      salePrice: double.parse((json['SalePrice'] ?? json['salePrice'] ?? 0.0).toString()),
      thumbnail: json['Thumbnail'] ?? json['thumbnail'] ?? '',
      categoryId: json['CategoryId'] ?? json['categoryId'] ?? '',
      description: json['Description'] ?? json['description'] ?? '',
      productType: json['ProductType'] ?? json['productType'] ?? '',
      brand: json['Brand'] != null
          ? BrandModel.fromJson(Map<String, dynamic>.from(json['Brand']))
          : json['brand'] != null
              ? BrandModel.fromJson(Map<String, dynamic>.from(json['brand']))
              : null,
      images: json['Images'] != null
          ? List<String>.from(json['Images'])
          : json['images'] != null
              ? List<String>.from(json['images'])
              : [],
      productAttributes: json['ProductAttributes'] != null
          ? (json['ProductAttributes'] as List<dynamic>).map((e) => ProductAttributeModel.fromJson(e)).toList()
          : json['productAttributes'] != null
              ? (json['productAttributes'] as List<dynamic>).map((e) => ProductAttributeModel.fromJson(e)).toList()
              : [],
      productVariations: json['ProductVariations'] != null
          ? (json['ProductVariations'] as List<dynamic>).map((e) => ProductVariationModel.fromJson(e)).toList()
          : json['productVariations'] != null
              ? (json['productVariations'] as List<dynamic>).map((e) => ProductVariationModel.fromJson(e)).toList()
              : [],
    );
  }
}
