import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:get/get.dart';

class BannerRepository extends GetxController {
  static BannerRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  Future<List<BannerModel>> fetchBanners() async {
    try {
      final response = await _networkService.get(
        ApiConstants.banners,
        queryParameters: {'active': true},
      );
      final dynamic responseData = response.data;

      final List<dynamic> list;
      if (responseData is List) {
        list = responseData;
      } else if (responseData is Map && responseData['data'] is List) {
        list = responseData['data'];
      } else if (responseData is Map && responseData['banners'] is List) {
        list = responseData['banners'];
      } else {
        list = [];
      }

      final banners = list
          .map((item) => BannerModel.fromJson(Map<String, dynamic>.from(item)))
          .where((b) => b.active)
          .toList();

      if (banners.isNotEmpty) return banners;
      if (GroceryDummyData.enabled) return GroceryDummyData.banners;
      return [];
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'Banner API unavailable, using GroceryDummyData: $e',
        );
        return GroceryDummyData.banners;
      }
      throw 'Something went wrong while fetching banners: $e';
    }
  }
}
