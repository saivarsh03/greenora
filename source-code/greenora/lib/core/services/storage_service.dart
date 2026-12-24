import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over lightweight key-value persistence.
abstract interface class StorageService {
  Future<void> setString(String key, String value);
  String? getString(String key);
  Future<void> setBool(String key, bool value);
  bool getBool(String key, {bool defaultValue = false});
  Future<void> remove(String key);
}

final class SharedPrefsStorageService implements StorageService {
  SharedPrefsStorageService(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  bool getBool(String key, {bool defaultValue = false}) =>
      _prefs.getBool(key) ?? defaultValue;

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}
