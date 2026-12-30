import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_app_config_payload.dart';
import 'package:cartify/data/mock/mock_location_payload.dart';
import 'package:cartify/features/shop/models/location_models.dart';
import 'package:dio/dio.dart';

class ServiceabilityResult {
  const ServiceabilityResult({
    required this.isServiceable,
    required this.etaMinutes,
    this.message,
  });

  final bool isServiceable;
  final int etaMinutes;
  final String? message;

  factory ServiceabilityResult.fromJson(Map<String, dynamic> json) {
    return ServiceabilityResult(
      isServiceable: json['isServiceable'] as bool? ??
          json['serviceable'] as bool? ??
          true,
      etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 15,
      message: json['message']?.toString(),
    );
  }
}

abstract class LocationRepository {
  Future<List<String>> fetchLocationTypes();

  Future<LocationConfigModel> fetchLocationConfig({CancelToken? cancelToken});

  Future<List<CityModel>> fetchCities({
    String? q,
    String? state,
    String? status,
    String? cursor,
    int limit = 30,
    CancelToken? cancelToken,
  });

  Future<ServiceabilityResultModel> resolveCoordinates({
    required double lat,
    required double lng,
    double? accuracyMeters,
    CancelToken? cancelToken,
  });

  Future<ServiceabilityResultModel> checkCity({
    String? cityId,
    String? cityName,
    String? state,
    CancelToken? cancelToken,
  });

  Future<List<GeocodeSuggestionModel>> geocodeSearch({
    required String query,
    String? sessionToken,
    CancelToken? cancelToken,
  });

  Future<ReverseGeocodeModel> reverseGeocode({
    required double lat,
    required double lng,
    CancelToken? cancelToken,
  });

  Future<Map<String, dynamic>> joinWaitlist({
    required String searchedCityText,
    String? stateText,
    double? lat,
    double? lng,
    String? matchedCityId,
    String source = 'manual',
    String? contact,
  });

  Future<ServiceabilityResult> checkServiceability({
    required double latitude,
    required double longitude,
  });
}

class LocationRepositoryProvider {
  LocationRepositoryProvider._();

  static LocationRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockLocationRepository();
    }
    return RemoteLocationRepository(apiClient: apiClient);
  }
}

class MockLocationRepository implements LocationRepository {
  MockLocationRepository({this.debugForceCheckout422 = false});

  /// Debug-only flag for QA testing of HTTP 422 checkout fallback UI.
  bool debugForceCheckout422;

  static final List<CityModel> _cities = mockCitiesJson
      .map((json) => CityModel.fromJson(Map<String, dynamic>.from(json)))
      .toList(growable: false);

  static final LocationConfigModel _config =
      LocationConfigModel.fromJson(mockLocationConfigJson);

  @override
  Future<List<String>> fetchLocationTypes() async {
    final raw = mockAppConfigJson['locationTypes'] as List<dynamic>? ?? const [];
    return raw.map((e) => e.toString()).toList();
  }

  @override
  Future<LocationConfigModel> fetchLocationConfig({
    CancelToken? cancelToken,
  }) async {
    return _config;
  }

  @override
  Future<List<CityModel>> fetchCities({
    String? q,
    String? state,
    String? status,
    String? cursor,
    int limit = 30,
    CancelToken? cancelToken,
  }) async {
    final qLower = (q ?? '').trim().toLowerCase();
    final stateLower = (state ?? '').trim().toLowerCase();
    final statusLower = (status ?? '').trim().toLowerCase();

    return _cities.where((c) {
      if (stateLower.isNotEmpty && c.state.toLowerCase() != stateLower) {
        return false;
      }
      if (statusLower.isNotEmpty && c.status.toLowerCase() != statusLower) {
        return false;
      }
      if (qLower.isNotEmpty) {
        return c.name.toLowerCase().contains(qLower) ||
            c.state.toLowerCase().contains(qLower);
      }
      return true;
    }).take(limit).toList();
  }

