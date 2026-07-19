import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:get/get.dart';

class BannerRepository extends GetxController {
  final NetworkService _networkService = NetworkService();

  Future<List<BannerModel>> fetchBanners() async {
    try {
      final response = await _networkService.get(ApiConstants.banners);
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

      return list
          .map((item) => BannerModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      throw 'Something went wrong while fetching banners: $e';
    }
  }
}
