import 'dart:convert';
import 'dart:typed_data';

/// Immutable local user profile model persisted via [StorageService].
final class UserProfile {
  const UserProfile({
    required this.name,
    required this.bio,
    required this.location,
    required this.email,
    required this.phone,
    required this.favoriteFocus,
    required this.joinedYear,
    this.avatarBytes,
    this.avatarName,
  });

  /// Safe upper bound for storing base64 avatar bytes in key-value storage.
  static const int maxPersistedAvatarBytes = 1000000;

  static const UserProfile defaultProfile = UserProfile(
    name: 'Greenora Member',
    bio: 'Growing organic herbs, saving rainwater, and learning with neighbors.',
    location: 'Oakridge District',
    email: 'member@greenora.example',
    phone: '+91 98765 43210',
    favoriteFocus: 'Organic Gardening',
    joinedYear: 2026,
  );

  final String name;
  final String bio;
  final String location;
  final String email;
  final String phone;
  final String favoriteFocus;
  final int joinedYear;
  final Uint8List? avatarBytes;
  final String? avatarName;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.trim().isEmpty ? 'G' : name.trim()[0].toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? bio,
    String? location,
    String? email,
    String? phone,
    String? favoriteFocus,
    int? joinedYear,
    Uint8List? avatarBytes,
    String? avatarName,
    bool clearAvatar = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      favoriteFocus: favoriteFocus ?? this.favoriteFocus,
      joinedYear: joinedYear ?? this.joinedYear,
      avatarBytes: clearAvatar ? null : (avatarBytes ?? this.avatarBytes),
      avatarName: clearAvatar ? null : (avatarName ?? this.avatarName),
    );
  }

  Map<String, Object?> toJson() {
    final encodedAvatar =
        avatarBytes != null && avatarBytes!.length <= maxPersistedAvatarBytes
        ? base64Encode(avatarBytes!)
        : null;

    return {
      'name': name,
      'bio': bio,
      'location': location,
      'email': email,
      'phone': phone,
      'favoriteFocus': favoriteFocus,
      'joinedYear': joinedYear,
      'avatarBase64': encodedAvatar,
      'avatarName': encodedAvatar != null ? avatarName : null,
    };
  }

  factory UserProfile.fromJson(Map<String, Object?> json) {
    final rawAvatar = json['avatarBase64'] as String?;
    Uint8List? decodedAvatar;
    if (rawAvatar != null && rawAvatar.isNotEmpty) {
      try {
        decodedAvatar = base64Decode(rawAvatar);
      } catch (_) {
        decodedAvatar = null;
      }
    }

    return UserProfile(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name']! as String).trim()
          : defaultProfile.name,
      bio: (json['bio'] as String?) ?? defaultProfile.bio,
      location: (json['location'] as String?) ?? defaultProfile.location,
      email: (json['email'] as String?) ?? defaultProfile.email,
      phone: (json['phone'] as String?) ?? defaultProfile.phone,
      favoriteFocus:
          (json['favoriteFocus'] as String?) ?? defaultProfile.favoriteFocus,
      joinedYear: (json['joinedYear'] as int?) ?? defaultProfile.joinedYear,
      avatarBytes: decodedAvatar,
      avatarName: decodedAvatar != null ? json['avatarName'] as String? : null,
    );
  }
}
