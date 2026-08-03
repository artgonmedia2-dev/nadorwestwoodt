class AddressEntity {
  final int id;
  final String type;
  final String firstName;
  final String lastName;
  final String? email;
  final String phone;
  final String address;
  final String city;
  final String? state;
  final String? postalCode;
  final String country;
  final bool isDefault;

  const AddressEntity({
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
  });

  String get fullName => '$firstName $lastName';
  String get fullAddress => '$address, $city, ${state ?? ''} $postalCode, $country';
}
