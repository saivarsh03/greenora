import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';

/// Persisted list of recent unified search queries (newest first, max 6).
class RecentSearchesNotifier extends Notifier<List<String>> {
  static const int _maxItems = 6;

  @override
  List<String> build() {
    final raw = ref
        .watch(storageServiceProvider)
        .getString(AppConstants.keyRecentSearches);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {
      // Recover safely from corrupted JSON.
    }
    return const [];
  }

  void record(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    final next = [
      trimmed,
      ...state.where((e) => e.toLowerCase() != trimmed.toLowerCase()),
    ].take(_maxItems).toList();
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(AppConstants.keyRecentSearches, jsonEncode(next)),
    );
  }

  void clear() {
    state = const [];
    unawaited(
      ref.read(storageServiceProvider).remove(AppConstants.keyRecentSearches),
    );
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
      RecentSearchesNotifier.new,
    );
