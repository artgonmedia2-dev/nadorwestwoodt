import 'package:nador_mobile/domain/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  @override final int id;
  @override final String type;
  @override final String firstName;
  @override final String lastName;
  @override final String? email;
  @override final String phone;
  @override final String address;
  @override final String city;
  @override final String? state;
  @override final String? postalCode;
  @override final String country;
  @override final bool isDefault;

  const AddressModel({
    required this.id,
    required this.type,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.phone,
    required this.address,
    required this.city,
    this.state,
    this.postalCode,
    required this.country,
    required this.isDefault,
  }) : super(
          id: id,
          type: type,
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          address: address,
          city: city,
          state: state,
          postalCode: postalCode,
          country: country,
          isDefault: isDefault,
        );

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      type: (json['type'] ?? 'shipping').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      email: json['email']?.toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: json['state']?.toString(),
      postalCode: json['postal_code']?.toString(),
      country: (json['country'] ?? 'MA').toString(),
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'address': address,
    'city': city,
    'state': state,
    'postal_code': postalCode,
    'country': country,
    'is_default': isDefault,
  };
}
