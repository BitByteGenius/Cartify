import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_location_payload.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/features/shop/models/location_models.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:dio/dio.dart';

/// Contract for local persistence & remote synchronization of the user's cart.
abstract class CartRepository {
  Future<List<CartItemModel>> fetchCart({CancelToken? cancelToken});

  Future<List<CartItemModel>> syncCart(
    List<CartItemModel> items, {
    CancelToken? cancelToken,
  });

  Future<CartSwitchLocationResultModel> switchLocation({
    String? cityId,
    String? addressId,
    bool confirmRemove = false,
    CancelToken? cancelToken,
  });

  Future<Map<String, dynamic>> validateCart({
    String? cityId,
    String? addressId,
    double? lat,
    double? lng,
    CancelToken? cancelToken,
  });
}

class CartRepositoryProvider {
  CartRepositoryProvider._();

  static CartRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockCartRepository();
    }
    return RemoteCartRepository(apiClient ?? ApiClient.instance);
  }
}

class MockCartRepository implements CartRepository {
  @override
  Future<List<CartItemModel>> fetchCart({CancelToken? cancelToken}) async {
    return THiveStorage.getCart().map(CartItemModel.fromJson).toList();
  }

  @override
  Future<List<CartItemModel>> syncCart(
    List<CartItemModel> items, {
    CancelToken? cancelToken,
  }) async {
    await THiveStorage.saveCart(items.map((e) => e.toJson()).toList());
    return items;
  }

  @override
  Future<CartSwitchLocationResultModel> switchLocation({
    String? cityId,
    String? addressId,
    bool confirmRemove = false,
    CancelToken? cancelToken,
  }) async {
    final items = THiveStorage.getCart();
    if (!confirmRemove && items.isNotEmpty) {
      return CartSwitchLocationResultModel(
        remainingItems: items,
        removedItems: const [mockCartSwitchRemovedItem],
        requiresConfirmation: true,
      );
    }
    return CartSwitchLocationResultModel(
      remainingItems: items,
      removedItems: const [],
      requiresConfirmation: false,
    );
  }

  @override
  Future<Map<String, dynamic>> validateCart({
    String? cityId,
    String? addressId,
    double? lat,
    double? lng,
    CancelToken? cancelToken,
  }) async {
    return {
      'valid': true,
      'unavailableItems': const [],
    };
  }
}

class RemoteCartRepository implements CartRepository {
  RemoteCartRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<CartItemModel>> fetchCart({CancelToken? cancelToken}) async {
    try {
      final response = await _client.get(
        ApiConstants.cartSync,
        cancelToken: cancelToken,
      );
      final list = _extractItems(response.data);
      await THiveStorage.saveCart(list.map((e) => e.toJson()).toList());
      return list;
    } catch (_) {
      return THiveStorage.getCart().map(CartItemModel.fromJson).toList();
    }
  }

  @override
  Future<List<CartItemModel>> syncCart(
    List<CartItemModel> items, {
    CancelToken? cancelToken,
  }) async {
    final serialized = items.map((e) => e.toJson()).toList();
    await THiveStorage.saveCart(serialized);
    try {
      final response = await _client.post(
        ApiConstants.cartSync,
        data: {'items': serialized},
        cancelToken: cancelToken,
      );
      final synced = _extractItems(response.data);
      return synced.isNotEmpty ? synced : items;
    } catch (_) {
      return items;
    }
  }

  @override
  Future<CartSwitchLocationResultModel> switchLocation({
    String? cityId,
    String? addressId,
    bool confirmRemove = false,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.cartSwitchLocation,
      data: {
        if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
        if (addressId != null && addressId.isNotEmpty) 'addressId': addressId,
        'confirmRemove': confirmRemove,
      },
      cancelToken: cancelToken,
    );
    final raw = response.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map
            ? Map<String, dynamic>.from(raw)
            : const <String, dynamic>{});
    return CartSwitchLocationResultModel.fromJson(map);
  }

  @override
  Future<Map<String, dynamic>> validateCart({
    String? cityId,
    String? addressId,
    double? lat,
    double? lng,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.cartValidate,
      data: {
        if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
        if (addressId != null && addressId.isNotEmpty) 'addressId': addressId,
        if (lat != null && lng != null && isValidLatLng(lat, lng)) ...{
          'lat': lat,
          'lng': lng,
        },
      },
      cancelToken: cancelToken,
    );
    final raw = response.data;
    return (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map
            ? Map<String, dynamic>.from(raw)
            : const <String, dynamic>{});
  }

  List<CartItemModel> _extractItems(dynamic raw) {
    final List<dynamic> list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map && raw['items'] is List) {
      list = raw['items'] as List<dynamic>;
    } else if (raw is Map && raw['data'] is Map && raw['data']['items'] is List) {
      list = raw['data']['items'] as List<dynamic>;
    } else {
      return const [];
    }
    return list
        .whereType<Map>()
        .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
