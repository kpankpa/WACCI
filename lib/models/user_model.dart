import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final List<Address> addresses;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final UserRole role;
  final bool? isActive;

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.profileImageUrl,
    this.addresses = const [],
    required this.createdAt,
    this.updatedAt,
    this.role = UserRole.customer,
    this.isActive,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      phoneNumber: map['phoneNumber'],
      profileImageUrl: map['profileImageUrl'],
      addresses: (map['addresses'] as List<dynamic>?)
          ?.map((address) => Address.fromMap(address))
          .toList() ?? [],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
      role: UserRole.values.firstWhere(
        (role) => role.toString() == 'UserRole.${map['role']}',
        orElse: () => UserRole.customer,
      ),
      isActive: map['isActive'] ?? true, // Default to true if not specified
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'addresses': addresses.map((address) => address.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'role': role.toString().split('.').last,
      'isActive': isActive ?? true, // Default to true if not specified
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? profileImageUrl,
    List<Address>? addresses,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserRole? role,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      addresses: addresses ?? this.addresses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}

class Address {
  final String id;
  final String title;
  final String street;
  final String city;
  final String region;
  final String country;
  final String? postalCode;
  final String? additionalInfo;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  Address({
    required this.id,
    required this.title,
    required this.street,
    required this.city,
    required this.region,
    this.country = 'Ghana',
    this.postalCode,
    this.additionalInfo,
    this.isDefault = false,
    this.latitude,
    this.longitude,
  });

  String get fullAddress {
    final parts = [street, city, region, country];
    return parts.where((part) => part.isNotEmpty).join(', ');
  }

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      region: map['region'] ?? '',
      country: map['country'] ?? 'Ghana',
      postalCode: map['postalCode'],
      additionalInfo: map['additionalInfo'],
      isDefault: map['isDefault'] ?? false,
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'street': street,
      'city': city,
      'region': region,
      'country': country,
      'postalCode': postalCode,
      'additionalInfo': additionalInfo,
      'isDefault': isDefault,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Address copyWith({
    String? id,
    String? title,
    String? street,
    String? city,
    String? region,
    String? country,
    String? postalCode,
    String? additionalInfo,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      street: street ?? this.street,
      city: city ?? this.city,
      region: region ?? this.region,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

enum UserRole {
  customer,
  admin,
  staff,
}
