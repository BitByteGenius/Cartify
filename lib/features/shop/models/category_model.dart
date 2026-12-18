class CategoryModel {
  final String id;
  final String name;
  final String? parentId;
  String image;
  final bool isActive;
  final bool isFeatured;
  final DateTime? updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.parentId,
    required this.image,
    this.isActive = true,
    required this.isFeatured,
    this.updatedAt,
  });

  /// Empty Model
  static CategoryModel empty() => CategoryModel(
        id: '',
        name: '',
        image: '',
        isFeatured: false,
      );

  /// Convert Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'parentId': parentId,
      'image': image,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create CategoryModel from JSON
  factory CategoryModel.fromJson(
    Map<String, dynamic> data,
    String documentId,
  ) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is String) {
        return DateTime.tryParse(val);
      }
      return null;
    }

    return CategoryModel(
      id: documentId.isNotEmpty
          ? documentId
          : (data['id'] ?? data['_id'] ?? '').toString(),
      name: (data['name'] ?? data['Name'] ?? '').toString(),
      parentId: (data['parentId'] ?? data['ParentId'])?.toString(),
      image: (data['image'] ?? data['Image'] ?? '').toString(),
      isActive: (data['isActive'] ?? data['IsActive'] ?? true) == true,
      isFeatured: (data['isFeatured'] ?? data['IsFeatured'] ?? false) == true,
      updatedAt: parseDate(data['updatedAt']),
    );
  }
}