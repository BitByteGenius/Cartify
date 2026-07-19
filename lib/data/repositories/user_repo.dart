import 'package:cartify/data/services/user_api.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class UserRepo extends GetxController {
  static UserRepo get instance => Get.find();

  final UserApi _userApi = UserApi.instance;

  /// Get Logged-in User
  Future<UserModel> fetchUserDetails() async {
    try {
      final response = await _userApi.getProfile();

      return UserModel.fromJson(
        response.data["data"],
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Update Complete Profile
  Future<void> updateUserDetails(UserModel user) async {
    try {
      await _userApi.updateProfile(user.toJson());
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Update Single Field
  Future<void> updateSingleField(
    Map<String, dynamic> body,
  ) async {
    try {
      await _userApi.updateField(body);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Delete Account
  Future<void> removeUserRecord() async {
    try {
      await _userApi.deleteAccount();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  /// Upload Profile Image
  Future<String> uploadImage(
    XFile image,
  ) async {
    try {
      final response =
          await _userApi.uploadProfileImage(image);

      return response.data["imageUrl"];
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}