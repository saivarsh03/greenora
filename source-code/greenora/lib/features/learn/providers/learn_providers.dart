import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../core/services/storage_service.dart';

Set<String> _readIdSet(StorageService storage, String key) {
  final raw = storage.getString(key);
  if (raw == null || raw.isEmpty) return <String>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.whereType<String>().toSet();
  } catch (_) {
    // Recover gracefully on corrupted payloads.
  }
  return <String>{};
}

/// Persisted set of bookmarked Learning Hub topic IDs.
class BookmarkedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyLearnBookmarkedIds,
  );

  void toggle(String topicId) {
    final next = Set<String>.from(state);
    if (!next.add(topicId)) {
      next.remove(topicId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(AppConstants.keyLearnBookmarkedIds, jsonEncode(next.toList())),
    );
  }
}

/// Persisted set of completed Learning Hub topic IDs for progress tracking.
class CompletedTopicsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readIdSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyLearnCompletedIds,
  );

  void toggle(String topicId) {
    final next = Set<String>.from(state);
    if (!next.add(topicId)) {
      next.remove(topicId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(AppConstants.keyLearnCompletedIds, jsonEncode(next.toList())),
    );
  }
}

final bookmarkedTopicsProvider =
    NotifierProvider<BookmarkedTopicsNotifier, Set<String>>(
      BookmarkedTopicsNotifier.new,
    );

final completedTopicsProvider =
    NotifierProvider<CompletedTopicsNotifier, Set<String>>(
      CompletedTopicsNotifier.new,
    );
