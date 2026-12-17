class UserAddress {
  const UserAddress({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;

  factory UserAddress.fromJson(Map<String, dynamic> json) => UserAddress(
    street: json['street'] as String? ?? '',
    suite: json['suite'] as String? ?? '',
    city: json['city'] as String? ?? '',
    zipcode: json['zipcode'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'street': street,
    'suite': suite,
    'city': city,
    'zipcode': zipcode,
  };
}

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
  });

  final int id;
  final String name;
  final String email;
  final UserAddress address;

  factory User.fromJson(Map<String, dynamic> json) {
    final addressJson = json['address'];
    return User(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? 'Без імені',
      email: json['email'] as String? ?? '',
      address: UserAddress.fromJson(
        addressJson is Map<String, dynamic>
            ? addressJson
            : const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'address': address.toJson(),
  };
}
