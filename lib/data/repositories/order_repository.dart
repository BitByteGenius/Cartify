import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:get/get.dart';

class OrderRepository extends GetxController {
  static OrderRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Fetch orders placed by the current authenticated user, caching locally
  /// and falling back gracefully to [GroceryDummyData] when offline.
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

      final remoteOrders = list
          .map((doc) => OrderModel.fromJson(Map<String, dynamic>.from(doc)))
          .toList();

      await THiveStorage.saveOrders(
        remoteOrders.map((o) => o.toJson()).toList(),
      );
      return remoteOrders;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        throw e.message;
      }
      return _localOrDummyOrders(e.message);
    } catch (e) {
      return _localOrDummyOrders(e.toString());
    }
  }

  List<OrderModel> _localOrDummyOrders(String error) {
    final localRaw = THiveStorage.getOrders();
    final localOrders = localRaw.map(OrderModel.fromJson).toList();
    if (localOrders.isNotEmpty) return localOrders;
    if (GroceryDummyData.enabled) return GroceryDummyData.orders;
    throw 'Something went wrong while fetching order history: $error';
  }

  /// Place a new order against `POST /api/orders`, caching locally on fallback.
  Future<OrderModel> saveOrder(OrderModel order) async {
    try {
      final response = await _networkService.post(
        ApiConstants.orders,
        data: order.toJson(),
      );
      final dynamic data = response.data;
      final savedOrder = (data is Map && data['data'] is Map)
          ? OrderModel.fromJson(Map<String, dynamic>.from(data['data']))
          : order;
      await _cacheOrderLocally(savedOrder);
      return savedOrder;
    } on ApiException catch (e) {
      if (e.statusCode != null && e.statusCode! >= 400 && e.statusCode! < 500) {
        throw e.message;
      }
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning('Order API unreachable, saved locally: ${e.message}');
        await _cacheOrderLocally(order);
        return order;
      }
      throw e.message;
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning('Order API unreachable, saved locally: $e');
        await _cacheOrderLocally(order);
        return order;
      }
      throw 'Something went wrong while saving your order details: $e';
    }
  }

  Future<void> _cacheOrderLocally(OrderModel order) async {
    final existing = THiveStorage.getOrders();
    final updated = [order.toJson(), ...existing];
    await THiveStorage.saveOrders(updated);
  }
}
