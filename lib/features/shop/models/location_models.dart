import 'dart:math' as math;

/// Validates finite bounds and rejects Null Island (0, 0).
bool isValidLatLng(double? lat, double? lng) {
  if (lat == null || lng == null) return false;
  if (!lat.isFinite || !lng.isFinite) return false;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return false;
  if (lat == 0 && lng == 0) return false;
  return true;
}

/// Great-circle Haversine distance in kilometers.
double haversineDistanceKm(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  const earthRadiusKm = 6371.0088;
  double toRad(double deg) => deg * math.pi / 180.0;
  final dLat = toRad(lat2 - lat1);
  final dLng = toRad(lng2 - lng1);
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final h = sinLat * sinLat +
      math.cos(toRad(lat1)) * math.cos(toRad(lat2)) * sinLng * sinLng;
  return earthRadiusKm * 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
}

/// Extracts `(lat, lng)` from MongoDB GeoJSON `[lng, lat]` OR `{ lat, lng }` objects.
/// Single centralized coordinate mapper to prevent swapped `[lat, lng]` bugs.
({double lat, double lng})? parseBackendCoordinates(dynamic raw) {
  if (raw is Map) {
    if (raw['coordinates'] is List) {
      final coords = raw['coordinates'] as List;
      if (coords.length == 2) {
        final lng = _toNullableDouble(coords[0]);
        final lat = _toNullableDouble(coords[1]);
        if (isValidLatLng(lat, lng)) {
          return (lat: lat!, lng: lng!);
        }
      }
      return null;
    }
    final lat = _toNullableDouble(raw['lat'] ?? raw['latitude']);
    final lng = _toNullableDouble(raw['lng'] ?? raw['longitude']);
    if (isValidLatLng(lat, lng)) {
      return (lat: lat!, lng: lng!);
    }
    return null;
  }
  if (raw is List && raw.length == 2) {
    // Raw GeoJSON [longitude, latitude]
    final lng = _toNullableDouble(raw[0]);
    final lat = _toNullableDouble(raw[1]);
    if (isValidLatLng(lat, lng)) {
      return (lat: lat!, lng: lng!);
    }
  }
  return null;
}

class LocationConfigModel {
  const LocationConfigModel({
    this.countryBias = 'IN',
    this.sheetTitle = '',
    this.sheetSubtitle = '',
    this.gpsButtonLabel = '',
    this.gpsDetectingLabel = '',
    this.manualSearchHint = '',
    this.permissionRationale = '',
    this.openSettingsLabel = '',
    this.waitlistButtonLabel = '',
    this.waitlistSubmittedMessage = '',
    this.offlineRetryMessage = '',
    this.outOfRadiusMessage = '',
    this.comingSoonMessage = '',
    this.cityNotListedMessage = '',
    this.enableGps = true,
    this.enableManualSearch = true,
    this.enableWaitlist = true,
  });

  final String countryBias;
  final String sheetTitle;
  final String sheetSubtitle;
  final String gpsButtonLabel;
  final String gpsDetectingLabel;
  final String manualSearchHint;
  final String permissionRationale;
  final String openSettingsLabel;
  final String waitlistButtonLabel;
  final String waitlistSubmittedMessage;
  final String offlineRetryMessage;
  final String outOfRadiusMessage;
  final String comingSoonMessage;
  final String cityNotListedMessage;
  final bool enableGps;
  final bool enableManualSearch;
  final bool enableWaitlist;

