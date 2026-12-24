import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage_service.dart';

/// Lightweight in-memory fallback [StorageService] used when no platform
/// `SharedPreferences` override is supplied (e.g. isolated widget tests).
final class InMemoryStorageService implements StorageService {
  final Map<String, Object> _store = {};

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  String? getString(String key) {
    final value = _store[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  bool getBool(String key, {bool defaultValue = false}) {
    final value = _store[key];
    return value is bool ? value : defaultValue;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}

/// Provides the application's [StorageService].
///
/// Overridden in `main.dart` with [SharedPrefsStorageService] backed by
/// `SharedPreferences` for real persistent storage across restarts.
final storageServiceProvider = Provider<StorageService>(
  (ref) => InMemoryStorageService(),
);
