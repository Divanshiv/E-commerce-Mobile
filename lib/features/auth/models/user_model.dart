class Address {
  final String? id;
  final String street;
  final String city;
  final String state;
  final String pincode;
  final String? phone;
  final bool isDefault;

  Address({
    this.id,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    this.phone,
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['_id']?.toString(),
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      phone: json['phone'],
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'street': street,
        'city': city,
        'state': state,
        'pincode': pincode,
        if (phone != null) 'phone': phone,
        'isDefault': isDefault,
      };

  String get fullAddress => '$street, $city, $state - $pincode';
}

class User {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? avatar;
  final String role;
  final List<Address> addresses;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.avatar,
    this.role = 'user',
    this.addresses = const [],
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    final addressList = json['address'];
    List<Address> addresses = [];
    if (addressList is List) {
      addresses = addressList
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      role: json['role'] ?? 'user',
      addresses: addresses,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'email': email,
        'name': name,
        'phone': phone,
        'avatar': avatar,
        'role': role,
        'address': addresses.map((a) => a.toJson()).toList(),
      };

  Address? get defaultAddress =>
      addresses.cast<Address?>().firstWhere(
            (a) => a!.isDefault,
            orElse: () => addresses.isNotEmpty ? addresses.first : null,
          );
}
