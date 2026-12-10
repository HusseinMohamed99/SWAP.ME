import 'package:shared_preferences/shared_preferences.dart';

/// The single cache facade for the app.
///
/// Plain values go through SharedPreferences; there is no secure
/// storage package in this project yet (adding one needs the owner's
/// approval by name), so nothing sensitive may be stored here.
/// [init] runs at bootstrap so reads are synchronous afterwards.
/// Keys are constants from `AppConstants`, never literals at call
/// sites, and writes return `bool` so callers can roll back
/// optimistic updates when a save fails.
abstract final class CachingHelper {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? getString(String key) => _prefs.getString(key);

  static Future<bool> saveString(String key, String value) =>
      _prefs.setString(key, value);

  static bool? getBool(String key) => _prefs.getBool(key);

  static Future<bool> saveBool(String key, bool value) =>
      _prefs.setBool(key, value);

  static List<String> getStringList(String key) {
    try {
      return _prefs.getStringList(key) ?? const [];
    } catch (_) {
      // A value written by an older shape must never crash startup.
      return const [];
    }
  }

  static Future<bool> saveStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  static Future<bool> remove(String key) => _prefs.remove(key);
}
