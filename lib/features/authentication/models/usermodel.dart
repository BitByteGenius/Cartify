
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/utils/formatters/formatter.dart';

class UserModel {
  final String id;
  String firstName;
  String lastName;
  final String username;
  final String email;
  String phoneNumber;
  String profilePicture;

  /// NEW
  final List<AddressModel> addresses;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.username,
    required this.phoneNumber,
    required this.profilePicture,

    /// NEW
    this.addresses = const [],
  });

  /// Helper function to get full name
  String get fullName => '$firstName $lastName';

  /// Display username with cwt_ prefix
 String get displayUsername => "cwt_$username";

  /// Helper function to format phone number
  String get formattedPhoneNo =>
      TFormatter.formatPhoneNumber(phoneNumber);

  /// Static function to split full name
  static List<String> nameParts(String fullName) =>
      fullName.split(" ");

  /// Static function to generate username
  static String generateUsername(String fullName) {
    List<String> nameParts = fullName.split(" ");

    String firstName = nameParts[0].toLowerCase();

    String lastName =
        nameParts.length > 1 ? nameParts[1].toLowerCase() : "";

    String camelCaseUsername = "$firstName$lastName";

    return "cwt_$camelCaseUsername";
  }

  /// Empty user model
  static UserModel empty() => UserModel(
        id: '',
        firstName: '',
        lastName: '',
        email: '',
        username: '',
        phoneNumber: '',
        profilePicture: '',
        addresses: [],
      );

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'FirstName': firstName,
      'LastName': lastName,
      'Username': username,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'ProfilePicture': profilePicture,

      /// NEW
      'Addresses': addresses.map((e) => e.toJson()).toList(),
    };
  }

  /// Factory method from JSON
  factory UserModel.fromJson(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? data['_id'] ?? data['Id'] ?? '',
      firstName: data['firstName'] ?? data['FirstName'] ?? '',
      lastName: data['lastName'] ?? data['LastName'] ?? '',
      email: data['email'] ?? data['Email'] ?? '',
      username: data['username'] ?? data['Username'] ?? '',
      phoneNumber: data['phoneNumber'] ?? data['PhoneNumber'] ?? '',
      profilePicture: data['profilePicture'] ?? data['ProfilePicture'] ?? '',
      addresses: (data['addresses'] as List<dynamic>?)
              ?.map(
                (e) => AddressModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          (data['Addresses'] as List<dynamic>?)
              ?.map(
                (e) => AddressModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList() ??
          [],
    );
  }
}