  @override
  Future<ServiceabilityResultModel> resolveCoordinates({
    required double lat,
    required double lng,
    double? accuracyMeters,
    CancelToken? cancelToken,
  }) async {
    if (!isValidLatLng(lat, lng)) {
      throw const UnprocessableEntityException(
        message: 'Invalid coordinates provided.',
        code: 'INVALID_COORDINATES',
      );
    }

    CityModel? bestActive;
    double? bestActiveDist;
    CityModel? nearestComingSoon;
    double? bestCsDist;
    CityModel? nearestAny;
    double? nearestAnyDist;

    for (final city in _cities) {
      if (!city.hasCenter) continue;
      final dist = haversineDistanceKm(lat, lng, city.centerLat!, city.centerLng!);
      if (nearestAnyDist == null || dist < nearestAnyDist) {
        nearestAny = city;
        nearestAnyDist = dist;
      }
      if (city.status == 'active' && dist <= city.deliveryRadiusKm) {
        if (bestActiveDist == null || dist < bestActiveDist) {
          bestActive = city;
          bestActiveDist = dist;
        }
      } else if (city.status == 'coming_soon' && dist <= city.deliveryRadiusKm) {
        if (bestCsDist == null || dist < bestCsDist) {
          nearestComingSoon = city;
          bestCsDist = dist;
        }
      }
    }

    final accuracyWarn = accuracyMeters != null && accuracyMeters > 100;

    if (bestActive != null) {
      return ServiceabilityResultModel(
        code: ServiceabilityCode.serviceable,
        serviceable: true,
        canBrowse: true,
        canAddToCart: true,
        canCheckout: true,
        message: 'Delivery is active in ${bestActive.name}.',
        city: bestActive,
        distanceKm: double.parse(bestActiveDist!.toStringAsFixed(2)),
        radiusKm: bestActive.deliveryRadiusKm,
        accuracyWarning: accuracyWarn,
        activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
      );
    }

    if (nearestComingSoon != null) {
      return ServiceabilityResultModel(
        code: ServiceabilityCode.comingSoon,
        serviceable: false,
        canBrowse: true,
        canAddToCart: false,
        canCheckout: false,
        message: _config.comingSoonMessage,
        city: nearestComingSoon,
        distanceKm: double.parse(bestCsDist!.toStringAsFixed(2)),
        radiusKm: nearestComingSoon.deliveryRadiusKm,
        accuracyWarning: accuracyWarn,
        nearestCity: NearestCitySummary(
          name: nearestComingSoon.name,
          state: nearestComingSoon.state,
          status: nearestComingSoon.status,
          distanceKm: double.parse(bestCsDist.toStringAsFixed(2)),
        ),
        activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
      );
    }

    return ServiceabilityResultModel(
      code: ServiceabilityCode.outOfRadius,
      serviceable: false,
      canBrowse: false,
      canAddToCart: false,
      canCheckout: false,
      message: _config.outOfRadiusMessage,
      distanceKm: nearestAnyDist != null
          ? double.parse(nearestAnyDist.toStringAsFixed(2))
          : null,
      radiusKm: nearestAny?.deliveryRadiusKm,
      accuracyWarning: accuracyWarn,
      nearestCity: nearestAny != null && nearestAnyDist != null
          ? NearestCitySummary(
              name: nearestAny.name,
              state: nearestAny.state,
              status: nearestAny.status,
              distanceKm: double.parse(nearestAnyDist.toStringAsFixed(2)),
            )
          : null,
      activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
    );
  }

