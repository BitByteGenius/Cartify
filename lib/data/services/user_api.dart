import 'package:cartify/common/network/dio_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class UserApi {
  UserApi._();

  static final UserApi instance = UserApi._();

  final Dio _dio = DioClient.dio;

  /// ========================================
  /// GET PROFILE
  ///
  /// GET /users/profile
  /// ========================================
  Future<Response> getProfile() async {
    return await _dio.get(ApiConstants.userProfile);
  }

  /// ========================================
  /// UPDATE PROFILE
  ///
  /// PUT /users/profile
  /// ========================================
  Future<Response> updateProfile(
      Map<String, dynamic> body) async {
    return await _dio.put(
      ApiConstants.userProfile,
      data: body,
    );
  }

  /// ========================================
  /// UPDATE SINGLE FIELD
  ///
  /// PATCH /users/profile
  /// ========================================
  Future<Response> updateField(
      Map<String, dynamic> body) async {
    return await _dio.patch(
      ApiConstants.userProfile,
      data: body,
    );
  }

  /// ========================================
  /// DELETE ACCOUNT
  ///
  /// DELETE /users/profile
  /// ========================================
  Future<Response> deleteAccount() async {
    return await _dio.delete(ApiConstants.userProfile);
  }

  /// ========================================
  /// UPLOAD PROFILE IMAGE
  ///
  /// POST /users/profile/image
  /// ========================================
  Future<Response> uploadProfileImage(
      XFile image) async {
    FormData formData = FormData.fromMap({
      "image": await MultipartFile.fromFile(image.path),
    });

    return await _dio.post(
      ApiConstants.userProfileImage,
      data: formData,
    );
  }
}