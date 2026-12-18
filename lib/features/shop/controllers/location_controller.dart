import 'package:cartify/data/repositories/location_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LocationController extends GetxController {
  LocationController({
    this.autoInitialize = true,
    LocationRepository? repository,
  }) : _repository = repository ?? LocationRepositoryProvider.create();

  static LocationController get instance => Get.find();

  final bool autoInitialize;
  final LocationRepository _repository;

  final RxList<String> availableLocationTypes = <String>[].obs;
  static const String _typeStorageKey = 'OJIKART_LOCATION_TYPE';
  static const String _addressStorageKey = 'OJIKART_LOCATION_ADDRESS';

  final RxString selectedLocationType = ''.obs;
  final RxString currentAddress = ''.obs;
  final RxnDouble latitude = RxnDouble();
  final RxnDouble longitude = RxnDouble();
  final RxBool isFetchingLocation = false.obs;
  final RxBool permissionDenied = false.obs;
  final RxBool needsTypePrompt = false.obs;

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
      _syncLocationTypes();
      fetchCurrentLocation(promptPermission: true);
    }
  }

  Future<void> _syncLocationTypes() async {
    try {
      final types = await _repository.fetchLocationTypes();
      if (types.isNotEmpty) {
        availableLocationTypes.assignAll(types);
      }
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
      }
    } catch (_) {}
  }

  void _saveCachedLocation() {
    final storage = _storageOrNull;
    if (storage == null) return;
    try {
      storage.write(_typeStorageKey, selectedLocationType.value);
      storage.write(_addressStorageKey, currentAddress.value);
    } catch (_) {}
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
    _saveCachedLocation();
  }

  Future<void> fetchCurrentLocation({bool promptPermission = true}) async {
    if (isFetchingLocation.value) return;
    try {
      isFetchingLocation.value = true;
      permissionDenied.value = false;

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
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

      final resolved = await reverseGeocodeCoordinates(
        position.latitude,
        position.longitude,
      );
      if (resolved.isNotEmpty) {
        currentAddress.value = resolved;
        _saveCachedLocation();
      }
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
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) {
        return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
      }
      final place = placemarks.first;
      return formatPlacemark(place);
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
