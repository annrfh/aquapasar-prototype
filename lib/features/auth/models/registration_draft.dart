import 'role.dart';

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    required this.name,
    required this.phone,
    this.farm,
    this.km,
    this.address,
  });

  final Role role;
  final String name;
  final String phone;
  final String? farm;
  final int? km;
  final String? address;

  RegistrationDraft copyWith({
    Role? role,
    String? name,
    String? phone,
    String? farm,
    int? km,
    String? address,
  }) {
    return RegistrationDraft(
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      farm: farm ?? this.farm,
      km: km ?? this.km,
      address: address ?? this.address,
    );
  }
}
