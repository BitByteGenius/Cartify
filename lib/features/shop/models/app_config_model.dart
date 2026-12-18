import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:flutter/material.dart';

/// Maps backend icon keys into crisp Material [IconData] fallbacks.
IconData resolveAppIconKey(String key) {
  switch (key.toLowerCase().trim()) {
    case 'eco':
      return Icons.eco_rounded;
    case 'child_care':
      return Icons.child_care_rounded;
    case 'rice_bowl':
      return Icons.rice_bowl_rounded;
    case 'apple':
      return Icons.apple_rounded;
    case 'egg':
      return Icons.egg_rounded;
    case 'local_drink':
      return Icons.local_drink_rounded;
    case 'grain':
      return Icons.grain_rounded;
    case 'favorite':
      return Icons.favorite_rounded;
    case 'icecream':
      return Icons.icecream_rounded;
    case 'water_drop':
      return Icons.water_drop_rounded;
    case 'bakery_dining':
      return Icons.bakery_dining_rounded;
    case 'spa':
      return Icons.spa_rounded;
    case 'park':
      return Icons.park_rounded;
    case 'coffee':
      return Icons.coffee_rounded;
    case 'kitchen':
      return Icons.kitchen_rounded;
    case 'eco_outlined':
      return Icons.eco_outlined;
    case 'local_florist':
      return Icons.local_florist_rounded;
    case 'soup_kitchen':
      return Icons.soup_kitchen_rounded;
    case 'emoji_food_beverage':
      return Icons.emoji_food_beverage_rounded;
    case 'local_bar':
      return Icons.local_bar_rounded;
    case 'cookie':
      return Icons.cookie_rounded;
    case 'breakfast_dining':
      return Icons.breakfast_dining_rounded;
    case 'fastfood':
      return Icons.fastfood_rounded;
    case 'local_cafe':
      return Icons.local_cafe_rounded;
    case 'local_offer':
      return Icons.local_offer_rounded;
    default:
      return Icons.shopping_bag_outlined;
  }
}

/// Backend-driven marquee tile item rendered in `ProductMarqueeWall`.
class MarqueeTileConfig {
  const MarqueeTileConfig({
    required this.label,
    required this.imageUrl,
    required this.iconKey,
    required this.accentColor,
  });

  final String label;
  final String imageUrl;
  final String iconKey;
  final Color accentColor;

  IconData get fallbackIcon => resolveAppIconKey(iconKey);

  factory MarqueeTileConfig.fromJson(Map<String, dynamic> json) {
    return MarqueeTileConfig(
      label: (json['label'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      iconKey: (json['iconKey'] ?? 'shopping_bag').toString(),
      accentColor: parsePromoColor(
        json['accentColor'],
        const Color(0xFF174D35),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'imageUrl': imageUrl,
        'iconKey': iconKey,
        'accentColor': promoColorToHex(accentColor),
      };
}

/// Backend-driven notification item for Home AppBar sheet.
class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    this.iconKey = 'local_offer',
  });

  final String id;
  final String title;
  final String message;
  final String iconKey;

  IconData get icon => resolveAppIconKey(iconKey);

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) {
    return AppNotificationItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      iconKey: (json['iconKey'] ?? 'local_offer').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'iconKey': iconKey,
      };
}