  factory LocationConfigModel.fromJson(Map<String, dynamic> json) {
    final labels = json['labels'] is Map
        ? Map<String, dynamic>.from(json['labels'] as Map)
        : const <String, dynamic>{};
    final messages = json['messages'] is Map
        ? Map<String, dynamic>.from(json['messages'] as Map)
        : const <String, dynamic>{};
    final flags = json['featureFlags'] is Map
        ? Map<String, dynamic>.from(json['featureFlags'] as Map)
        : const <String, dynamic>{};

    return LocationConfigModel(
      countryBias: (json['countryBias'] ?? 'IN').toString(),
      sheetTitle: (labels['sheetTitle'] ?? json['sheetTitle'] ?? '').toString(),
      sheetSubtitle:
          (labels['sheetSubtitle'] ?? json['sheetSubtitle'] ?? '').toString(),
      gpsButtonLabel:
          (labels['gpsButtonLabel'] ?? json['gpsButtonLabel'] ?? '').toString(),
      gpsDetectingLabel:
          (labels['gpsDetectingLabel'] ?? json['gpsDetectingLabel'] ?? '')
              .toString(),
      manualSearchHint:
          (labels['manualSearchHint'] ?? json['manualSearchHint'] ?? '')
              .toString(),
      permissionRationale: (messages['permissionRationale'] ??
              json['permissionRationale'] ??
              '')
          .toString(),
      openSettingsLabel:
          (labels['openSettingsLabel'] ?? json['openSettingsLabel'] ?? '')
              .toString(),
      waitlistButtonLabel:
          (labels['waitlistButtonLabel'] ?? json['waitlistButtonLabel'] ?? '')
              .toString(),
      waitlistSubmittedMessage: (messages['waitlistSubmittedMessage'] ??
              json['waitlistSubmittedMessage'] ??
              '')
          .toString(),
      offlineRetryMessage:
          (messages['offlineRetryMessage'] ?? json['offlineRetryMessage'] ?? '')
              .toString(),
      outOfRadiusMessage:
          (messages['outOfRadiusMessage'] ?? json['outOfRadiusMessage'] ?? '')
              .toString(),
      comingSoonMessage:
          (messages['comingSoonMessage'] ?? json['comingSoonMessage'] ?? '')
              .toString(),
      cityNotListedMessage: (messages['cityNotListedMessage'] ??
              json['cityNotListedMessage'] ??
              '')
          .toString(),
      enableGps: flags['enableGps'] is bool ? flags['enableGps'] as bool : true,
      enableManualSearch: flags['enableManualSearch'] is bool
          ? flags['enableManualSearch'] as bool
          : true,
      enableWaitlist: flags['enableWaitlist'] is bool
          ? flags['enableWaitlist'] as bool
          : true,
    );
  }

  Map<String, dynamic> toJson() => {
        'countryBias': countryBias,
        'labels': {
          'sheetTitle': sheetTitle,
          'sheetSubtitle': sheetSubtitle,
          'gpsButtonLabel': gpsButtonLabel,
          'gpsDetectingLabel': gpsDetectingLabel,
          'manualSearchHint': manualSearchHint,
          'openSettingsLabel': openSettingsLabel,
          'waitlistButtonLabel': waitlistButtonLabel,
        },
        'messages': {
          'permissionRationale': permissionRationale,
          'waitlistSubmittedMessage': waitlistSubmittedMessage,
          'offlineRetryMessage': offlineRetryMessage,
          'outOfRadiusMessage': outOfRadiusMessage,
          'comingSoonMessage': comingSoonMessage,
          'cityNotListedMessage': cityNotListedMessage,
        },
        'featureFlags': {
          'enableGps': enableGps,
          'enableManualSearch': enableManualSearch,
          'enableWaitlist': enableWaitlist,
        },
      };

  LocationConfigModel copyWith({
    String? countryBias,
    String? sheetTitle,
    String? sheetSubtitle,
    String? gpsButtonLabel,
    String? gpsDetectingLabel,
    String? manualSearchHint,
    String? permissionRationale,
    String? openSettingsLabel,
    String? waitlistButtonLabel,
    String? waitlistSubmittedMessage,
    String? offlineRetryMessage,
    String? outOfRadiusMessage,
    String? comingSoonMessage,
    String? cityNotListedMessage,
    bool? enableGps,
    bool? enableManualSearch,
    bool? enableWaitlist,
  }) {
    return LocationConfigModel(
      countryBias: countryBias ?? this.countryBias,
      sheetTitle: sheetTitle ?? this.sheetTitle,
      sheetSubtitle: sheetSubtitle ?? this.sheetSubtitle,
      gpsButtonLabel: gpsButtonLabel ?? this.gpsButtonLabel,
      gpsDetectingLabel: gpsDetectingLabel ?? this.gpsDetectingLabel,
      manualSearchHint: manualSearchHint ?? this.manualSearchHint,
      permissionRationale: permissionRationale ?? this.permissionRationale,
      openSettingsLabel: openSettingsLabel ?? this.openSettingsLabel,
      waitlistButtonLabel: waitlistButtonLabel ?? this.waitlistButtonLabel,
      waitlistSubmittedMessage:
          waitlistSubmittedMessage ?? this.waitlistSubmittedMessage,
      offlineRetryMessage: offlineRetryMessage ?? this.offlineRetryMessage,
      outOfRadiusMessage: outOfRadiusMessage ?? this.outOfRadiusMessage,
      comingSoonMessage: comingSoonMessage ?? this.comingSoonMessage,
      cityNotListedMessage: cityNotListedMessage ?? this.cityNotListedMessage,
      enableGps: enableGps ?? this.enableGps,
      enableManualSearch: enableManualSearch ?? this.enableManualSearch,
      enableWaitlist: enableWaitlist ?? this.enableWaitlist,
    );
  }
}

