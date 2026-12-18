import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_storefront_payload.dart';
import 'package:cartify/data/services/address_api_service.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:get/get.dart';

abstract class AddressDataSource {
  Future<List<AddressModel>> getAddresses();
  Future<void> addAddress(AddressModel address);
  Future<void> updateAddress(AddressModel address);
  Future<void> deleteAddress(String id);
  Future<void> selectAddress(String id);
}

class AddressRepositoryProvider {
  AddressRepositoryProvider._();

  static AddressDataSource create() {
    if (AppEnv.useMockApi) {
      return MockAddressRepository();
    }
    return RemoteAddressRepository(AddressApi.instance);
  }
}

class MockAddressRepository implements AddressDataSource {
  final List<AddressModel> _addresses = mockAddressesJson
      .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();

  @override
  Future<List<AddressModel>> getAddresses() async {
    return List<AddressModel>.unmodifiable(_addresses);
  }

  @override
  Future<void> addAddress(AddressModel address) async {
    final created = address.id.isEmpty
        ? AddressModel(
            id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
            name: address.name,
            phoneNumber: address.phoneNumber,
            street: address.street,
            postalCode: address.postalCode,
            city: address.city,
            state: address.state,
            country: address.country,
            selectedAddress: _addresses.isEmpty || address.selectedAddress,
          )
        : address;
    if (created.selectedAddress) {
      for (final item in _addresses) {
        item.selectedAddress = false;
      }
    }
    _addresses.add(created);
  }

  @override
  Future<void> updateAddress(AddressModel address) async {
    final idx = _addresses.indexWhere((a) => a.id == address.id);
    if (idx >= 0) {
      _addresses[idx] = address;
    }
  }

  @override
  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((a) => a.id == id);
  }

  @override
  Future<void> selectAddress(String id) async {
    for (final item in _addresses) {
      item.selectedAddress = item.id == id;
    }
  }
}

class RemoteAddressRepository implements AddressDataSource {
  RemoteAddressRepository(this._api);

  final AddressApi _api;

  @override
  Future<List<AddressModel>> getAddresses() async {
    final response = await _api.getAddresses();
    if (response.data['success'] == true) {
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      return data
          .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  @override
  Future<void> addAddress(AddressModel address) async {
    final response = await _api.addAddress(address.toJson());
    if (response.data['success'] != true) {
      throw Exception(response.data['message']);
    }
  }

  @override
  Future<void> updateAddress(AddressModel address) async {
    final response = await _api.updateAddress(address.id, address.toJson());
    if (response.data['success'] != true) {
      throw Exception(response.data['message']);
    }
  }

  @override
  Future<void> deleteAddress(String id) async {
    final response = await _api.deleteAddress(id);
    if (response.data['success'] != true) {
      throw Exception(response.data['message']);
    }
  }

  @override
  Future<void> selectAddress(String id) async {
    final response = await _api.selectAddress(id);
    if (response.data['success'] != true) {
      throw Exception(response.data['message']);
    }
  }
}

class AddressRepository extends GetxController {
  AddressRepository({AddressDataSource? dataSource})
      : _dataSource = dataSource ?? AddressRepositoryProvider.create();

  static AddressRepository get instance => Get.find();

  final AddressDataSource _dataSource;

  Future<List<AddressModel>> getAddresses() => _dataSource.getAddresses();

  Future<void> addAddress(AddressModel address) =>
      _dataSource.addAddress(address);

  Future<void> updateAddress(AddressModel address) =>
      _dataSource.updateAddress(address);

  Future<void> deleteAddress(String id) => _dataSource.deleteAddress(id);

  Future<void> selectAddress(String id) => _dataSource.selectAddress(id);
}
