import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/coupon_model.dart';
import 'package:get/get.dart';

class CouponRepository extends GetxController {
  static CouponRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Validate a coupon against `/api/coupons/:code`.
  ///
  /// Falls back to [GroceryDummyData] only on connectivity/network failure,
  /// never masking real 4xx validation errors from a running backend.
  Future<CouponModel?> getCoupon(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    try {
      final response = await _networkService.get(
        '${ApiConstants.coupons}/$normalized',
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
    } on ApiException catch (e) {
      // Preserve explicit backend validation responses (400/404)
      if (e.statusCode != null) {
        throw e.message;
      }
      if (GroceryDummyData.enabled) {
        return GroceryDummyData.findCoupon(normalized);
      }
      throw e.message;
    } catch (e) {
      if (GroceryDummyData.enabled) {
        return GroceryDummyData.findCoupon(normalized);
      }
      throw 'Something went wrong while validating coupon: $e';
    }
  }
}