class CityModel {
  const CityModel({
    required this.id,
    required this.name,
    required this.state,
    required this.slug,
    required this.status,
    this.centerLat,
    this.centerLng,
    this.deliveryRadiusKm = 0,
    this.estimatedEtaMin,
    this.tagline = '',
  });

  final String id;
  final String name;
  final String state;
  final String slug;
  final String status; // 'active' | 'coming_soon' | 'inactive'
  final double? centerLat;
  final double? centerLng;
  final double deliveryRadiusKm;
  final int? estimatedEtaMin;
  final String tagline;

  bool get isActive => status == 'active';
  bool get hasCenter => isValidLatLng(centerLat, centerLng);

  /// Single coordinate mapper: GeoJSON `[lng, lat]` -> `(centerLat, centerLng)`.
  factory CityModel.fromJson(Map<String, dynamic> json) {
    final parsedCenter = parseBackendCoordinates(json['center']) ??
        parseBackendCoordinates({
          'lat': json['centerLat'],
          'lng': json['centerLng'],
        });
    final meta = json['displayMeta'] is Map
        ? Map<String, dynamic>.from(json['displayMeta'] as Map)
        : const <String, dynamic>{};

    return CityModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      status: (json['status'] ??
              (json['isActive'] == true ? 'active' : 'coming_soon'))
          .toString(),
      centerLat: parsedCenter?.lat,
      centerLng: parsedCenter?.lng,
      deliveryRadiusKm: _toNullableDouble(json['deliveryRadiusKm']) ?? 0,
      estimatedEtaMin: _toNullableInt(
        json['estimatedEtaMin'] ?? meta['estimatedEtaMin'],
      ),
      tagline: (json['tagline'] ?? meta['tagline'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'state': state,
        'slug': slug,
        'status': status,
        if (centerLat != null) 'centerLat': centerLat,
        if (centerLng != null) 'centerLng': centerLng,
        'deliveryRadiusKm': deliveryRadiusKm,
        if (estimatedEtaMin != null) 'estimatedEtaMin': estimatedEtaMin,
        'tagline': tagline,
      };

  CityModel copyWith({
    String? id,
    String? name,
    String? state,
    String? slug,
    String? status,
    double? centerLat,
    double? centerLng,
    double? deliveryRadiusKm,
    int? estimatedEtaMin,
    String? tagline,
  }) {
    return CityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      state: state ?? this.state,
      slug: slug ?? this.slug,
      status: status ?? this.status,
      centerLat: centerLat ?? this.centerLat,
      centerLng: centerLng ?? this.centerLng,
      deliveryRadiusKm: deliveryRadiusKm ?? this.deliveryRadiusKm,
      estimatedEtaMin: estimatedEtaMin ?? this.estimatedEtaMin,
      tagline: tagline ?? this.tagline,
    );
  }
}

class NearestCitySummary {
  const NearestCitySummary({
    required this.name,
    required this.state,
    required this.status,
    required this.distanceKm,
  });

  final String name;
  final String state;
  final String status;
  final double distanceKm;

