import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_app_config_payload.dart';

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
      isServiceable: json['isServiceable'] as bool? ?? true,
      etaMinutes: (json['etaMinutes'] as num?)?.toInt() ?? 15,
      message: json['message']?.toString(),
    );
  }
}

abstract class LocationRepository {
  Future<List<String>> fetchLocationTypes();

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
  @override
  Future<List<String>> fetchLocationTypes() async {
    final raw = mockAppConfigJson['locationTypes'] as List<dynamic>? ?? const [];
    return raw.map((e) => e.toString()).toList();
  }

  @override
  Future<ServiceabilityResult> checkServiceability({
    required double latitude,
    required double longitude,
  }) async {
    return const ServiceabilityResult(
      isServiceable: true,
      etaMinutes: 12,
      message: 'Express delivery active in your area',
    );
  }
}

class RemoteLocationRepository implements LocationRepository {
  RemoteLocationRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  @override
  Future<List<String>> fetchLocationTypes() {
    return _client.getCached<List<String>>(
      cacheKey: 'location_types_v1',
      path: ApiConstants.appConfig,
      parser: (raw) {
        final Map<String, dynamic> payload = (raw is Map && raw['data'] is Map)
            ? Map<String, dynamic>.from(raw['data'] as Map)
            : (raw is Map
                ? Map<String, dynamic>.from(raw)
                : const <String, dynamic>{});
        final types = payload['locationTypes'] as List<dynamic>? ?? const [];
        return types.isNotEmpty
            ? types.map((e) => e.toString()).toList()
            : const ['Home', 'Office', 'Other'];
      },
    );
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
    final raw = response.data;
    final map = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map
            ? Map<String, dynamic>.from(raw)
            : const <String, dynamic>{});
    return ServiceabilityResult.fromJson(map);
  }
}
