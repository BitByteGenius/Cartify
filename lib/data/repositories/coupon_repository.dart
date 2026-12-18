import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/features/shop/models/coupon_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Contract for validating and retrieving promotional coupons.
abstract class CouponDataSource {
  Future<CouponModel?> getCoupon(String code, {CancelToken? cancelToken});
}

class CouponRepositoryProvider {
  CouponRepositoryProvider._();

  static CouponDataSource create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockCouponRepository();
    }
    return RemoteCouponRepository(apiClient ?? ApiClient.instance);
  }
}

class MockCouponRepository implements CouponDataSource {
  MockCouponRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static final List<CouponModel> _coupons = mockCouponsJson
      .map((e) => CouponModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  @override
  Future<CouponModel?> getCoupon(
    String code, {
    CancelToken? cancelToken,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future.delayed(simulatedLatency);
    }
    final normalized = code.trim().toUpperCase();
    for (final coupon in _coupons) {
      if (coupon.code.toUpperCase() == normalized && coupon.isActive) {
        return coupon;
      }
    }
    return null;
  }
}

class RemoteCouponRepository implements CouponDataSource {
  RemoteCouponRepository(this._client);

  final ApiClient _client;

  @override
  Future<CouponModel?> getCoupon(
    String code, {
    CancelToken? cancelToken,
  }) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    final response = await _client.get(
      '${ApiConstants.coupons}/$normalized',
      cancelToken: cancelToken,
    );
    final dynamic responseData = response.data;
    if (responseData == null) return null;

    final Map<String, dynamic> data;
    if (responseData is Map && responseData['data'] is Map) {
      data = Map<String, dynamic>.from(responseData['data'] as Map);
    } else if (responseData is Map) {
      data = Map<String, dynamic>.from(responseData);
    } else {
      return null;
    }

    return CouponModel.fromJson(data);
  }
}

/// GetX facade kept for controller bindings; delegates to [CouponDataSource].
class CouponRepository extends GetxController {
  CouponRepository({CouponDataSource? dataSource})
      : _dataSource = dataSource ?? CouponRepositoryProvider.create();

  static CouponRepository get instance => Get.find();

  final CouponDataSource _dataSource;

  Future<CouponModel?> getCoupon(String code, {CancelToken? cancelToken}) {
    return _dataSource.getCoupon(code, cancelToken: cancelToken);
  }
}
