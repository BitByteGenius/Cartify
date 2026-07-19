class CouponModel {
  final String id;
  final String code;
  final double discountAmount;
  final double minAmount;
  final bool isActive;
  final DateTime expiryDate;

  CouponModel({
    required this.id,
    required this.code,
    required this.discountAmount,
    required this.minAmount,
    required this.isActive,
    required this.expiryDate,
  });

  // Empty model
  static CouponModel empty() => CouponModel(
        id: '',
        code: '',
        discountAmount: 0.0,
        minAmount: 0.0,
        isActive: false,
        expiryDate: DateTime.now(),
      );

  // Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'discountAmount': discountAmount,
      'minAmount': minAmount,
      'isActive': isActive,
      'expiryDate': expiryDate.toIso8601String(),
    };
  }

  // Factory from JSON
  factory CouponModel.fromJson(Map<String, dynamic> json, [String? id]) {
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
      if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
      return DateTime.now();
    }

    return CouponModel(
      id: id ?? json['id'] ?? json['_id'] ?? '',
      code: json['code'] ?? '',
      discountAmount: (json['discountAmount'] ?? 0.0).toDouble(),
      minAmount: (json['minAmount'] ?? 0.0).toDouble(),
      isActive: json['isActive'] ?? false,
      expiryDate: parseDate(json['expiryDate']),
    );
  }
}
