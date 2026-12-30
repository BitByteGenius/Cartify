/// Mock location payloads strictly isolated under `data/mock/` for offline dev & QA.
const Map<String, dynamic> mockLocationConfigJson = {
  'countryBias': 'IN',
  'labels': {
    'sheetTitle': 'Choose your delivery location',
    'sheetSubtitle':
        'Use live GPS or pick your city so we show accurate availability and pricing.',
    'gpsButtonLabel': 'Use current GPS location',
    'gpsDetectingLabel': 'Detecting your location...',
    'manualSearchHint': 'Search your city or town',
    'openSettingsLabel': 'Open Settings',
    'waitlistButtonLabel': 'Notify me when we launch',
  },
  'messages': {
    'permissionRationale':
        'Allow location access to verify delivery availability in your exact area.',
    'waitlistSubmittedMessage':
        'Thanks! You are on the waitlist. We will notify you as soon as we launch.',
    'offlineRetryMessage':
        'Showing your last saved location. Check your connection to revalidate.',
    'outOfRadiusMessage': "Sorry! We currently don't deliver to your location.",
    'comingSoonMessage':
        "Coming Soon! We're working hard to bring our services to your city.",
    'cityNotListedMessage':
        "We haven't launched in your city yet. Stay tuned!",
  },
  'featureFlags': {
    'enableGps': true,
    'enableManualSearch': true,
    'enableWaitlist': true,
  },
};

/// Note: MongoDB GeoJSON uses `[longitude, latitude]` order.
const List<Map<String, dynamic>> mockCitiesJson = [
  {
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
      'tagline': 'Fresh essentials in 25 mins',
      'estimatedEtaMin': 25,
    },
  },
  {
    'id': 'city-patna',
    'name': 'Patna',
    'state': 'Bihar',
    'slug': 'patna-bihar',
    'status': 'active',
    'center': {
      'type': 'Point',
      'coordinates': [85.1376, 25.5941],
    },
    'deliveryRadiusKm': 15,
    'displayMeta': {
      'tagline': 'Express citywide delivery',
      'estimatedEtaMin': 20,
    },
  },
  {
    'id': 'city-buxar',
    'name': 'Buxar',
    'state': 'Bihar',
    'slug': 'buxar-bihar',
    'status': 'coming_soon',
    'center': {
      'type': 'Point',
      'coordinates': [83.9777, 25.5647],
    },
    'deliveryRadiusKm': 10,
    'displayMeta': {
      'tagline': 'Launching soon in Buxar',
      'estimatedEtaMin': 30,
    },
  },
];

/// Sample unavailable item returned during mock cart-switch QA.
const Map<String, dynamic> mockCartSwitchRemovedItem = {
  'productId': 'prod-local-only',
  'title': 'Itarhi Farm Fresh Milk',
  'reason': 'VENDOR_NOT_IN_CITY',
};
