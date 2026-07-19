class BannerModel {
  String imageUrl;
  final String targetScreen;
  final bool active;

  BannerModel({
    required this.imageUrl,
    required this.targetScreen,
    this.active = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'ImageUrl': imageUrl,
      'TargetScreen': targetScreen,
      'Active': active,
    };
  }

  factory BannerModel.fromJson(Map<String, dynamic> data) {
    return BannerModel(
      imageUrl: data['imageUrl'] ?? data['ImageUrl'] ?? '',
      targetScreen: data['targetScreen'] ?? data['TargetScreen'] ?? '',
      active: data['active'] ?? data['Active'] ?? true,
    );
  }
}
