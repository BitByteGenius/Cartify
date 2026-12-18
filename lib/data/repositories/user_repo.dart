import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/data/services/user_api.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

abstract class UserDataSource {
  Future<UserModel> fetchUserDetails();
  Future<void> updateUserDetails(UserModel user);
  Future<void> updateSingleField(Map<String, dynamic> body);
  Future<void> removeUserRecord();
  Future<String> uploadImage(XFile image);
}

class UserRepositoryProvider {
  UserRepositoryProvider._();

  static UserDataSource create() {
    if (AppEnv.useMockApi) {
      return MockUserRepository();
    }
    return RemoteUserRepository(UserApi.instance);
  }
}

class MockUserRepository implements UserDataSource {
  UserModel _cachedUser =
      UserModel.fromJson(Map<String, dynamic>.from(mockDefaultUserJson));

  @override
  Future<UserModel> fetchUserDetails() async => _cachedUser;

  @override
  Future<void> updateUserDetails(UserModel user) async {
    _cachedUser = user;
  }

  @override
  Future<void> updateSingleField(Map<String, dynamic> body) async {
    final json = _cachedUser.toJson()
      ..['_id'] = _cachedUser.id
      ..addAll(body);
    _cachedUser = UserModel.fromJson(json);
  }

  @override
  Future<void> removeUserRecord() async {
    _cachedUser = UserModel.empty();
  }

  @override
  Future<String> uploadImage(XFile image) async => image.path;
}

class RemoteUserRepository implements UserDataSource {
  RemoteUserRepository(this._userApi);

  final UserApi _userApi;

  @override
  Future<UserModel> fetchUserDetails() async {
    final response = await _userApi.getProfile();
    return UserModel.fromJson(
      Map<String, dynamic>.from(response.data['data'] as Map),
    );
  }

  @override
  Future<void> updateUserDetails(UserModel user) async {
    await _userApi.updateProfile(user.toJson());
  }

  @override
  Future<void> updateSingleField(Map<String, dynamic> body) async {
    await _userApi.updateField(body);
  }

  @override
  Future<void> removeUserRecord() async {
    await _userApi.deleteAccount();
  }

  @override
  Future<String> uploadImage(XFile image) async {
    final response = await _userApi.uploadProfileImage(image);
    return (response.data['imageUrl'] ?? '').toString();
  }
}

class UserRepo extends GetxController {
  UserRepo({UserDataSource? dataSource})
      : _dataSource = dataSource ?? UserRepositoryProvider.create();

  static UserRepo get instance => Get.find();

  final UserDataSource _dataSource;

  Future<UserModel> fetchUserDetails() => _dataSource.fetchUserDetails();

  Future<void> updateUserDetails(UserModel user) =>
      _dataSource.updateUserDetails(user);

  Future<void> updateSingleField(Map<String, dynamic> body) =>
      _dataSource.updateSingleField(body);

  Future<void> removeUserRecord() => _dataSource.removeUserRecord();

  Future<String> uploadImage(XFile image) => _dataSource.uploadImage(image);
}
