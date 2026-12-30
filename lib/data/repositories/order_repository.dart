import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Contract for reading user order history and creating new orders.
abstract class OrderDataSource {
  Future<List<OrderModel>> fetchUserOrders(
    String userId, {
    CancelToken? cancelToken,
  });

  Future<OrderModel> saveOrder(
    OrderModel order, {
    String? idempotencyKey,
    CancelToken? cancelToken,
  });
}

class OrderRepositoryProvider {
  OrderRepositoryProvider._();

  static OrderDataSource create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockOrderRepository();
    }
    return RemoteOrderRepository(apiClient ?? ApiClient.instance);
  }
}

class MockOrderRepository implements OrderDataSource {
  MockOrderRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static final List<OrderModel> _seedOrders = mockOrdersJson
      .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  @override
  Future<List<OrderModel>> fetchUserOrders(
    String userId, {
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final localRaw = THiveStorage.getOrders();
    if (localRaw.isNotEmpty) {
      return localRaw.map(OrderModel.fromJson).toList();
    }
    return _seedOrders;
  }

  @override
  Future<OrderModel> saveOrder(
    OrderModel order, {
    String? idempotencyKey,
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final existing = THiveStorage.getOrders();
    await THiveStorage.saveOrders([order.toJson(), ...existing]);
    return order;
  }
}

class RemoteOrderRepository implements OrderDataSource {
  RemoteOrderRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<OrderModel>> fetchUserOrders(
    String userId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _client.get(
        ApiConstants.orders,
        cancelToken: cancelToken,
      );
      final dynamic responseData = response.data;
      final List<dynamic> list;
      if (responseData is List) {
        list = responseData;
      } else if (responseData is Map && responseData['data'] is List) {
        list = responseData['data'] as List<dynamic>;
      } else if (responseData is Map && responseData['orders'] is List) {
        list = responseData['orders'] as List<dynamic>;
      } else {
        list = const [];
      }

      final remoteOrders = list
          .whereType<Map>()
          .map((doc) => OrderModel.fromJson(Map<String, dynamic>.from(doc)))
          .toList();
      await THiveStorage.saveOrders(
        remoteOrders.map((o) => o.toJson()).toList(),
      );
      return remoteOrders;
    } on ApiException catch (e) {
      if (e.statusCode == 401) throw e.message;
      final localRaw = THiveStorage.getOrders();
      if (localRaw.isNotEmpty) {
        return localRaw.map(OrderModel.fromJson).toList();
      }
      throw e.message;
    }
  }

  @override
  Future<OrderModel> saveOrder(
    OrderModel order, {
    String? idempotencyKey,
    CancelToken? cancelToken,
  }) async {
    final key = idempotencyKey ??
        'ord_${order.userId}_${DateTime.now().microsecondsSinceEpoch}';
    final response = await _client.post(
      ApiConstants.orders,
      data: order.toJson(),
      headers: {'Idempotency-Key': key},
      cancelToken: cancelToken,
    );
    final dynamic data = response.data;
    final savedOrder = (data is Map && data['data'] is Map)
        ? OrderModel.fromJson(Map<String, dynamic>.from(data['data'] as Map))
        : order;
    final existing = THiveStorage.getOrders();
    await THiveStorage.saveOrders([savedOrder.toJson(), ...existing]);
    return savedOrder;
  }
}

/// GetX facade kept for bindings/controllers; delegates to [OrderDataSource].
class OrderRepository extends GetxController {
  OrderRepository({OrderDataSource? dataSource})
      : _dataSource = dataSource ?? OrderRepositoryProvider.create();

  static OrderRepository get instance => Get.find();

  final OrderDataSource _dataSource;

  Future<List<OrderModel>> fetchUserOrders(String userId) {
    return _dataSource.fetchUserOrders(userId);
  }

  Future<OrderModel> saveOrder(OrderModel order, {String? idempotencyKey}) {
    return _dataSource.saveOrder(order, idempotencyKey: idempotencyKey);
  }
}