  factory NearestCitySummary.fromJson(Map<String, dynamic> json) {
    return NearestCitySummary(
      name: (json['name'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      distanceKm: _toNullableDouble(json['distanceKm']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'state': state,
        'status': status,
        'distanceKm': distanceKm,
      };
}

class ServiceabilityCode {
  ServiceabilityCode._();

  static const String serviceable = 'SERVICEABLE';
  static const String addressRequired = 'ADDRESS_REQUIRED';
  static const String outOfRadius = 'OUT_OF_RADIUS';
  static const String comingSoon = 'COMING_SOON';
  static const String cityNotListed = 'CITY_NOT_LISTED';
  static const String cityInactive = 'CITY_INACTIVE';
  static const String vendorNotInCity = 'VENDOR_NOT_IN_CITY';
}

class ServiceabilityResultModel {
  const ServiceabilityResultModel({
    required this.code,
    required this.serviceable,
    required this.canBrowse,
    required this.canAddToCart,
    required this.canCheckout,
    required this.message,
    this.city,
    this.distanceKm,
    this.radiusKm,
    this.requiresAddressVerification = false,
    this.needsPinConfirmation = false,
    this.accuracyWarning = false,
    this.nearestCity,
    this.activeCitySuggestions = const [],
  });

  final String code;
  final bool serviceable;
  final bool canBrowse;
  final bool canAddToCart;
  final bool canCheckout;
  final String message;
  final CityModel? city;
  final double? distanceKm;
  final double? radiusKm;
  final bool requiresAddressVerification;
  final bool needsPinConfirmation;
  final bool accuracyWarning;
  final NearestCitySummary? nearestCity;
  final List<CityModel> activeCitySuggestions;

  factory ServiceabilityResultModel.fromJson(Map<String, dynamic> json) {
    final rawCity = json['city'];
    final rawNearest = json['nearestCity'];
    final rawSuggestions = json['activeCitySuggestions'];
    final isServiceable =
        json['serviceable'] as bool? ?? json['isServiceable'] as bool? ?? false;
    final rawStatus = (json['code'] ?? json['status'] ?? '').toString();
    final normalizedCode = switch (rawStatus.toUpperCase()) {
      'SERVICEABLE' => ServiceabilityCode.serviceable,
      'ADDRESS_REQUIRED' => ServiceabilityCode.addressRequired,
      'OUT_OF_RADIUS' => ServiceabilityCode.outOfRadius,
      'COMING_SOON' => ServiceabilityCode.comingSoon,
      'CITY_NOT_LISTED' => ServiceabilityCode.cityNotListed,
      'CITY_INACTIVE' => ServiceabilityCode.cityInactive,
      'VENDOR_NOT_IN_CITY' => ServiceabilityCode.vendorNotInCity,
      _ => isServiceable
          ? ServiceabilityCode.serviceable
          : ServiceabilityCode.cityNotListed,
    };

    return ServiceabilityResultModel(
      code: normalizedCode,
      serviceable: isServiceable,
      canBrowse: json['canBrowse'] as bool? ?? isServiceable,
      canAddToCart: json['canAddToCart'] as bool? ?? isServiceable,
      canCheckout: json['canCheckout'] as bool? ?? isServiceable,
      message: (json['message'] ?? '').toString(),
      city: rawCity is Map
          ? CityModel.fromJson(Map<String, dynamic>.from(rawCity))
          : null,
      distanceKm: _toNullableDouble(json['distanceKm']),
      radiusKm: _toNullableDouble(json['radiusKm']),
      requiresAddressVerification:
          json['requiresAddressVerification'] as bool? ?? false,
      needsPinConfirmation: json['needsPinConfirmation'] as bool? ?? false,
      accuracyWarning: json['accuracyWarning'] as bool? ?? false,
      nearestCity: rawNearest is Map
          ? NearestCitySummary.fromJson(Map<String, dynamic>.from(rawNearest))
          : null,
      activeCitySuggestions: rawSuggestions is List
          ? rawSuggestions
              .whereType<Map>()
              .map((e) => CityModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'serviceable': serviceable,
        'canBrowse': canBrowse,
        'canAddToCart': canAddToCart,
        'canCheckout': canCheckout,
        'message': message,
        if (city != null) 'city': city!.toJson(),
        if (distanceKm != null) 'distanceKm': distanceKm,
        if (radiusKm != null) 'radiusKm': radiusKm,
        'requiresAddressVerification': requiresAddressVerification,
        'needsPinConfirmation': needsPinConfirmation,
        'accuracyWarning': accuracyWarning,
        if (nearestCity != null) 'nearestCity': nearestCity!.toJson(),
        'activeCitySuggestions':
            activeCitySuggestions.map((e) => e.toJson()).toList(),
      };

  ServiceabilityResultModel copyWith({
    String? code,
    bool? serviceable,
    bool? canBrowse,
    bool? canAddToCart,
    bool? canCheckout,
    String? message,
    CityModel? city,
    double? distanceKm,
    double? radiusKm,
    bool? requiresAddressVerification,
    bool? needsPinConfirmation,
    bool? accuracyWarning,
    NearestCitySummary? nearestCity,
    List<CityModel>? activeCitySuggestions,
  }) {
    return ServiceabilityResultModel(
      code: code ?? this.code,
      serviceable: serviceable ?? this.serviceable,
      canBrowse: canBrowse ?? this.canBrowse,
      canAddToCart: canAddToCart ?? this.canAddToCart,
      canCheckout: canCheckout ?? this.canCheckout,
      message: message ?? this.message,
      city: city ?? this.city,
      distanceKm: distanceKm ?? this.distanceKm,
      radiusKm: radiusKm ?? this.radiusKm,
      requiresAddressVerification:
          requiresAddressVerification ?? this.requiresAddressVerification,
      needsPinConfirmation: needsPinConfirmation ?? this.needsPinConfirmation,
      accuracyWarning: accuracyWarning ?? this.accuracyWarning,
      nearestCity: nearestCity ?? this.nearestCity,
      activeCitySuggestions:
          activeCitySuggestions ?? this.activeCitySuggestions,
    );
  }
}

class CartSwitchLocationResultModel {
  const CartSwitchLocationResultModel({
    this.remainingItems = const [],
    this.removedItems = const [],
    this.requiresConfirmation = false,
    this.totals = const {},
  });

  final List<Map<String, dynamic>> remainingItems;
  final List<Map<String, dynamic>> removedItems;
  final bool requiresConfirmation;
  final Map<String, dynamic> totals;

  factory CartSwitchLocationResultModel.fromJson(Map<String, dynamic> json) {
    final rem = json['remainingItems'] ?? json['validItems'];
    final rm = json['removedItems'] ?? json['unavailableItems'];
    return CartSwitchLocationResultModel(
      remainingItems: rem is List
          ? rem.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const [],
      removedItems: rm is List
          ? rm.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const [],
      requiresConfirmation: json['requiresConfirmation'] as bool? ??
          json['hasConflicts'] as bool? ??
          false,
      totals: json['totals'] is Map
          ? Map<String, dynamic>.from(json['totals'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'remainingItems': remainingItems,
        'removedItems': removedItems,
        'requiresConfirmation': requiresConfirmation,
        'totals': totals,
      };
}

class GeocodeSuggestionModel {
  const GeocodeSuggestionModel({
    required this.placeId,
    required this.title,
    this.subtitle = '',
    this.lat,
    this.lng,
    this.city = '',
    this.state = '',
  });

  final String placeId;
  final String title;
  final String subtitle;
  final double? lat;
  final double? lng;
  final String city;
  final String state;

  bool get hasCoords => isValidLatLng(lat, lng);

  factory GeocodeSuggestionModel.fromJson(Map<String, dynamic> json) {
    final coords = parseBackendCoordinates(json);
    return GeocodeSuggestionModel(
      placeId: (json['placeId'] ?? '').toString(),
      title: (json['title'] ?? json['displayName'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      lat: coords?.lat,
      lng: coords?.lng,
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'placeId': placeId,
        'title': title,
        'subtitle': subtitle,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        'city': city,
        'state': state,
      };
}

class ReverseGeocodeModel {
  const ReverseGeocodeModel({
    required this.formattedAddress,
    this.city = '',
    this.state = '',
    this.country = '',
  });

  final String formattedAddress;
  final String city;
  final String state;
  final String country;

  factory ReverseGeocodeModel.fromJson(Map<String, dynamic> json) {
    return ReverseGeocodeModel(
      formattedAddress: (json['formattedAddress'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
    );
  }
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value.isFinite ? value : null;
  if (value is num) return value.toDouble().isFinite ? value.toDouble() : null;
  final parsed = double.tryParse(value.toString());
  return parsed != null && parsed.isFinite ? parsed : null;
}

int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
