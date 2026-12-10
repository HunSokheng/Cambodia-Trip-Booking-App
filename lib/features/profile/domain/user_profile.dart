import 'package:characters/characters.dart';
import 'package:meta/meta.dart';

/// Locally stored traveller profile. There is no sign-in yet: this is the
/// device owner's own details, used to pre-fill booking forms.
@immutable
class UserProfile {
  const UserProfile({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.homeCountry = '',
  });

  final String fullName;
  final String email;
  final String phone;
  final String homeCountry;

  bool get isComplete =>
      fullName.isNotEmpty && email.isNotEmpty && phone.isNotEmpty;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? homeCountry,
  }) => UserProfile(
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    homeCountry: homeCountry ?? this.homeCountry,
  );

  Map<String, Object?> toJson() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'homeCountry': homeCountry,
  };

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
    fullName: json['fullName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    homeCountry: json['homeCountry'] as String? ?? '',
  );
}
