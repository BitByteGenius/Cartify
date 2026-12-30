import 'dart:async';
import 'package:cartify/common/network/api_exception.dart';
import 'package:cartify/data/repositories/location_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/location_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LocationController extends GetxController with WidgetsBindingObserver {
  LocationController({
    this.autoInitialize = true,
    LocationRepository? repository,
  }) : _repository = repository ?? LocationRepositoryProvider.create();

  static LocationController get instance => Get.find();

  final bool autoInitialize;
  final LocationRepository _repository;

  // Lightweight UX-only persistence keys (never trusted for authorization/checkout)
  static const String _typeStorageKey = 'OJIKART_LOCATION_TYPE';
  static const String _addressStorageKey = 'OJIKART_LOCATION_ADDRESS';
  static const String _cityIdKey = 'OJIKART_SELECTED_CITY_ID';
  static const String _cityNameKey = 'OJIKART_SELECTED_CITY_NAME';
  static const String _stateKey = 'OJIKART_SELECTED_STATE';
  static const String _cityStatusKey = 'OJIKART_SELECTED_CITY_STATUS';
  static const String _addressIdKey = 'OJIKART_SELECTED_ADDRESS_ID';
  static const String _lastLatKey = 'OJIKART_LAST_LAT';
  static const String _lastLngKey = 'OJIKART_LAST_LNG';

  final Rx<LocationConfigModel> locationConfig =
      const LocationConfigModel().obs;
  final RxList<String> availableLocationTypes = <String>[].obs;

  final RxString selectedLocationType = ''.obs;
  final RxString currentAddress = ''.obs;
  final RxString selectedCityId = ''.obs;
  final RxString selectedCityName = ''.obs;
  final RxString selectedState = ''.obs;
  final RxString selectedCityStatus = ''.obs;
  final RxString selectedAddressId = ''.obs;
  final RxnDouble latitude = RxnDouble();
  final RxnDouble longitude = RxnDouble();

  /// Reactive catalog invalidation broadcast.
  /// Home, Store, Brand, Category Listing & Search listen to this to reload per-city pages.
  final RxInt cityVersion = 0.obs;

  /// Latest authoritative server serviceability verdict.
  final Rxn<ServiceabilityResultModel> serviceability =
      Rxn<ServiceabilityResultModel>();

  final RxBool isFetchingLocation = false.obs;
  final RxBool isRevalidating = false.obs;
  final RxBool isOfflineRevalidation = false.obs;
  final RxBool isSearchingCities = false.obs;
  final RxBool isSubmittingWaitlist = false.obs;
  final RxBool permissionDenied = false.obs;
  final RxBool permissionDeniedForever = false.obs;
  final RxBool locationServiceDisabled = false.obs;
  final RxBool needsTypePrompt = false.obs;
  final RxBool hasCompletedInitialSelection = false.obs;
  final RxnString lastErrorMessage = RxnString();

  final RxList<CityModel> citySearchResults = <CityModel>[].obs;
  final RxList<GeocodeSuggestionModel> placeSuggestions =
      <GeocodeSuggestionModel>[].obs;

  Timer? _searchDebounce;
  CancelToken? _citySearchCancel;
  CancelToken? _placeSearchCancel;
  CancelToken? _revalidateCancel;
  int _requestSequence = 0;
  DateTime? _pausedAt;
  bool _returningFromSettings = false;

  bool get canAddToCart => serviceability.value?.canAddToCart ?? true;
  bool get canCheckout => serviceability.value?.canCheckout ?? true;
  bool get isServiceable => serviceability.value?.serviceable ?? true;

  GetStorage? get _storageOrNull {
    try {
      return GetStorage();
    } catch (_) {
      return null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    final cfg = AppConfigController.orRegister.config.value;
    if (cfg.locationTypes.isNotEmpty) {
      availableLocationTypes.assignAll(cfg.locationTypes);
      selectedLocationType.value = cfg.locationTypes.first;
    }
    if (cfg.fetchingLocationText.isNotEmpty) {
      currentAddress.value = cfg.fetchingLocationText;
    }
    _loadCachedLocation();
    if (autoInitialize) {
      _syncInitialData();
      unawaited(silentRevalidate());
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    _citySearchCancel?.cancel();
    _placeSearchCancel?.cancel();
    _revalidateCancel?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final wasInSettings = _returningFromSettings;
      _returningFromSettings = false;
      final longPause = _pausedAt != null &&
          DateTime.now().difference(_pausedAt!) > const Duration(minutes: 2);
      _pausedAt = null;
      if (wasInSettings) {
        unawaited(recheckPermissionStatus());
      }
      if (wasInSettings || longPause) {
        unawaited(silentRevalidate());
      }
    }
  }

  Future<void> _syncInitialData() async {
    try {
      final results = await Future.wait([
        _repository.fetchLocationTypes(),
        _repository.fetchLocationConfig(),
      ]);
      final types = results[0] as List<String>;
      if (types.isNotEmpty) {
        availableLocationTypes.assignAll(types);
      }
      locationConfig.value = results[1] as LocationConfigModel;
    } catch (_) {}
  }

  void _loadCachedLocation() {
    final storage = _storageOrNull;
    if (storage == null) return;
    try {
      final cachedType = storage.read(_typeStorageKey)?.toString();
      if (cachedType != null && availableLocationTypes.contains(cachedType)) {
        selectedLocationType.value = cachedType;
      } else {
        needsTypePrompt.value = true;
      }

      final cachedAddr = storage.read(_addressStorageKey)?.toString();
      if (cachedAddr != null && cachedAddr.trim().isNotEmpty) {
        currentAddress.value = cachedAddr.trim();
        hasCompletedInitialSelection.value = true;
      }

      final cachedCityId = storage.read(_cityIdKey)?.toString();
      if (cachedCityId != null && cachedCityId.isNotEmpty) {
        selectedCityId.value = cachedCityId;
        hasCompletedInitialSelection.value = true;
      }
      selectedCityName.value = storage.read(_cityNameKey)?.toString() ?? '';
      selectedState.value = storage.read(_stateKey)?.toString() ?? '';
      selectedCityStatus.value = storage.read(_cityStatusKey)?.toString() ?? '';
      selectedAddressId.value = storage.read(_addressIdKey)?.toString() ?? '';

      final lat = storage.read(_lastLatKey);
      final lng = storage.read(_lastLngKey);
      if (lat is num && lng is num && isValidLatLng(lat.toDouble(), lng.toDouble())) {
        latitude.value = lat.toDouble();
        longitude.value = lng.toDouble();
      }
    } catch (_) {}
  }

  void _saveCachedLocation() {
    final storage = _storageOrNull;
    if (storage == null) return;
    try {
      storage.write(_typeStorageKey, selectedLocationType.value);
      storage.write(_addressStorageKey, currentAddress.value);
      storage.write(_cityIdKey, selectedCityId.value);
      storage.write(_cityNameKey, selectedCityName.value);
      storage.write(_stateKey, selectedState.value);
      storage.write(_cityStatusKey, selectedCityStatus.value);
      storage.write(_addressIdKey, selectedAddressId.value);
      if (latitude.value != null && longitude.value != null) {
        storage.write(_lastLatKey, latitude.value);
        storage.write(_lastLngKey, longitude.value);
      }
    } catch (_) {}
  }

  void _applyServiceabilityResult(
    ServiceabilityResultModel result, {
    bool updateAddressLabel = false,
  }) {
    final previousCityId = selectedCityId.value;
    serviceability.value = result;
    isOfflineRevalidation.value = false;
    lastErrorMessage.value = null;

    if (result.city != null) {
      selectedCityId.value = result.city!.id;
      selectedCityName.value = result.city!.name;
      selectedState.value = result.city!.state;
      selectedCityStatus.value = result.city!.status;
      if (updateAddressLabel) {
        currentAddress.value = '${result.city!.name}, ${result.city!.state}';
      }
      hasCompletedInitialSelection.value = true;
    } else if (result.code == ServiceabilityCode.outOfRadius ||
        result.code == ServiceabilityCode.cityNotListed) {
      selectedCityStatus.value = result.code;
    }

    _saveCachedLocation();

    if (previousCityId != selectedCityId.value &&
        selectedCityId.value.isNotEmpty) {
      cityVersion.value += 1;
    }
  }

  /// Silent background revalidation on app boot & foreground resume.
  /// Never blocks first paint; keeps last known label on network/timeout errors.
  Future<void> silentRevalidate() async {
    final hasCoords = isValidLatLng(latitude.value, longitude.value);
    final hasManualCity =
        selectedCityId.value.isNotEmpty || selectedCityName.value.isNotEmpty;
    if (!hasCoords && !hasManualCity) return;

    _revalidateCancel?.cancel();
    final token = CancelToken();
    _revalidateCancel = token;
    isRevalidating.value = true;

    try {
      final result = hasCoords
          ? await _repository.resolveCoordinates(
              lat: latitude.value!,
              lng: longitude.value!,
              cancelToken: token,
            )
          : await _repository.checkCity(
              cityId: selectedCityId.value,
              cityName: selectedCityName.value,
              state: selectedState.value,
              cancelToken: token,
            );
      if (token.isCancelled) return;
      _applyServiceabilityResult(result);
    } on NetworkException {
      isOfflineRevalidation.value = true;
    } on TimeoutException {
      isOfflineRevalidation.value = true;
    } on RequestCancelledException {
      // Stale request ignored
    } catch (_) {
      isOfflineRevalidation.value = true;
    } finally {
      if (!token.isCancelled) {
        isRevalidating.value = false;
      }
    }
  }

  Future<void> recheckPermissionStatus() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      locationServiceDisabled.value = !serviceEnabled;
      final perm = await Geolocator.checkPermission();
      permissionDenied.value = perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever;
      permissionDeniedForever.value = perm == LocationPermission.deniedForever;
    } catch (_) {}
  }

  Future<void> openAppSettingsAndRecheck() async {
    _returningFromSettings = true;
    await Geolocator.openAppSettings();
  }

  Future<void> openLocationSettingsAndRecheck() async {
    _returningFromSettings = true;
    await Geolocator.openLocationSettings();
  }

  void setLocationType(String type) {
    if (!availableLocationTypes.contains(type)) return;
    selectedLocationType.value = type;
    needsTypePrompt.value = false;
    _saveCachedLocation();
  }

  void setManualLocation({
    required String type,
    required String address,
  }) {
    if (availableLocationTypes.contains(type)) {
      selectedLocationType.value = type;
    }
    final cleaned = address.trim();
    if (cleaned.isNotEmpty) {
      currentAddress.value = cleaned;
    }
    needsTypePrompt.value = false;
    hasCompletedInitialSelection.value = true;
    _saveCachedLocation();
  }

  /// Authoritative manual city selection verified via backend `check-city`.
  Future<ServiceabilityResultModel?> selectManualCity({
    String? cityId,
    String? cityName,
    String? state,
  }) async {
    final seq = ++_requestSequence;
    isFetchingLocation.value = true;
    lastErrorMessage.value = null;

    try {
      final result = await _repository.checkCity(
        cityId: cityId,
        cityName: cityName,
        state: state,
      );
      if (seq != _requestSequence) return null;
      latitude.value = null;
      longitude.value = null;
      _applyServiceabilityResult(result, updateAddressLabel: true);
      if (result.city == null && (cityName ?? '').trim().isNotEmpty) {
        currentAddress.value = cityName!.trim();
      }
      hasCompletedInitialSelection.value = true;
      _saveCachedLocation();
      return result;
    } catch (e) {
      lastErrorMessage.value = e.toString();
      return null;
    } finally {
      if (seq == _requestSequence) {
        isFetchingLocation.value = false;
      }
    }
  }

  /// Authoritative coordinate resolution via backend `resolve-coordinates`.
  Future<ServiceabilityResultModel?> resolveLatLng({
    required double lat,
    required double lng,
    double? accuracyMeters,
    String? displayLabel,
  }) async {
    final seq = ++_requestSequence;
    isFetchingLocation.value = true;
    lastErrorMessage.value = null;
    try {
      final result = await _repository.resolveCoordinates(
        lat: lat,
        lng: lng,
        accuracyMeters: accuracyMeters,
      );
      if (seq != _requestSequence) return null;
      latitude.value = lat;
      longitude.value = lng;
      if (displayLabel != null && displayLabel.trim().isNotEmpty) {
        currentAddress.value = displayLabel.trim();
      }
      _applyServiceabilityResult(
        result,
        updateAddressLabel: displayLabel == null || displayLabel.trim().isEmpty,
      );
      return result;
    } catch (e) {
      lastErrorMessage.value = e.toString();
      return null;
    } finally {
      if (seq == _requestSequence) {
        isFetchingLocation.value = false;
      }
    }
  }

  void searchCitiesDebounced(String raw) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(searchCities(raw));
    });
  }

  Future<void> searchCities(String raw) async {
    _citySearchCancel?.cancel();
    final token = CancelToken();
    _citySearchCancel = token;
    isSearchingCities.value = true;
    try {
      final results = await _repository.fetchCities(
        q: raw.trim(),
        cancelToken: token,
      );
      if (!token.isCancelled) {
        citySearchResults.assignAll(results);
      }
    } on RequestCancelledException {
      // Ignore cancelled requests
    } catch (_) {
    } finally {
      if (!token.isCancelled) {
        isSearchingCities.value = false;
      }
    }
  }

  Future<void> searchPlaces(String raw, {String? sessionToken}) async {
    _placeSearchCancel?.cancel();
    if (raw.trim().length < 2) {
      placeSuggestions.clear();
      return;
    }
    final token = CancelToken();
    _placeSearchCancel = token;
    try {
      final results = await _repository.geocodeSearch(
        query: raw.trim(),
        sessionToken: sessionToken,
        cancelToken: token,
      );
      if (!token.isCancelled) {
        placeSuggestions.assignAll(results);
      }
    } on RequestCancelledException {
      // Ignore
    } catch (_) {}
  }

  Future<String?> submitWaitlist({
    required String searchedCityText,
    String? stateText,
    String source = 'manual',
    String? contact,
  }) async {
    isSubmittingWaitlist.value = true;
    try {
      final res = await _repository.joinWaitlist(
        searchedCityText: searchedCityText,
        stateText: stateText,
        lat: latitude.value,
        lng: longitude.value,
        matchedCityId: serviceability.value?.city?.id,
        source: source,
        contact: contact,
      );
      return (res['message'] ?? locationConfig.value.waitlistSubmittedMessage)
          .toString();
    } catch (e) {
      lastErrorMessage.value = e.toString();
      return null;
    } finally {
      isSubmittingWaitlist.value = false;
    }
  }

  Future<void> fetchCurrentLocation({bool promptPermission = true}) async {
    if (isFetchingLocation.value) return;
    try {
      isFetchingLocation.value = true;
      permissionDenied.value = false;
      permissionDeniedForever.value = false;
      locationServiceDisabled.value = false;
      lastErrorMessage.value = null;

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        locationServiceDisabled.value = true;
        _applyFallbackAddress('Enable location services for live address');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && promptPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permissionDenied.value = true;
        permissionDeniedForever.value =
            permission == LocationPermission.deniedForever;
        _applyFallbackAddress('Tap to allow location or pick address');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      latitude.value = position.latitude;
      longitude.value = position.longitude;

      final resolvedLabel = await reverseGeocodeCoordinates(
        position.latitude,
        position.longitude,
      );
      if (resolvedLabel.isNotEmpty) {
        currentAddress.value = resolvedLabel;
      }

      // Authoritative backend verification of detected GPS coordinates
      final result = await _repository.resolveCoordinates(
        lat: position.latitude,
        lng: position.longitude,
        accuracyMeters: position.accuracy,
      );
      _applyServiceabilityResult(
        result,
        updateAddressLabel: resolvedLabel.isEmpty,
      );
    } on ApiException catch (e) {
      lastErrorMessage.value = e.message;
      isOfflineRevalidation.value =
          e is NetworkException || e is TimeoutException;
    } catch (_) {
      _applyFallbackAddress(
        AppConfigController.orRegister.config.value.selectDeliveryAreaLabel,
      );
    } finally {
      isFetchingLocation.value = false;
    }
  }

  Future<String> reverseGeocodeCoordinates(double lat, double lng) async {
    try {
      final remote = await _repository.reverseGeocode(lat: lat, lng: lng);
      if (remote.formattedAddress.trim().isNotEmpty) {
        return remote.formattedAddress.trim();
      }
    } catch (_) {}

    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) {
        return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
      }
      return formatPlacemark(placemarks.first);
    } catch (_) {
      return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    }
  }

  static String formatPlacemark(Placemark place) {
    final streetPart = <String>[
      if ((place.subThoroughfare ?? '').trim().isNotEmpty)
        place.subThoroughfare!.trim(),
      if ((place.thoroughfare ?? '').trim().isNotEmpty)
        place.thoroughfare!.trim(),
    ].join(' ').trim();

    final candidates = <String>[
      if (streetPart.isNotEmpty) streetPart else (place.name ?? '').trim(),
      (place.subLocality ?? '').trim(),
      (place.locality ?? '').trim(),
      (place.administrativeArea ?? '').trim(),
      (place.postalCode ?? '').trim(),
    ].where((part) => part.isNotEmpty).toList();

    final seenLower = <String>{};
    final unique = <String>[];
    for (final part in candidates) {
      final lower = part.toLowerCase();
      if (seenLower.add(lower)) {
        unique.add(part);
      }
    }

    if (unique.isEmpty) {
      return 'Current Location';
    }
    return unique.take(3).join(', ');
  }

  void _applyFallbackAddress(String fallback) {
    final fetchingText =
        AppConfigController.orRegister.config.value.fetchingLocationText;
    if (currentAddress.value == fetchingText ||
        currentAddress.value.isEmpty) {
      currentAddress.value = fallback;
    }
  }
}