  @override
  Future<ServiceabilityResultModel> checkCity({
    String? cityId,
    String? cityName,
    String? state,
    CancelToken? cancelToken,
  }) async {
    CityModel? match;
    for (final city in _cities) {
      if (cityId != null && cityId.isNotEmpty && city.id == cityId) {
        match = city;
        break;
      }
      if (cityName != null &&
          cityName.trim().isNotEmpty &&
          city.name.toLowerCase() == cityName.trim().toLowerCase() &&
          (state == null ||
              state.trim().isEmpty ||
              city.state.toLowerCase() == state.trim().toLowerCase())) {
        match = city;
        break;
      }
    }

    if (match == null) {
      return ServiceabilityResultModel(
        code: ServiceabilityCode.cityNotListed,
        serviceable: false,
        canBrowse: false,
        canAddToCart: false,
        canCheckout: false,
        message: _config.cityNotListedMessage,
        activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
      );
    }

    if (match.status == 'active') {
      return ServiceabilityResultModel(
        code: ServiceabilityCode.serviceable,
        serviceable: true,
        canBrowse: true,
        canAddToCart: true,
        canCheckout: true,
        message: 'Delivery is active in ${match.name}.',
        city: match,
        radiusKm: match.deliveryRadiusKm,
        requiresAddressVerification: true,
        activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
      );
    }

    if (match.status == 'coming_soon') {
      return ServiceabilityResultModel(
        code: ServiceabilityCode.comingSoon,
        serviceable: false,
        canBrowse: true,
        canAddToCart: false,
        canCheckout: false,
        message: _config.comingSoonMessage,
        city: match,
        radiusKm: match.deliveryRadiusKm,
        activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
      );
    }

    return ServiceabilityResultModel(
      code: ServiceabilityCode.cityInactive,
      serviceable: false,
      canBrowse: false,
      canAddToCart: false,
      canCheckout: false,
      message: _config.outOfRadiusMessage,
      city: match,
      activeCitySuggestions: _cities.where((c) => c.isActive).toList(),
    );
  }

  @override
  Future<List<GeocodeSuggestionModel>> geocodeSearch({
    required String query,
    String? sessionToken,
    CancelToken? cancelToken,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    return _cities
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.state.toLowerCase().contains(q))
        .map((c) => GeocodeSuggestionModel(
              placeId: c.id,
              title: '${c.name}, ${c.state}',
              subtitle: c.tagline,
              lat: c.centerLat,
              lng: c.centerLng,
              city: c.name,
              state: c.state,
            ))
        .toList();
  }

  @override
  Future<ReverseGeocodeModel> reverseGeocode({
    required double lat,
    required double lng,
    CancelToken? cancelToken,
  }) async {
    final resolved = await resolveCoordinates(lat: lat, lng: lng);
    final city = resolved.city;
    return ReverseGeocodeModel(
      formattedAddress: city != null
          ? '${city.name}, ${city.state}'
          : '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
      city: city?.name ?? '',
      state: city?.state ?? '',
      country: 'IN',
    );
  }

  @override
  Future<Map<String, dynamic>> joinWaitlist({
    required String searchedCityText,
    String? stateText,
    double? lat,
    double? lng,
    String? matchedCityId,
    String source = 'manual',
    String? contact,
  }) async {
    return {
      'success': true,
      'message': _config.waitlistSubmittedMessage,
      'data': {
        'searchedCityText': searchedCityText,
        'stateText': stateText ?? '',
        'source': source,
        'requestCount': 1,
      },
    };
  }

  @override
  Future<ServiceabilityResult> checkServiceability({
    required double latitude,
    required double longitude,
  }) async {
    final resolved = await resolveCoordinates(lat: latitude, lng: longitude);
    return ServiceabilityResult(
      isServiceable: resolved.serviceable,
      etaMinutes: resolved.city?.estimatedEtaMin ?? 25,
      message: resolved.message,
    );
  }
}

