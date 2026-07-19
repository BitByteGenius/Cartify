import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:get/get.dart';

class OrderRepository extends GetxController {
  static OrderRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Fetch all orders placed by the current user
  Future<List<OrderModel>> fetchUserOrders(String userId) async {
    try {
      final response = await _networkService.get(ApiConstants.orders);
      final dynamic responseData = response.data;

      final List<dynamic> list;
      if (responseData is List) {
        list = responseData;
      } else if (responseData is Map && responseData['data'] is List) {
        list = responseData['data'];
      } else if (responseData is Map && responseData['orders'] is List) {
        list = responseData['orders'];
      } else {
        list = [];
      }

      return list.map((doc) => OrderModel.fromJson(Map<String, dynamic>.from(doc))).toList();
    } catch (e) {
      throw 'Something went wrong while fetching order history: $e';
    }
  }

  /// Save a new order when checkout is completed
  Future<void> saveOrder(OrderModel order) async {
    try {
      await _networkService.post(ApiConstants.orders, data: order.toJson());
    } catch (e) {
      throw 'Something went wrong while saving your order details: $e';
    }
  }
}
