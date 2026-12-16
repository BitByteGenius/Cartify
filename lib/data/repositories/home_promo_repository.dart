import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:cartify/routes/routes.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:flutter/material.dart';

/// Repository contract for the OjiKart dynamic top promo header
/// (category icon tabs, hero greeting config, and Bento promo cards).
abstract class HomePromoRepository {
  Future<HomePromoConfig> fetchHomePromoConfig();

  Future<List<HeaderTabModel>> fetchHeaderTabs();

  Future<HeroSectionConfig> fetchHeroConfig();

  Future<List<PromoBannerModel>> fetchPromoBanners();
}

/// Switches cleanly between [MockHomePromoRepository] and
/// [RemoteHomePromoRepository] for backend-driven configuration.
class HomePromoRepositoryProvider {
  HomePromoRepositoryProvider._();

  /// Flip to `false` when the live backend `/home/promo-config` endpoint is ready.
  static bool useMock = true;

  static HomePromoRepository create({NetworkService? networkService}) {
    if (useMock) {
      return MockHomePromoRepository();
    }
    return RemoteHomePromoRepository(networkService: networkService);
  }
}

/// Production-structured mock repository mirroring the exact OjiKart schema.
class MockHomePromoRepository implements HomePromoRepository {
  MockHomePromoRepository({this.simulatedLatency = Duration.zero});

  final Duration simulatedLatency;

  static const List<HeaderTabModel> defaultTabs = [
    HeaderTabModel(
      id: 'all',
      title: 'All',
      iconKey: 'all_grid',
      isDefault: true,
      sortOrder: 0,
    ),
    HeaderTabModel(
      id: 'cat_fruits_veg',
      title: 'Fruits & Vegetables',
      iconKey: 'fruits_veg',
      categoryId: 'cat_fruits_veg',
      sortOrder: 1,
    ),
    HeaderTabModel(
      id: 'cat_dairy_eggs',
      title: 'Dairy & Eggs',
      iconKey: 'dairy',
      categoryId: 'cat_dairy_eggs',
      sortOrder: 2,
    ),
    HeaderTabModel(
      id: 'cat_bakery',
      title: 'Bakery',
      iconKey: 'bakery',
      categoryId: 'cat_bakery',
      sortOrder: 3,
    ),
    HeaderTabModel(
      id: 'cat_pantry',
      title: 'Pantry',
      iconKey: 'pantry',
      categoryId: 'cat_pantry',
      sortOrder: 4,
    ),
    HeaderTabModel(
      id: 'cat_beverages',
      title: 'Beverages',
      iconKey: 'beverages',
      categoryId: 'cat_beverages',
      sortOrder: 5,
    ),
    HeaderTabModel(
      id: 'cat_snacks',
      title: 'Snacks',
      iconKey: 'snacks',
      categoryId: 'cat_snacks',
      sortOrder: 6,
    ),
    HeaderTabModel(
      id: 'cat_spices',
      title: 'Spices',
      iconKey: 'spices',
      categoryId: 'cat_spices',
      sortOrder: 7,
    ),
    HeaderTabModel(
      id: 'cat_household',
      title: 'Household',
      iconKey: 'household',
      categoryId: 'cat_household',
      sortOrder: 8,
    ),
  ];

  static const HeroSectionConfig defaultHeroConfig = HeroSectionConfig(
    prefixText: 'Welcome,',
    highlightText: 'foodie!',
    prefixColor: Color(0xFFFFFFFF),
    highlightColor: Color(0xFFFFE135),
    containerGradientStart: Color(0xFFD11157),
    containerGradientEnd: Color(0xFFC60E50),
    cardBackgroundColor: Color(0xFF96093E),
    bottomRadius: 24.0,
    prefixFontSize: 29.0,
    highlightFontSize: 32.0,
    highlightFontFamily: 'Kaushan Script',
  );