class RemoteLocationRepository implements LocationRepository {
  RemoteLocationRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map && raw['data'] is Map) {
      return Map<String, dynamic>.from(raw['data'] as Map);
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return const <String, dynamic>{};
  }

  @override
  Future<List<String>> fetchLocationTypes() {
    return _client.getCached<List<String>>(
      cacheKey: 'location_types_v1',
      path: ApiConstants.appConfig,
      parser: (raw) {
        final payload = _unwrapMap(raw);
        final types = payload['locationTypes'] as List<dynamic>? ?? const [];
        return types.isNotEmpty
            ? types.map((e) => e.toString()).toList()
            : const ['Home', 'Office', 'Other'];
      },
    );
  }

  @override
  Future<LocationConfigModel> fetchLocationConfig({CancelToken? cancelToken}) {
    return _client.getCached<LocationConfigModel>(
      cacheKey: 'location_config_v1',
      path: ApiConstants.locationConfig,
      cancelToken: cancelToken,
      parser: (raw) => LocationConfigModel.fromJson(_unwrapMap(raw)),
    );
  }

  @override
  Future<List<CityModel>> fetchCities({
    String? q,
    String? state,
    String? status,
    String? cursor,
    int limit = 30,
    CancelToken? cancelToken,
  }) async {
    final query = <String, dynamic>{'limit': limit};
    if (q != null && q.trim().isNotEmpty) query['q'] = q.trim();
    if (state != null && state.trim().isNotEmpty) query['state'] = state.trim();
    if (status != null && status.trim().isNotEmpty) {
      query['status'] = status.trim();
    }
    if (cursor != null && cursor.isNotEmpty) query['cursor'] = cursor;

    final response = await _client.get(
      ApiConstants.locationCities,
      queryParameters: query,
      cancelToken: cancelToken,
    );
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List)
        ? raw['data'] as List<dynamic>
        : const [];
    return list
        .whereType<Map>()
        .map((e) => CityModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<ServiceabilityResultModel> resolveCoordinates({
    required double lat,
    required double lng,
    double? accuracyMeters,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.locationResolveCoordinates,
      data: {
        'lat': lat,
        'lng': lng,
        'accuracyMeters': ?accuracyMeters,
      },
      cancelToken: cancelToken,
    );
    return ServiceabilityResultModel.fromJson(_unwrapMap(response.data));
  }

  @override
  Future<ServiceabilityResultModel> checkCity({
    String? cityId,
    String? cityName,
    String? state,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      ApiConstants.locationCheckCity,
      data: {
        if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
        if (cityName != null && cityName.trim().isNotEmpty)
          'cityName': cityName.trim(),
        if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
      },
      cancelToken: cancelToken,
    );
    return ServiceabilityResultModel.fromJson(_unwrapMap(response.data));
  }

  @override
  Future<List<GeocodeSuggestionModel>> geocodeSearch({
    required String query,
    String? sessionToken,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      ApiConstants.locationGeocodeSearch,
      queryParameters: {
        'q': query.trim(),
        if (sessionToken != null && sessionToken.isNotEmpty)
          'sessionToken': sessionToken,
      },
      cancelToken: cancelToken,
    );
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List)
        ? raw['data'] as List<dynamic>
        : const [];
    return list
        .whereType<Map>()
        .map((e) => GeocodeSuggestionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<ReverseGeocodeModel> reverseGeocode({
    required double lat,
    required double lng,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      ApiConstants.locationReverseGeocode,
      queryParameters: {'lat': lat, 'lng': lng},
      cancelToken: cancelToken,
    );
    return ReverseGeocodeModel.fromJson(_unwrapMap(response.data));
  }

  @override
  Future<Map<String, dynamic>> joinWaitlist({
    required String searchedCityText,
    String? stateText,
    double? lat,
    double? lng,
    String? matchedCityId,
    String source = 'manual',
    String? contact,
  }) async {
    final response = await _client.post(
      ApiConstants.locationWaitlist,
      data: {
        'searchedCityText': searchedCityText.trim(),
        if (stateText != null && stateText.trim().isNotEmpty)
          'stateText': stateText.trim(),
        if (lat != null && lng != null && isValidLatLng(lat, lng)) ...{
          'lat': lat,
          'lng': lng,
        },
        if (matchedCityId != null && matchedCityId.isNotEmpty)
          'matchedCityId': matchedCityId,
        'source': source,
        if (contact != null && contact.trim().isNotEmpty)
          'contact': contact.trim(),
      },
    );
    return response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : const {};
  }

  @override
  Future<ServiceabilityResult> checkServiceability({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _client.get(
      ApiConstants.locationServiceability,
      queryParameters: {'lat': latitude, 'lng': longitude},
    );
    return ServiceabilityResult.fromJson(_unwrapMap(response.data));
  }
}
