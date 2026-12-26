import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';

/// Persisted set of upcoming event IDs the user has RSVP'd to locally.
class EventRsvpNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final raw = ref
        .watch(storageServiceProvider)
        .getString(AppConstants.keyEventsRsvpIds);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toSet();
    } catch (_) {
      // Recover cleanly on corrupted JSON.
    }
    return <String>{};
  }

  /// Toggles RSVP state for [eventId]. Returns `true` if now attending.
  bool toggle(String eventId) {
    final next = Set<String>.from(state);
    final isNowGoing = next.add(eventId);
    if (!isNowGoing) {
      next.remove(eventId);
    }
    state = next;
    unawaited(
      ref
          .read(storageServiceProvider)
          .setString(AppConstants.keyEventsRsvpIds, jsonEncode(next.toList())),
    );
    return isNowGoing;
  }
}

final eventRsvpProvider = NotifierProvider<EventRsvpNotifier, Set<String>>(
  EventRsvpNotifier.new,
);