  static const List<PromoBannerModel> defaultBentoBanners = [
    PromoBannerModel(
      id: 'promo_cravings_70',
      slot: PromoBannerSlot.leftLarge,
      title: 'Get 70% OFF',
      subtitle: 'On your cravings!',
      imageUrl:
          'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=500&q=80&auto=format&fit=crop',
      titleColor: Color(0xFFFFE135),
      subtitleColor: Color(0xEBFFFFFF),
      backgroundColor: Color(0xFF96093E),
      fallbackIconKey: 'food_bowl',
      categoryId: 'cat_fruits_veg',
      offerId: 'offer_cravings_70',
      targetRoute: TRoutes.allProducts,
      sortOrder: 0,
    ),
    PromoBannerModel(
      id: 'promo_free_delivery',
      slot: PromoBannerSlot.rightTop,
      title: 'Free Delivery',
      subtitle: 'At ₹1 With OjiKart',
      brandAccentText: 'OjiKart',
      imageUrl: '',
      titleColor: Color(0xFFFFE135),
      subtitleColor: Color(0xF0FFFFFF),
      backgroundColor: Color(0xFF96093E),
      fallbackIconKey: 'delivery_badge',
      isTransparentAsset: true,
      offerId: 'offer_free_delivery_1',
      targetRoute: TRoutes.allProducts,
      sortOrder: 1,
    ),
    PromoBannerModel(
      id: 'promo_99_store',
      slot: PromoBannerSlot.rightBottom,
      title: '99 store',
      badgeHighlightText: '99',
      subtitle: 'Deals At ₹99',
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&q=80&auto=format&fit=crop',
      titleColor: Color(0xFFFFE135),
      subtitleColor: Color(0xF0FFFFFF),
      backgroundColor: Color(0xFF96093E),
      fallbackIconKey: 'store_99',
      categoryId: 'cat_snacks',
      offerId: 'offer_99_store',
      targetRoute: TRoutes.allProducts,
      sortOrder: 2,
    ),
  ];

  @override
  Future<HomePromoConfig> fetchHomePromoConfig() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const HomePromoConfig(
      tabs: defaultTabs,
      heroConfig: defaultHeroConfig,
      bentoBanners: defaultBentoBanners,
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

/// Remote API repository fetching live dynamic tabs, hero config, and
/// Bento promo banners from backend, with safe fallback to
/// [MockHomePromoRepository] when [GroceryDummyData.enabled] is true.
class RemoteHomePromoRepository implements HomePromoRepository {
  RemoteHomePromoRepository({
    NetworkService? networkService,
    MockHomePromoRepository? fallbackRepository,
  })  : _networkService = networkService ?? NetworkService(),
        _fallback = fallbackRepository ?? MockHomePromoRepository();

  final NetworkService _networkService;
  final MockHomePromoRepository _fallback;

  @override
  Future<HomePromoConfig> fetchHomePromoConfig() async {
    try {
      final response = await _networkService.get(ApiConstants.homePromoConfig);
      final dynamic raw = response.data;
      final Map<String, dynamic> payload;
      if (raw is Map && raw['data'] is Map) {
        payload = Map<String, dynamic>.from(raw['data'] as Map);
      } else if (raw is Map) {
        payload = Map<String, dynamic>.from(raw);
      } else {
        payload = const {};
      }

      if (payload.isNotEmpty) {
        final parsed = HomePromoConfig.fromJson(payload);
        if (parsed.tabs.isNotEmpty || parsed.bentoBanners.isNotEmpty) {
          return parsed;
        }
      }
      if (GroceryDummyData.enabled) {
        return _fallback.fetchHomePromoConfig();
      }
      return const HomePromoConfig(
        tabs: MockHomePromoRepository.defaultTabs,
        heroConfig: MockHomePromoRepository.defaultHeroConfig,
        bentoBanners: MockHomePromoRepository.defaultBentoBanners,
      );
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'HomePromo API unavailable, using MockHomePromoRepository: $e',
        );
        return _fallback.fetchHomePromoConfig();
      }
      rethrow;
    }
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
