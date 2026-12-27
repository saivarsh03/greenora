import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../core/services/storage_service.dart';

Set<String> _readGardenIdSet(
  StorageService storage,
  String key, {
  required Set<String> defaultWhenUnset,
}) {
  final raw = storage.getString(key);
  if (raw == null) return Set<String>.from(defaultWhenUnset);
  if (raw.isEmpty) return <String>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.whereType<String>().toSet();
  } catch (_) {
    // Recover gracefully on corrupted JSON.
  }
  return Set<String>.from(defaultWhenUnset);
}

/// Tracks and persists favorite garden IDs across Explore & Garden Details.
class FavoriteGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readGardenIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyFavoriteGardens,
    defaultWhenUnset: const {'garden-oakridge'},
  );

  void toggle(String gardenId) {
    final next = Set<String>.from(state);
    if (!next.add(gardenId)) {
      next.remove(gardenId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(
            AppConstants.keyFavoriteGardens,
            jsonEncode(next.toList()),
          ),
    );
  }

  bool isFavorite(String gardenId) => state.contains(gardenId);
}

final favoriteGardensProvider =
    NotifierProvider<FavoriteGardensNotifier, Set<String>>(
      FavoriteGardensNotifier.new,
    );

/// Tracks and persists joined garden IDs locally via Hive.
class JoinedGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readGardenIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyJoinedGardens,
    defaultWhenUnset: const <String>{},
  );

  void toggle(String gardenId) {
    final next = Set<String>.from(state);
    if (!next.add(gardenId)) {
      next.remove(gardenId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(
            AppConstants.keyJoinedGardens,
            jsonEncode(next.toList()),
          ),
    );
  }
}

final joinedGardensProvider =
    NotifierProvider<JoinedGardensNotifier, Set<String>>(
      JoinedGardensNotifier.new,
    );
