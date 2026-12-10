class BrandModel {
  String id;
  String name;
  String image;
  bool? isFeatured;
  int? productsCount;

  BrandModel({
    required this.id,
    required this.image,
    required this.name,
    this.isFeatured,
    this.productsCount,
  });

  static BrandModel empty() => BrandModel(id: '', image: '', name: '');

  Map<String, Object?> toJson() {
    return {
      'Id': id,
      'Name': name,
      'Images': image,
      'ProductCount': productsCount,
      'IsFeatured': isFeatured,
    };
  }

  factory BrandModel.fromJson(Map<String, dynamic> document) {
    if (document.isEmpty) return BrandModel.empty();
    final rawCount = document['ProductCount'] ??
        document['productsCount'] ??
        document['productCount'];
    return BrandModel(
      id: (document['Id'] ?? document['id'] ?? document['_id'] ?? '').toString(),
      image: (document['Images'] ?? document['image'] ?? '').toString(),
      name: (document['Name'] ?? document['name'] ?? '').toString(),
      isFeatured: document['IsFeatured'] ?? document['isFeatured'],
      productsCount: rawCount is num
          ? rawCount.toInt()
          : int.tryParse(rawCount?.toString() ?? ''),
    );
  }
}
