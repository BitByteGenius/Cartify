import 'package:cartify/features/shop/models/location_models.dart';

class AddressModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String street;
  final String postalCode;
  final String city;
  final String state;
  final String country;
  final DateTime? dateTime;
  bool selectedAddress;
  final double? locationLat;
  final double? locationLng;
  /// Display-only PIN code; NEVER used for delivery eligibility checks.
  final String pinCode;
  /// Cached server display hint only; always revalidated on cart/checkout.
  final String? lastServiceability;

  AddressModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.state,
    required this.country,
    this.dateTime,
    this.selectedAddress = false,
    this.locationLat,
    this.locationLng,
    this.pinCode = '',
    this.lastServiceability,
  });

  bool get hasCoordinates => isValidLatLng(locationLat, locationLng);

  /// Empty Model
  static AddressModel empty() => AddressModel(
        id: '',
        name: '',
        phoneNumber: '',
        street: '',
        postalCode: '',
        city: '',
        state: '',
        country: '',
      );

  /// Convert Model to JSON. Always sends `{ lat, lng }` instead of raw `[lng, lat]`.
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phoneNumber": phoneNumber,
      "street": street,
      "postalCode": postalCode,
      "pinCode": pinCode.isNotEmpty ? pinCode : postalCode,
      "city": city,
      "state": state,
      "country": country,
      "dateTime": dateTime?.toIso8601String(),
      "selectedAddress": selectedAddress,
      if (hasCoordinates) ...{
        "lat": locationLat,
        "lng": locationLng,
      },
    };
  }

  /// Create Model from Backend JSON. Converts GeoJSON `[lng, lat]` -> `(locationLat, locationLng)`.
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final parsedCoords = parseBackendCoordinates(json["location"]) ??
        parseBackendCoordinates({
          "lat": json["locationLat"] ?? json["lat"],
          "lng": json["locationLng"] ?? json["lng"],
        });

    return AddressModel(
      id: (json["_id"] ?? json["id"] ?? '').toString(),
      name: (json["name"] ?? '').toString(),
      phoneNumber: (json["phoneNumber"] ?? '').toString(),
      street: (json["street"] ?? '').toString(),
      postalCode: (json["postalCode"] ?? '').toString(),
      pinCode: (json["pinCode"] ?? json["postalCode"] ?? '').toString(),
      city: (json["city"] ?? '').toString(),
      state: (json["state"] ?? '').toString(),
      country: (json["country"] ?? '').toString(),
      dateTime: json["dateTime"] != null
          ? DateTime.tryParse(json["dateTime"].toString())
          : null,
      selectedAddress: json["selectedAddress"] as bool? ?? false,
      locationLat: parsedCoords?.lat,
      locationLng: parsedCoords?.lng,
      lastServiceability: json["lastServiceability"]?.toString(),
    );
  }

  /// Copy With
  AddressModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? street,
    String? postalCode,
    String? city,
    String? state,
    String? country,
    DateTime? dateTime,
    bool? selectedAddress,
    double? locationLat,
    double? locationLng,
    String? pinCode,
    String? lastServiceability,
  }) {
    return AddressModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      street: street ?? this.street,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      dateTime: dateTime ?? this.dateTime,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      pinCode: pinCode ?? this.pinCode,
      lastServiceability: lastServiceability ?? this.lastServiceability,
    );
  }

  @override
  String toString() {
    return '$street, $city, $state - $postalCode, $country';
  }
}
