import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final String status;
  final double totalAmount;
  final DateTime orderDate;
  final String paymentMethod;
  final AddressModel? address;
  final CartItemModel items;
  final DateTime? deliveryDate;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.totalAmount,
    required this.orderDate,
    required this.paymentMethod,
    this.address,
    required this.items,
    this.deliveryDate,
  });

  /// Order Status
  String get orderStatusText {
    if (status.isEmpty) return 'Pending';
    return status[0].toUpperCase() + status.substring(1);
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'status': status,
      'totalAmount': totalAmount,
      'orderDate': orderDate.toIso8601String(),
      'paymentMethod': paymentMethod,
      'address': address?.toJson(),
      'items': items.toJson(),
      'deliveryDate': deliveryDate?.toIso8601String(),
    };
  }

  /// Factory from JSON
  factory OrderModel.fromJson(
    Map<String, dynamic> json, [
    String? id,
  ]) {
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
      if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
      return DateTime.now();
    }

    return OrderModel(
      id: id ?? json['id'] ?? json['_id'] ?? '',
      userId: (json['userId'] ?? '').toString(),
      status: (json['status'] ?? 'processing').toString(),
      totalAmount: double.tryParse((json['totalAmount'] ?? 0).toString()) ?? 0.0,
      orderDate: parseDate(json['orderDate']),
      paymentMethod: (json['paymentMethod'] ?? 'Google Pay').toString(),
      address: json['address'] is Map
          ? AddressModel.fromJson(
              Map<String, dynamic>.from(json['address']),
            )
          : null,
      items: json['items'] is Map
          ? CartItemModel.fromJson(
              Map<String, dynamic>.from(json['items']),
            )
          : CartItemModel.empty(),
      deliveryDate: json['deliveryDate'] != null
          ? parseDate(json['deliveryDate'])
          : null,
    );
  }
}