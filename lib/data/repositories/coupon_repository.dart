import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/features/shop/models/coupon_model.dart';
import 'package:get/get.dart';

class CouponRepository extends GetxController {
  static CouponRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Check if a coupon is valid
  Future<CouponModel?> getCoupon(String code) async {
    try {
      final response = await _networkService.get(
        '${ApiConstants.coupons}/${code.trim().toUpperCase()}',
      );
      final dynamic responseData = response.data;
      if (responseData == null) return null;

      final Map<String, dynamic> data;
      if (responseData is Map && responseData['data'] != null) {
        data = Map<String, dynamic>.from(responseData['data']);
      } else if (responseData is Map) {
        data = Map<String, dynamic>.from(responseData);
      } else {
        return null;
      }

      return CouponModel.fromJson(data);
    } catch (e) {
      throw 'Something went wrong while validating coupon: $e';
    }
  }
}
