class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.street,
    required this.building,
    required this.city,
  });
  final String fullName;
  final String email;
  final String phone;
  final String street;
  final String building;
  final String city;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  bool get hasAddress => street.trim().isNotEmpty;
  String get addressLine =>
      hasAddress ? '$street, $building, $city' : 'No delivery address yet';

  UserProfile copyWith(
          {String? fullName,
          String? phone,
          String? street,
          String? building,
          String? city}) =>
      UserProfile(
        fullName: fullName ?? this.fullName,
        email: email,
        phone: phone ?? this.phone,
        street: street ?? this.street,
        building: building ?? this.building,
        city: city ?? this.city,
      );
}

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile(UserProfile profile);
}
