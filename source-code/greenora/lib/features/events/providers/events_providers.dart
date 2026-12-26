import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';

/// Persisted registration records mapping `eventId -> ISO-8601 timestamp`.
class EventRegistrationsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    final storage = ref.watch(storageServiceProvider);
    final rawMap = storage.getString(AppConstants.keyEventsRegistrations);
    if (rawMap != null && rawMap.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMap);
        if (decoded is Map<String, Object?>) {
          return {
            for (final entry in decoded.entries)
              if (entry.value is String) entry.key: entry.value! as String,
          };
        }
      } catch (_) {
        // Recover gracefully from corrupted storage.
      }
    }

    // Legacy migration: hydrate from previously stored ID set if present.
    final legacyRaw = storage.getString(AppConstants.keyEventsRsvpIds);
    if (legacyRaw != null && legacyRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(legacyRaw);
        if (decoded is List) {
          final nowIso = DateTime.now().toIso8601String();
          return {
            for (final id in decoded.whereType<String>()) id: nowIso,
          };
        }
      } catch (_) {
        // Ignore corrupted legacy payload.
      }
    }

    return <String, String>{};
  }

  /// Registers the user for [eventId]. Returns `true` if newly registered.
  bool register(String eventId) {
    if (state.containsKey(eventId)) return false;
    final next = Map<String, String>.from(state)
      ..[eventId] = DateTime.now().toIso8601String();
    state = next;
    unawaited(_persist(next));
    return true;
  }

  /// Cancels registration for [eventId]. Returns `true` if removed.
  bool cancel(String eventId) {
    if (!state.containsKey(eventId)) return false;
    final next = Map<String, String>.from(state)..remove(eventId);
    state = next;
    unawaited(_persist(next));
    return true;
  }

  /// Toggles registration state for [eventId]. Returns `true` if now registered.
  bool toggle(String eventId) {
    return state.containsKey(eventId) ? !cancel(eventId) : register(eventId);
  }

  Future<void> _persist(Map<String, String> data) async {
    final storage = ref.read(storageServiceProvider);
    await storage.setString(
      AppConstants.keyEventsRegistrations,
      jsonEncode(data),
    );
    await storage.setString(
      AppConstants.keyEventsRsvpIds,
      jsonEncode(data.keys.toList()),
    );
  }
}

final eventRegistrationsProvider =
    NotifierProvider<EventRegistrationsNotifier, Map<String, String>>(
      EventRegistrationsNotifier.new,
    );

/// Derived set of registered event IDs kept for ergonomic lookups across widgets.
final eventRsvpProvider = Provider<Set<String>>(
  (ref) => ref.watch(eventRegistrationsProvider).keys.toSet(),
);
