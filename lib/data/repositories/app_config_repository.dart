import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_app_config_payload.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';

abstract class AppConfigRepository {
  AppConfigModel? getCachedSync() => null;

  Future<AppConfigModel> fetchConfig({bool forceRefresh = false});
}

class AppConfigRepositoryProvider {
  AppConfigRepositoryProvider._();

  static AppConfigRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockAppConfigRepository();
    }
    return RemoteAppConfigRepository(apiClient: apiClient);
  }
}

class MockAppConfigRepository implements AppConfigRepository {
  @override
  AppConfigModel? getCachedSync() => AppConfigModel.fromJson(mockAppConfigJson);

  @override
  Future<AppConfigModel> fetchConfig({bool forceRefresh = false}) async {
    return AppConfigModel.fromJson(mockAppConfigJson);
  }
}

class RemoteAppConfigRepository implements AppConfigRepository {
  RemoteAppConfigRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  @override
  AppConfigModel? getCachedSync() => null;

  @override
  Future<AppConfigModel> fetchConfig({bool forceRefresh = false}) {
    return _client.getCached<AppConfigModel>(
      cacheKey: 'app_config_v1',
      path: ApiConstants.appConfig,
      forceRefresh: forceRefresh,
      parser: (raw) {
        if (raw is Map && raw['data'] is Map) {
          return AppConfigModel.fromJson(
            Map<String, dynamic>.from(raw['data'] as Map),
          );
        }
        if (raw is Map) {
          return AppConfigModel.fromJson(Map<String, dynamic>.from(raw));
        }
        return AppConfigModel.empty;
      },
    );
  }
}
