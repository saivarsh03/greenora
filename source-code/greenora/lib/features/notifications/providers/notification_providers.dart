import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_providers.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/datasources/notifications_seed_data.dart';

Set<String> _readNotificationSet(StorageService storage, String key) {
  final raw = storage.getString(key);
  if (raw == null || raw.isEmpty) return <String>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.whereType<String>().toSet();
  } catch (_) {
    // Recover safely from corrupted JSON.
  }
  return <String>{};
}

/// Persisted set of notification IDs marked as read.
class ReadNotificationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readNotificationSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyReadNotificationIds,
  );

  void markRead(String id) {
    if (state.contains(id)) return;
    final next = {...state, id};
    state = next;
    unawaited(_persist(next));
  }

  void toggleRead(String id) {
    final next = Set<String>.from(state);
    if (!next.add(id)) {
      next.remove(id);
    }
    state = next;
    unawaited(_persist(next));
  }

  void markAllRead(Iterable<String> ids) {
    final next = {...state, ...ids};
    state = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(Set<String> ids) => ref
      .read(storageServiceProvider)
      .setString(AppConstants.keyReadNotificationIds, jsonEncode(ids.toList()));
}

/// Persisted set of dismissed notification IDs.
class DismissedNotificationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => _readNotificationSet(
    ref.watch(storageServiceProvider),
    AppConstants.keyDismissedNotificationIds,
  );

  void dismiss(String id) {
    if (state.contains(id)) return;
    final next = {...state, id};
    state = next;
    unawaited(_persist(next));
  }

  void restore(String id) {
    if (!state.contains(id)) return;
    final next = Set<String>.from(state)..remove(id);
    state = next;
    unawaited(_persist(next));
  }

  void restoreAll() {
    state = <String>{};
    unawaited(_persist(const <String>{}));
  }

  Future<void> _persist(Set<String> ids) => ref
      .read(storageServiceProvider)
      .setString(
        AppConstants.keyDismissedNotificationIds,
        jsonEncode(ids.toList()),
      );
}

final readNotificationsProvider =
    NotifierProvider<ReadNotificationsNotifier, Set<String>>(
      ReadNotificationsNotifier.new,
    );

final dismissedNotificationsProvider =
    NotifierProvider<DismissedNotificationsNotifier, Set<String>>(
      DismissedNotificationsNotifier.new,
    );

/// Live unread notification count powering AppBar badges.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final readIds = ref.watch(readNotificationsProvider);
  final dismissedIds = ref.watch(dismissedNotificationsProvider);
  return NotificationsSeedData.all
      .where((n) => !dismissedIds.contains(n.id) && !readIds.contains(n.id))
      .length;
});
