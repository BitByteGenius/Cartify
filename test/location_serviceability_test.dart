import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/data/repositories/location_repository.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/models/location_models.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _OfflineLocationRepository extends MockLocationRepository {
  @override
  Future<ServiceabilityResultModel> resolveCoordinates({
    required double lat,
    required double lng,
    double? accuracyMeters,
    dio.CancelToken? cancelToken,
  }) async {
    throw const NetworkException(message: 'No internet connection.');
  }
}

void main() {
  tearDown(Get.reset);

  test('CityModel converts GeoJSON [lng, lat] to (centerLat, centerLng) and rejects Null Island', () {
    final city = CityModel.fromJson({
      'id': 'city-itarhi',
      'name': 'Itarhi',
      'state': 'Bihar',
      'slug': 'itarhi-bihar',
      'status': 'active',
      'center': {
        'type': 'Point',
        'coordinates': [84.0085, 25.4896],
      },
      'deliveryRadiusKm': 8,
      'displayMeta': {
        'tagline': 'Fresh essentials',
        'estimatedEtaMin': 25,
      },
    });

    expect(city.centerLat, 25.4896);
    expect(city.centerLng, 84.0085);
    expect(city.hasCenter, isTrue);
    expect(city.isActive, isTrue);
    expect(city.estimatedEtaMin, 25);

    final nullIsland = CityModel.fromJson({
      'id': 'bad',
      'name': 'Bad',
      'state': 'Bihar',
      'center': {
        'type': 'Point',
        'coordinates': [0, 0],
      },
    });
    expect(nullIsland.hasCenter, isFalse);
    expect(nullIsland.centerLat, isNull);
    expect(nullIsland.centerLng, isNull);
  });

  test('AddressModel parses GeoJSON [lng, lat] and emits { lat, lng } in toJson()', () {
    final address = AddressModel.fromJson({
      '_id': 'addr-1',
      'name': 'Home',
      'phoneNumber': '9999999999',
      'street': 'Main Road',
      'postalCode': '802123',
      'city': 'Itarhi',
      'state': 'Bihar',
      'country': 'IN',
      'location': {
        'type': 'Point',
        'coordinates': [84.0085, 25.4896],
      },
      'lastServiceability': 'SERVICEABLE',
    });

    expect(address.hasCoordinates, isTrue);
    expect(address.locationLat, 25.4896);
    expect(address.locationLng, 84.0085);
    expect(address.pinCode, '802123');
    expect(address.lastServiceability, 'SERVICEABLE');

    final json = address.toJson();
    expect(json['lat'], 25.4896);
    expect(json['lng'], 84.0085);
    expect(json.containsKey('location'), isFalse);
  });

  test('ApiException parses structured HTTP 422 code, message, and details', () {
    final err = dio.DioException(
      requestOptions: dio.RequestOptions(path: '/v1/orders'),
      type: dio.DioExceptionType.badResponse,
      response: dio.Response(
        requestOptions: dio.RequestOptions(path: '/v1/orders'),
        statusCode: 422,
        data: {
          'code': 'OUT_OF_RADIUS',
          'message': "Sorry! We currently don't deliver to your location.",
          'details': {'distanceKm': 12.4},
        },
      ),
    );

    final mapped = ApiException.fromDioError(err);
    expect(mapped, isA<UnprocessableEntityException>());
    expect(mapped.statusCode, 422);
    expect(mapped.code, 'OUT_OF_RADIUS');
    expect(mapped.message, "Sorry! We currently don't deliver to your location.");
    expect(mapped.details?['distanceKm'], 12.4);
  });

  test('MockLocationRepository uses spherical distance for Itarhi (8 km), coming_soon, and unmatched cities', () async {
    final repo = MockLocationRepository();

    // Inside Itarhi 8 km radius
    final inside = await repo.resolveCoordinates(lat: 25.495, lng: 84.015);
    expect(inside.code, ServiceabilityCode.serviceable);
    expect(inside.serviceable, isTrue);
    expect(inside.canAddToCart, isTrue);
    expect(inside.canCheckout, isTrue);
    expect(inside.city?.name, 'Itarhi');

    // Inside Buxar coming_soon radius
    final comingSoon = await repo.resolveCoordinates(lat: 25.565, lng: 83.978);
    expect(comingSoon.code, ServiceabilityCode.comingSoon);
    expect(comingSoon.serviceable, isFalse);
    expect(comingSoon.canAddToCart, isFalse);
    expect(
      comingSoon.message,
      "Coming Soon! We're working hard to bring our services to your city.",
    );

    // Outside all radii
    final outside = await repo.resolveCoordinates(lat: 26.2, lng: 84.5);
    expect(outside.code, ServiceabilityCode.outOfRadius);
    expect(outside.serviceable, isFalse);
    expect(outside.message, "Sorry! We currently don't deliver to your location.");

    // Unmatched manual city search
    final notListed = await repo.checkCity(cityName: 'Unknown Town', state: 'Bihar');
    expect(notListed.code, ServiceabilityCode.cityNotListed);
    expect(notListed.message, "We haven't launched in your city yet. Stay tuned!");

    // Waitlist submission
    final waitlist = await repo.joinWaitlist(
      searchedCityText: 'Dumraon',
      stateText: 'Bihar',
      source: 'manual',
    );
    expect(waitlist['success'], isTrue);
  });

  test('LocationController broadcasts cityVersion on city change and preserves display label offline', () async {
    final repo = MockLocationRepository();
    final controller = LocationController(
      autoInitialize: false,
      repository: repo,
    );
    Get.put(controller);

    final initialVersion = controller.cityVersion.value;

    final res1 = await controller.selectManualCity(
      cityName: 'Itarhi',
      state: 'Bihar',
    );
    expect(res1?.code, ServiceabilityCode.serviceable);
    expect(controller.selectedCityId.value, 'city-itarhi');
    expect(controller.cityVersion.value, initialVersion + 1);
    expect(controller.canAddToCart, isTrue);

    // Selecting Patna increments cityVersion again
    final res2 = await controller.selectManualCity(
      cityName: 'Patna',
      state: 'Bihar',
    );
    expect(res2?.code, ServiceabilityCode.serviceable);
    expect(controller.cityVersion.value, initialVersion + 2);

    // Resolving outside radius blocks add-to-cart / checkout
    final out = await controller.resolveLatLng(lat: 26.5, lng: 85.9);
    expect(out?.code, ServiceabilityCode.outOfRadius);
    expect(controller.canAddToCart, isFalse);
    expect(controller.canCheckout, isFalse);

    // Offline silent revalidation retains last known label instead of falsely clearing
    final offlineController = LocationController(
      autoInitialize: false,
      repository: _OfflineLocationRepository(),
    );
    offlineController.currentAddress.value = 'Itarhi, Bihar';
    offlineController.latitude.value = 25.495;
    offlineController.longitude.value = 84.015;
    await offlineController.silentRevalidate();
    expect(offlineController.isOfflineRevalidation.value, isTrue);
    expect(offlineController.currentAddress.value, 'Itarhi, Bihar');
  });
}
