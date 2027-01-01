import 'role.dart';

class UserAccount {
  const UserAccount({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    required this.password,
    this.farm,
    this.km,
    this.address,
  });

  final String id;
  final Role role;
  final String name;
  final String phone;
  final String password;
  final String? farm;
  final int? km;
  final String? address;

  UserAccount copyWith({
    String? id,
    Role? role,
    String? name,
    String? phone,
    String? password,
    String? farm,
    int? km,
    String? address,
  }) {
    return UserAccount(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      farm: farm ?? this.farm,
      km: km ?? this.km,
      address: address ?? this.address,
    );
  }
}
