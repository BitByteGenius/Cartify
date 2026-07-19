import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/dio_client.dart';
import 'package:dio/dio.dart';

class AddressApi {
  AddressApi._();

  static final AddressApi instance = AddressApi._();

  final Dio _dio = DioClient.dio;

  /// ========================================
  /// GET ALL ADDRESSES
  ///
  /// GET /users/address
  /// ========================================
  Future<Response> getAddresses() async {
    return await _dio.get(ApiConstants.address);
  }

  /// ========================================
  /// ADD ADDRESS
  ///
  /// POST /users/address
  /// ========================================
  Future<Response> addAddress(
    Map<String, dynamic> body,
  ) async {
    return await _dio.post(
      ApiConstants.address,
      data: body,
    );
  }

  /// ========================================
  /// UPDATE ADDRESS
  ///
  /// PUT /users/address/:id
  /// ========================================
  Future<Response> updateAddress(
    String id,
    Map<String, dynamic> body,
  ) async {
    return await _dio.put(
      "${ApiConstants.address}/$id",
      data: body,
    );
  }

  /// ========================================
  /// DELETE ADDRESS
  ///
  /// DELETE /users/address/:id
  /// ========================================
  Future<Response> deleteAddress(String id) async {
    return await _dio.delete(
      "${ApiConstants.address}/$id",
    );
  }

  /// ========================================
  /// SELECT DEFAULT ADDRESS
  ///
  /// PATCH /users/address/:id/select
  /// ========================================
  Future<Response> selectAddress(String id) async {
    return await _dio.patch(
      "${ApiConstants.address}/$id/select",
    );
  }
}