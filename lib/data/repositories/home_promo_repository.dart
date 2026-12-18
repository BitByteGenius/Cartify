import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_home_promo_payload.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';

/// Repository contract for the OjiKart dynamic top promo header
/// (category icon tabs, hero greeting config, and Bento promo cards).
abstract class HomePromoRepository {
  HomePromoConfig? getCachedSync() => null;

  Future<HomePromoConfig> fetchHomePromoConfig({bool forceRefresh = false});

  Future<List<HeaderTabModel>> fetchHeaderTabs();

  Future<HeroSectionConfig> fetchHeroConfig();

  Future<List<PromoBannerModel>> fetchPromoBanners();
}

/// Switches cleanly between [MockHomePromoRepository] and
/// [RemoteHomePromoRepository] using [AppEnv.useMockApi].
class HomePromoRepositoryProvider {
  HomePromoRepositoryProvider._();

  static bool get useMock => AppEnv.useMockApi;

  static HomePromoRepository create({ApiClient? apiClient}) {
    if (useMock) {
      return MockHomePromoRepository();
    }
    return RemoteHomePromoRepository(apiClient: apiClient);
  }
}

/// Production-structured mock repository reading JSON payloads from `data/mock/`.
class MockHomePromoRepository implements HomePromoRepository {
  MockHomePromoRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static HomePromoConfig get defaultConfig =>
      HomePromoConfig.fromJson(mockHomePromoJson);

  static List<HeaderTabModel> get defaultTabs => defaultConfig.tabs;
  static HeroSectionConfig get defaultHeroConfig => defaultConfig.heroConfig;
  static List<PromoBannerModel> get defaultBentoBanners =>
      defaultConfig.bentoBanners;

  @override
  HomePromoConfig? getCachedSync() =>
      simulatedLatency == Duration.zero ? defaultConfig : null;

  @override
  Future<HomePromoConfig> fetchHomePromoConfig({
    bool forceRefresh = false,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return defaultConfig;
  }

  @override
  Future<List<HeaderTabModel>> fetchHeaderTabs() async {
    final config = await fetchHomePromoConfig();
    return config.tabs;
  }

  @override
  Future<HeroSectionConfig> fetchHeroConfig() async {
    final config = await fetchHomePromoConfig();
    return config.heroConfig;
  }

  @override
  Future<List<PromoBannerModel>> fetchPromoBanners() async {
    final config = await fetchHomePromoConfig();
    return config.bentoBanners;
  }
}

/// Remote API repository fetching live dynamic tabs, hero config, and
/// Bento promo banners from backend with TTL response caching.
class RemoteHomePromoRepository implements HomePromoRepository {
  RemoteHomePromoRepository({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient.instance;

  final ApiClient _client;

  @override
  HomePromoConfig? getCachedSync() => null;

  @override
  Future<HomePromoConfig> fetchHomePromoConfig({bool forceRefresh = false}) {
    return _client.getCached<HomePromoConfig>(
      cacheKey: 'home_promo_config_v1',
      path: ApiConstants.homePromoConfig,
      forceRefresh: forceRefresh,
      parser: (raw) {
        final Map<String, dynamic> payload;
        if (raw is Map && raw['data'] is Map) {
          payload = Map<String, dynamic>.from(raw['data'] as Map);
        } else if (raw is Map) {
          payload = Map<String, dynamic>.from(raw);
        } else {
          payload = const {};
        }
        return HomePromoConfig.fromJson(payload);
      },
    );
  }

  @override
  Future<List<HeaderTabModel>> fetchHeaderTabs() async {
    final config = await fetchHomePromoConfig();
    return config.tabs;
  }

  @override
  Future<HeroSectionConfig> fetchHeroConfig() async {
    final config = await fetchHomePromoConfig();
    return config.heroConfig;
  }

  @override
  Future<List<PromoBannerModel>> fetchPromoBanners() async {
    final config = await fetchHomePromoConfig();
    return config.bentoBanners;
  }
}
