import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../data/models/user_profile.dart';

/// Persists editable user profile details and avatar photo locally.
class UserProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final raw = ref
        .watch(storageServiceProvider)
        .getString(AppConstants.keyUserProfile);
    if (raw == null || raw.isEmpty) {
      return UserProfile.defaultProfile;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return UserProfile.fromJson(decoded);
      }
    } catch (_) {
      // Recover gracefully from corrupted storage JSON.
    }
    return UserProfile.defaultProfile;
  }

  void updateDetails({
    required String name,
    required String bio,
    required String location,
    required String email,
    required String phone,
    required String favoriteFocus,
    Uint8List? avatarBytes,
    String? avatarName,
    bool clearAvatar = false,
  }) {
    final next = state.copyWith(
      name: name.trim(),
      bio: bio.trim(),
      location: location.trim(),
      email: email.trim(),
      phone: phone.trim(),
      favoriteFocus: favoriteFocus.trim(),
      avatarBytes: avatarBytes,
      avatarName: avatarName,
      clearAvatar: clearAvatar,
    );
    state = next;
    unawaited(_persist(next));
  }

  void setAvatar({required Uint8List bytes, required String name}) {
    final next = state.copyWith(avatarBytes: bytes, avatarName: name);
    state = next;
    unawaited(_persist(next));
  }

  void removeAvatar() {
    final next = state.copyWith(clearAvatar: true);
    state = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(UserProfile profile) => ref
      .read(storageServiceProvider)
      .setString(AppConstants.keyUserProfile, jsonEncode(profile.toJson()));
}

final userProfileProvider = NotifierProvider<UserProfileNotifier, UserProfile>(
  UserProfileNotifier.new,
);
