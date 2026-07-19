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
  });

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

  /// Convert Model to JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phoneNumber": phoneNumber,
      "street": street,
      "postalCode": postalCode,
      "city": city,
      "state": state,
      "country": country,
      "dateTime": dateTime?.toIso8601String(),
      "selectedAddress": selectedAddress,
    };
  }

  /// Create Model from Backend JSON
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json["_id"] ?? json["id"] ?? '',
      name: json["name"] ?? '',
      phoneNumber: json["phoneNumber"] ?? '',
      street: json["street"] ?? '',
      postalCode: json["postalCode"] ?? '',
      city: json["city"] ?? '',
      state: json["state"] ?? '',
      country: json["country"] ?? '',
      dateTime: json["dateTime"] != null
          ? DateTime.tryParse(json["dateTime"].toString())
          : null,
      selectedAddress: json["selectedAddress"] ?? false,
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
    );
  }

  @override
  String toString() {
    return '$street, $city, $state - $postalCode, $country';
  }
}