/// Backend-driven onboarding slide metadata.
class OnboardingSlideConfig {
  const OnboardingSlideConfig({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  final String title;
  final String subtitle;
  final String imageUrl;

  factory OnboardingSlideConfig.fromJson(Map<String, dynamic> json) {
    return OnboardingSlideConfig(
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'imageUrl': imageUrl,
      };
}

/// Backend-driven payment option metadata.
class PaymentOptionConfig {
  const PaymentOptionConfig({
    required this.id,
    required this.name,
    required this.image,
  });

  final String id;
  final String name;
  final String image;

  factory PaymentOptionConfig.fromJson(Map<String, dynamic> json) {
    return PaymentOptionConfig(
      id: (json['id'] ?? json['name'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
      };
}

/// Centralized server-driven configuration model controlling brand copy,
/// currency, feature flags, legal links, search hints, empty/error states,
/// notifications, payment options, sort options, and login marquee.
class AppConfigModel {
  const AppConfigModel({
    required this.appName,
    required this.appTagline,
    required this.currencySymbol,
    required this.countryCode,
    required this.freeDeliveryThreshold,
    required this.standardDeliveryFee,
    required this.enableVoiceSearch,
    required this.enableGuestBrowsing,
    required this.enableLiveGps,
    required this.checkoutGateTitle,
    required this.loginSubtitle,
    required this.skipLoginLabel,
    required this.continueCtaLabel,
    required this.enterMobileHint,
    required this.invalidMobileMessage,
    required this.byContinuingAgree,
    required this.termsTitle,
    required this.termsBody,
    required this.privacyTitle,
    required this.privacyBody,
    required this.otpVerificationTitle,
    required this.otpSentMessage,
    required this.editPhoneLabel,
    required this.resendSmsLabel,
    required this.resendSmsInPrefix,
    required this.didNotReceiveOtpText,
    required this.sendingLabel,
    required this.demoOtpPrefix,
    required this.verifyAndContinueLabel,
    required this.invalidOtpMessage,
    required this.onboardingSlides,
    required this.searchPrefix,
    required this.searchOverlayHint,
    required this.searchScreenTitle,
    required this.searchScreenHint,
    required this.voiceListeningText,
    required this.popularSearchesTitle,
    required this.rotatingSearchHints,
    required this.popularSearchQueries,
    required this.noSearchResultsPrefix,
    required this.resetFiltersLabel,
    required this.locationTypes,
    required this.locationSheetTitle,
    required this.locationSheetSubtitle,
    required this.saveAsLabel,
    required this.useCurrentGpsLabel,
    required this.detectingGpsLabel,
    required this.addressFieldLabel,
    required this.addressFieldHint,
    required this.confirmLocationLabel,
    required this.deliveringToLabel,
    required this.selectDeliveryAreaLabel,
    required this.fetchingLocationText,
    required this.notificationsTitle,
    required this.emptyNotificationsText,
    required this.notifications,
    required this.backToTopLabel,
    required this.viewAllLabel,
    required this.retryLabel,
    required this.refreshLabel,
    required this.errorGenericTitle,
    required this.errorGenericSubtitle,
    required this.emptyStorefrontTitle,
    required this.filtersTitle,
    required this.sortLabel,
    required this.quantityLabel,
    required this.brandLabel,
    required this.priceLabel,
    required this.shopByBrandsTitle,
    required this.searchFiltersHint,
    required this.clearFilterLabel,
    required this.applyLabel,
    required this.noMatchingFiltersText,
    required this.emptyCategoryTitle,
    required this.emptyCategorySubtitle,
    required this.clearFiltersLabel,
    required this.addCtaLabel,
    required this.addedLabel,
    required this.addToCartLabel,
    required this.frozenLabel,
    required this.inStockLabel,
    required this.outOfStockLabel,
    required this.reviewsTitle,
    required this.reviewsSubtitle,
    required this.noReviewsText,
    required this.descriptionTitle,
    required this.statusLabel,
    required this.cartTitle,
    required this.checkoutLabel,
    required this.emptyCartTitle,
    required this.emptyCartSubtitle,
    required this.emptyOrdersTitle,
    required this.emptyOrdersSubtitle,
    required this.myOrdersTitle,
    required this.emptyWishlistTitle,
    required this.emptyWishlistSubtitle,
    required this.browseGroceriesLabel,
    required this.wishlistTitle,
    required this.orderReviewTitle,
    required this.subtotalLabel,
    required this.deliveryFeeLabel,
    required this.freeLabel,
    required this.couponDiscountLabel,
    required this.orderTotalLabel,
    required this.paymentMethodTitle,
    required this.changeLabel,
    required this.selectPaymentTitle,
    required this.shippingAddressTitle,
    required this.deliveryAddressTitle,
    required this.manageLabel,
    required this.tapAddAddressHint,
    required this.promoHint,
    required this.enterPromoTitle,
    required this.enterPromoMessage,
    required this.orderPlacedTitle,
    required this.orderPlacedSubtitle,
    required this.payLabel,
    required this.storeTitle,
    required this.featuredBrandsTitle,
    required this.youMightLikeTitle,
    required this.brandsTitle,
    required this.trustedBrandsTitle,
    required this.noBrandsText,
    required this.noCategoriesText,
    required this.noBannersText,
    required this.defaultProductFallbackDescription,
    required this.paymentOptions,
    required this.catalogSortOptions,
    required this.marqueeRows,
    this.viewCartLabel = 'View Cart',
    this.itemsSuffix = 'items',
    this.accountTabLabel = 'Account',
    this.webDeletionUrl = 'https://ojikart.app/account/delete',
    this.appVersionLabel = '1.4.0 (24)',
    this.enableVendorOnboarding = true,
    this.enableReferAndEarn = true,
    this.enableMultiLanguage = false,
  });

  final String appName;
  final String appTagline;
  final String currencySymbol;
  final String countryCode;
  final double freeDeliveryThreshold;
  final double standardDeliveryFee;
  final bool enableVoiceSearch;
  final bool enableGuestBrowsing;
  final bool enableLiveGps;

  final String checkoutGateTitle;
  final String loginSubtitle;
  final String skipLoginLabel;
  final String continueCtaLabel;
  final String enterMobileHint;
  final String invalidMobileMessage;
  final String byContinuingAgree;
  final String termsTitle;
  final String termsBody;
  final String privacyTitle;
  final String privacyBody;
  final String otpVerificationTitle;
  final String otpSentMessage;
  final String editPhoneLabel;
  final String resendSmsLabel;
  final String resendSmsInPrefix;
  final String didNotReceiveOtpText;
  final String sendingLabel;
  final String demoOtpPrefix;
  final String verifyAndContinueLabel;
  final String invalidOtpMessage;
  final List<OnboardingSlideConfig> onboardingSlides;

  final String searchPrefix;
  final String searchOverlayHint;
  final String searchScreenTitle;
  final String searchScreenHint;
  final String voiceListeningText;
  final String popularSearchesTitle;
  final List<String> rotatingSearchHints;
  final List<String> popularSearchQueries;
  final String noSearchResultsPrefix;
  final String resetFiltersLabel;

  final List<String> locationTypes;
  final String locationSheetTitle;
  final String locationSheetSubtitle;
  final String saveAsLabel;
  final String useCurrentGpsLabel;
  final String detectingGpsLabel;
  final String addressFieldLabel;
  final String addressFieldHint;
  final String confirmLocationLabel;
  final String deliveringToLabel;
  final String selectDeliveryAreaLabel;
  final String fetchingLocationText;

  final String notificationsTitle;
  final String emptyNotificationsText;
  final List<AppNotificationItem> notifications;

  final String backToTopLabel;
  final String viewAllLabel;
  final String retryLabel;
  final String refreshLabel;
  final String errorGenericTitle;
  final String errorGenericSubtitle;
  final String emptyStorefrontTitle;

  final String filtersTitle;
  final String sortLabel;
  final String quantityLabel;
  final String brandLabel;
  final String priceLabel;
  final String shopByBrandsTitle;
  final String searchFiltersHint;
  final String clearFilterLabel;
  final String applyLabel;
  final String noMatchingFiltersText;
  final String emptyCategoryTitle;
  final String emptyCategorySubtitle;
  final String clearFiltersLabel;

  final String addCtaLabel;
  final String addedLabel;
  final String addToCartLabel;
  final String frozenLabel;
  final String inStockLabel;
  final String outOfStockLabel;
  final String reviewsTitle;
  final String reviewsSubtitle;
  final String noReviewsText;
  final String descriptionTitle;
  final String statusLabel;

  final String cartTitle;
  final String checkoutLabel;
  final String viewCartLabel;
  final String itemsSuffix;
  final String accountTabLabel;
  final String webDeletionUrl;
  final String appVersionLabel;
  final bool enableVendorOnboarding;
  final bool enableReferAndEarn;
  final bool enableMultiLanguage;
  final String emptyCartTitle;
  final String emptyCartSubtitle;
  final String emptyOrdersTitle;
  final String emptyOrdersSubtitle;
  final String myOrdersTitle;
  final String emptyWishlistTitle;
  final String emptyWishlistSubtitle;
  final String browseGroceriesLabel;
  final String wishlistTitle;

  final String orderReviewTitle;
  final String subtotalLabel;
  final String deliveryFeeLabel;
  final String freeLabel;
  final String couponDiscountLabel;
  final String orderTotalLabel;
  final String paymentMethodTitle;
  final String changeLabel;
  final String selectPaymentTitle;
  final String shippingAddressTitle;
  final String deliveryAddressTitle;
  final String manageLabel;
  final String tapAddAddressHint;
  final String promoHint;
  final String enterPromoTitle;
  final String enterPromoMessage;
  final String orderPlacedTitle;
  final String orderPlacedSubtitle;
  final String payLabel;

  final String storeTitle;
  final String featuredBrandsTitle;
  final String youMightLikeTitle;
  final String brandsTitle;
  final String trustedBrandsTitle;
  final String noBrandsText;
  final String noCategoriesText;
  final String noBannersText;
  final String defaultProductFallbackDescription;

  final List<PaymentOptionConfig> paymentOptions;
  final List<String> catalogSortOptions;
  final List<List<MarqueeTileConfig>> marqueeRows;

  static const AppConfigModel empty = AppConfigModel(
    appName: '',
    appTagline: '',
    currencySymbol: '',
    countryCode: '',
    freeDeliveryThreshold: 499.0,
    standardDeliveryFee: 40.0,
    enableVoiceSearch: true,
    enableGuestBrowsing: true,
    enableLiveGps: true,
    checkoutGateTitle: '',
    loginSubtitle: '',
    skipLoginLabel: '',
    continueCtaLabel: '',
    enterMobileHint: '',
    invalidMobileMessage: '',
    byContinuingAgree: '',
    termsTitle: '',
    termsBody: '',
    privacyTitle: '',
    privacyBody: '',
    otpVerificationTitle: '',
    otpSentMessage: '',
    editPhoneLabel: '',
    resendSmsLabel: '',
    resendSmsInPrefix: '',
    didNotReceiveOtpText: '',
    sendingLabel: '',
    demoOtpPrefix: '',
    verifyAndContinueLabel: '',
    invalidOtpMessage: '',
    onboardingSlides: [],
    searchPrefix: '',
    searchOverlayHint: '',
    searchScreenTitle: '',
    searchScreenHint: '',
    voiceListeningText: '',
    popularSearchesTitle: '',
    rotatingSearchHints: [],
    popularSearchQueries: [],
    noSearchResultsPrefix: '',
    resetFiltersLabel: '',
    locationTypes: [],
    locationSheetTitle: '',
    locationSheetSubtitle: '',
    saveAsLabel: '',
    useCurrentGpsLabel: '',
    detectingGpsLabel: '',
    addressFieldLabel: '',
    addressFieldHint: '',
    confirmLocationLabel: '',
    deliveringToLabel: '',
    selectDeliveryAreaLabel: '',
    fetchingLocationText: '',
    notificationsTitle: '',
    emptyNotificationsText: '',
    notifications: [],
    backToTopLabel: '',
    viewAllLabel: '',
    retryLabel: '',
    refreshLabel: '',
    errorGenericTitle: '',
    errorGenericSubtitle: '',
    emptyStorefrontTitle: '',
    filtersTitle: '',
    sortLabel: '',
    quantityLabel: '',
    brandLabel: '',
    priceLabel: '',
    shopByBrandsTitle: '',
    searchFiltersHint: '',
    clearFilterLabel: '',
    applyLabel: '',
    noMatchingFiltersText: '',
    emptyCategoryTitle: '',
    emptyCategorySubtitle: '',
    clearFiltersLabel: '',
    addCtaLabel: '',
    addedLabel: '',
    addToCartLabel: '',
    frozenLabel: '',
    inStockLabel: '',
    outOfStockLabel: '',
    reviewsTitle: '',
    reviewsSubtitle: '',
    noReviewsText: '',
    descriptionTitle: '',
    statusLabel: '',
    cartTitle: '',
    checkoutLabel: '',
    emptyCartTitle: '',
    emptyCartSubtitle: '',
    emptyOrdersTitle: '',
    emptyOrdersSubtitle: '',
    myOrdersTitle: '',
    emptyWishlistTitle: '',
    emptyWishlistSubtitle: '',
    browseGroceriesLabel: '',
    wishlistTitle: '',
    orderReviewTitle: '',
    subtotalLabel: '',
    deliveryFeeLabel: '',
    freeLabel: '',
    couponDiscountLabel: '',
    orderTotalLabel: '',
    paymentMethodTitle: '',
    changeLabel: '',
    selectPaymentTitle: '',
    shippingAddressTitle: '',
    deliveryAddressTitle: '',
    manageLabel: '',
    tapAddAddressHint: '',
    promoHint: '',
    enterPromoTitle: '',
    enterPromoMessage: '',
    orderPlacedTitle: '',
    orderPlacedSubtitle: '',
    payLabel: '',
    storeTitle: '',
    featuredBrandsTitle: '',
    youMightLikeTitle: '',
    brandsTitle: '',
    trustedBrandsTitle: '',
    noBrandsText: '',
    noCategoriesText: '',
    noBannersText: '',
    defaultProductFallbackDescription: '',
    paymentOptions: [],
    catalogSortOptions: [],
    marqueeRows: [],
  );

  String formatPrice(double value) {
    if (value == value.truncateToDouble()) {
      return '$currencySymbol${value.toInt()}';
    }
    return '$currencySymbol${value.toStringAsFixed(2)}';
  }

  factory AppConfigModel.fromJson(Map<String, dynamic> json) {
    String str(String key, [String fallback = '']) =>
        (json[key] ?? fallback).toString();

    List<String> strList(String key) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw.map((e) => e.toString()).toList();
    }

    final rawNotifications = json['notifications'] as List<dynamic>? ?? const [];
    final rawMarquee = json['marqueeRows'] as List<dynamic>? ?? const [];
    final rawSlides = json['onboardingSlides'] as List<dynamic>? ?? const [];
    final rawPayments = json['paymentOptions'] as List<dynamic>? ?? const [];

    return AppConfigModel(
      appName: str('appName'),
      appTagline: str('appTagline'),
      currencySymbol: str('currencySymbol'),
      countryCode: str('countryCode'),
      freeDeliveryThreshold:
          (json['freeDeliveryThreshold'] as num?)?.toDouble() ?? 499.0,
      standardDeliveryFee:
          (json['standardDeliveryFee'] as num?)?.toDouble() ?? 40.0,
      enableVoiceSearch: json['enableVoiceSearch'] as bool? ?? true,
      enableGuestBrowsing: json['enableGuestBrowsing'] as bool? ?? true,
      enableLiveGps: json['enableLiveGps'] as bool? ?? true,
      checkoutGateTitle: str('checkoutGateTitle'),
      loginSubtitle: str('loginSubtitle'),
      skipLoginLabel: str('skipLoginLabel'),
      continueCtaLabel: str('continueCtaLabel'),
      enterMobileHint: str('enterMobileHint'),
      invalidMobileMessage: str('invalidMobileMessage'),
      byContinuingAgree: str('byContinuingAgree'),
      termsTitle: str('termsTitle'),
      termsBody: str('termsBody'),
      privacyTitle: str('privacyTitle'),
      privacyBody: str('privacyBody'),
      otpVerificationTitle: str('otpVerificationTitle'),
      otpSentMessage: str('otpSentMessage'),
      editPhoneLabel: str('editPhoneLabel'),
      resendSmsLabel: str('resendSmsLabel'),
      resendSmsInPrefix: str('resendSmsInPrefix'),
      didNotReceiveOtpText: str('didNotReceiveOtpText'),
      sendingLabel: str('sendingLabel'),
      demoOtpPrefix: str('demoOtpPrefix'),
      verifyAndContinueLabel: str('verifyAndContinueLabel'),
      invalidOtpMessage: str('invalidOtpMessage'),
      onboardingSlides: rawSlides
          .whereType<Map>()
          .map(
            (e) => OnboardingSlideConfig.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      searchPrefix: str('searchPrefix'),
      searchOverlayHint: str('searchOverlayHint'),
      searchScreenTitle: str('searchScreenTitle'),
      searchScreenHint: str('searchScreenHint'),
      voiceListeningText: str('voiceListeningText'),
      popularSearchesTitle: str('popularSearchesTitle'),
      rotatingSearchHints: strList('rotatingSearchHints'),
      popularSearchQueries: strList('popularSearchQueries'),
      noSearchResultsPrefix: str('noSearchResultsPrefix'),
      resetFiltersLabel: str('resetFiltersLabel'),
      locationTypes: strList('locationTypes'),
      locationSheetTitle: str('locationSheetTitle'),
      locationSheetSubtitle: str('locationSheetSubtitle'),
      saveAsLabel: str('saveAsLabel'),
      useCurrentGpsLabel: str('useCurrentGpsLabel'),
      detectingGpsLabel: str('detectingGpsLabel'),
      addressFieldLabel: str('addressFieldLabel'),
      addressFieldHint: str('addressFieldHint'),
      confirmLocationLabel: str('confirmLocationLabel'),
      deliveringToLabel: str('deliveringToLabel'),
      selectDeliveryAreaLabel: str('selectDeliveryAreaLabel'),
      fetchingLocationText: str('fetchingLocationText'),
      notificationsTitle: str('notificationsTitle'),
      emptyNotificationsText: str('emptyNotificationsText'),
      notifications: rawNotifications
          .whereType<Map>()
          .map(
            (e) => AppNotificationItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      backToTopLabel: str('backToTopLabel'),
      viewAllLabel: str('viewAllLabel'),
      retryLabel: str('retryLabel'),
      refreshLabel: str('refreshLabel'),
      errorGenericTitle: str('errorGenericTitle'),
      errorGenericSubtitle: str('errorGenericSubtitle'),
      emptyStorefrontTitle: str('emptyStorefrontTitle'),
      filtersTitle: str('filtersTitle'),
      sortLabel: str('sortLabel'),
      quantityLabel: str('quantityLabel'),
      brandLabel: str('brandLabel'),
      priceLabel: str('priceLabel'),
      shopByBrandsTitle: str('shopByBrandsTitle'),
      searchFiltersHint: str('searchFiltersHint'),
      clearFilterLabel: str('clearFilterLabel'),
      applyLabel: str('applyLabel'),
      noMatchingFiltersText: str('noMatchingFiltersText'),
      emptyCategoryTitle: str('emptyCategoryTitle'),
      emptyCategorySubtitle: str('emptyCategorySubtitle'),
      clearFiltersLabel: str('clearFiltersLabel'),
      addCtaLabel: str('addCtaLabel'),
      addedLabel: str('addedLabel'),
      addToCartLabel: str('addToCartLabel'),
      frozenLabel: str('frozenLabel'),
      inStockLabel: str('inStockLabel'),
      outOfStockLabel: str('outOfStockLabel'),
      reviewsTitle: str('reviewsTitle'),
      reviewsSubtitle: str('reviewsSubtitle'),
      noReviewsText: str('noReviewsText'),
      descriptionTitle: str('descriptionTitle'),
      statusLabel: str('statusLabel'),
      cartTitle: str('cartTitle'),
      checkoutLabel: str('checkoutLabel'),
      viewCartLabel: str('viewCartLabel', 'View Cart'),
      itemsSuffix: str('itemsSuffix', 'items'),
      accountTabLabel: str('accountTabLabel', 'Account'),
      webDeletionUrl:
          str('webDeletionUrl', 'https://ojikart.app/account/delete'),
      appVersionLabel: str('appVersionLabel', '1.4.0 (24)'),
      enableVendorOnboarding: json['enableVendorOnboarding'] as bool? ?? true,
      enableReferAndEarn: json['enableReferAndEarn'] as bool? ?? true,
      enableMultiLanguage: json['enableMultiLanguage'] as bool? ?? false,
      emptyCartTitle: str('emptyCartTitle'),
      emptyCartSubtitle: str('emptyCartSubtitle'),
      emptyOrdersTitle: str('emptyOrdersTitle'),
      emptyOrdersSubtitle: str('emptyOrdersSubtitle'),
      myOrdersTitle: str('myOrdersTitle'),
      emptyWishlistTitle: str('emptyWishlistTitle'),
      emptyWishlistSubtitle: str('emptyWishlistSubtitle'),
      browseGroceriesLabel: str('browseGroceriesLabel'),
      wishlistTitle: str('wishlistTitle'),
      orderReviewTitle: str('orderReviewTitle'),
      subtotalLabel: str('subtotalLabel'),
      deliveryFeeLabel: str('deliveryFeeLabel'),
      freeLabel: str('freeLabel'),
      couponDiscountLabel: str('couponDiscountLabel'),
      orderTotalLabel: str('orderTotalLabel'),
      paymentMethodTitle: str('paymentMethodTitle'),
      changeLabel: str('changeLabel'),
      selectPaymentTitle: str('selectPaymentTitle'),
      shippingAddressTitle: str('shippingAddressTitle'),
      deliveryAddressTitle: str('deliveryAddressTitle'),
      manageLabel: str('manageLabel'),
      tapAddAddressHint: str('tapAddAddressHint'),
      promoHint: str('promoHint'),
      enterPromoTitle: str('enterPromoTitle'),
      enterPromoMessage: str('enterPromoMessage'),
      orderPlacedTitle: str('orderPlacedTitle'),
      orderPlacedSubtitle: str('orderPlacedSubtitle'),
      payLabel: str('payLabel'),
      storeTitle: str('storeTitle'),
      featuredBrandsTitle: str('featuredBrandsTitle'),
      youMightLikeTitle: str('youMightLikeTitle'),
      brandsTitle: str('brandsTitle'),
      trustedBrandsTitle: str('trustedBrandsTitle'),
      noBrandsText: str('noBrandsText'),
      noCategoriesText: str('noCategoriesText'),
      noBannersText: str('noBannersText'),
      defaultProductFallbackDescription: str('defaultProductFallbackDescription'),
      paymentOptions: rawPayments
          .whereType<Map>()
          .map(
            (e) => PaymentOptionConfig.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      catalogSortOptions: strList('catalogSortOptions'),
      marqueeRows: rawMarquee
          .whereType<List>()
          .map(
            (row) => row
                .whereType<Map>()
                .map(
                  (item) => MarqueeTileConfig.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'appName': appName,
        'appTagline': appTagline,
        'currencySymbol': currencySymbol,
        'countryCode': countryCode,
        'freeDeliveryThreshold': freeDeliveryThreshold,
        'standardDeliveryFee': standardDeliveryFee,
        'enableVoiceSearch': enableVoiceSearch,
        'enableGuestBrowsing': enableGuestBrowsing,
        'enableLiveGps': enableLiveGps,
        'checkoutGateTitle': checkoutGateTitle,
        'loginSubtitle': loginSubtitle,
        'skipLoginLabel': skipLoginLabel,
        'continueCtaLabel': continueCtaLabel,
        'enterMobileHint': enterMobileHint,
        'invalidMobileMessage': invalidMobileMessage,
        'byContinuingAgree': byContinuingAgree,
        'termsTitle': termsTitle,
        'termsBody': termsBody,
        'privacyTitle': privacyTitle,
        'privacyBody': privacyBody,
        'otpVerificationTitle': otpVerificationTitle,
        'otpSentMessage': otpSentMessage,
        'editPhoneLabel': editPhoneLabel,
        'resendSmsLabel': resendSmsLabel,
        'resendSmsInPrefix': resendSmsInPrefix,
        'didNotReceiveOtpText': didNotReceiveOtpText,
        'sendingLabel': sendingLabel,
        'demoOtpPrefix': demoOtpPrefix,
        'verifyAndContinueLabel': verifyAndContinueLabel,
        'invalidOtpMessage': invalidOtpMessage,
        'onboardingSlides': onboardingSlides.map((e) => e.toJson()).toList(),
        'searchPrefix': searchPrefix,
        'searchOverlayHint': searchOverlayHint,
        'searchScreenTitle': searchScreenTitle,
        'searchScreenHint': searchScreenHint,
        'voiceListeningText': voiceListeningText,
        'popularSearchesTitle': popularSearchesTitle,
        'rotatingSearchHints': rotatingSearchHints,
        'popularSearchQueries': popularSearchQueries,
        'noSearchResultsPrefix': noSearchResultsPrefix,
        'resetFiltersLabel': resetFiltersLabel,
        'locationTypes': locationTypes,
        'locationSheetTitle': locationSheetTitle,
        'locationSheetSubtitle': locationSheetSubtitle,
        'saveAsLabel': saveAsLabel,
        'useCurrentGpsLabel': useCurrentGpsLabel,
        'detectingGpsLabel': detectingGpsLabel,
        'addressFieldLabel': addressFieldLabel,
        'addressFieldHint': addressFieldHint,
        'confirmLocationLabel': confirmLocationLabel,
        'deliveringToLabel': deliveringToLabel,
        'selectDeliveryAreaLabel': selectDeliveryAreaLabel,
        'fetchingLocationText': fetchingLocationText,
        'notificationsTitle': notificationsTitle,
        'emptyNotificationsText': emptyNotificationsText,
        'notifications': notifications.map((e) => e.toJson()).toList(),
        'backToTopLabel': backToTopLabel,
        'viewAllLabel': viewAllLabel,
        'retryLabel': retryLabel,
        'refreshLabel': refreshLabel,
        'errorGenericTitle': errorGenericTitle,
        'errorGenericSubtitle': errorGenericSubtitle,
        'emptyStorefrontTitle': emptyStorefrontTitle,
        'filtersTitle': filtersTitle,
        'sortLabel': sortLabel,
        'quantityLabel': quantityLabel,
        'brandLabel': brandLabel,
        'priceLabel': priceLabel,
        'shopByBrandsTitle': shopByBrandsTitle,
        'searchFiltersHint': searchFiltersHint,
        'clearFilterLabel': clearFilterLabel,
        'applyLabel': applyLabel,
        'noMatchingFiltersText': noMatchingFiltersText,
        'emptyCategoryTitle': emptyCategoryTitle,
        'emptyCategorySubtitle': emptyCategorySubtitle,
        'clearFiltersLabel': clearFiltersLabel,
        'addCtaLabel': addCtaLabel,
        'addedLabel': addedLabel,
        'addToCartLabel': addToCartLabel,
        'frozenLabel': frozenLabel,
        'inStockLabel': inStockLabel,
        'outOfStockLabel': outOfStockLabel,
        'reviewsTitle': reviewsTitle,
        'reviewsSubtitle': reviewsSubtitle,
        'noReviewsText': noReviewsText,
        'descriptionTitle': descriptionTitle,
        'statusLabel': statusLabel,
        'cartTitle': cartTitle,
        'checkoutLabel': checkoutLabel,
        'viewCartLabel': viewCartLabel,
        'itemsSuffix': itemsSuffix,
        'accountTabLabel': accountTabLabel,
        'webDeletionUrl': webDeletionUrl,
        'appVersionLabel': appVersionLabel,
        'enableVendorOnboarding': enableVendorOnboarding,
        'enableReferAndEarn': enableReferAndEarn,
        'enableMultiLanguage': enableMultiLanguage,
        'emptyCartTitle': emptyCartTitle,
        'emptyCartSubtitle': emptyCartSubtitle,
        'emptyOrdersTitle': emptyOrdersTitle,
        'emptyOrdersSubtitle': emptyOrdersSubtitle,
        'myOrdersTitle': myOrdersTitle,
        'emptyWishlistTitle': emptyWishlistTitle,
        'emptyWishlistSubtitle': emptyWishlistSubtitle,
        'browseGroceriesLabel': browseGroceriesLabel,
        'wishlistTitle': wishlistTitle,
        'orderReviewTitle': orderReviewTitle,
        'subtotalLabel': subtotalLabel,
        'deliveryFeeLabel': deliveryFeeLabel,
        'freeLabel': freeLabel,
        'couponDiscountLabel': couponDiscountLabel,
        'orderTotalLabel': orderTotalLabel,
        'paymentMethodTitle': paymentMethodTitle,
        'changeLabel': changeLabel,
        'selectPaymentTitle': selectPaymentTitle,
        'shippingAddressTitle': shippingAddressTitle,
        'deliveryAddressTitle': deliveryAddressTitle,
        'manageLabel': manageLabel,
        'tapAddAddressHint': tapAddAddressHint,
        'promoHint': promoHint,
        'enterPromoTitle': enterPromoTitle,
        'enterPromoMessage': enterPromoMessage,
        'orderPlacedTitle': orderPlacedTitle,
        'orderPlacedSubtitle': orderPlacedSubtitle,
        'payLabel': payLabel,
        'storeTitle': storeTitle,
        'featuredBrandsTitle': featuredBrandsTitle,
        'youMightLikeTitle': youMightLikeTitle,
        'brandsTitle': brandsTitle,
        'trustedBrandsTitle': trustedBrandsTitle,
        'noBrandsText': noBrandsText,
        'noCategoriesText': noCategoriesText,
        'noBannersText': noBannersText,
        'defaultProductFallbackDescription': defaultProductFallbackDescription,
        'paymentOptions': paymentOptions.map((e) => e.toJson()).toList(),
        'catalogSortOptions': catalogSortOptions,
        'marqueeRows': marqueeRows
            .map((row) => row.map((item) => item.toJson()).toList())
            .toList(),
      };
}
