import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHelper {
  static const TOKEN = "TOKEN";
  static const CHANGE_THEME_MODE = "CHANGE_THEME_MODE";
  static const USER_DETAILS = "user_details";

  Future<SharedPreferences> _getPreferences() async {
    return await SharedPreferences.getInstance();
  }

  Future<void> saveInt(String key, int value) async {
    final prefs = await _getPreferences();
    await prefs.setInt(key, value);
  }

  Future<void> saveBool(String key, bool value) async {
    final prefs = await _getPreferences();
    await prefs.setBool(key, value);
  }

  Future<void> saveDouble(String key, double value) async {
    final prefs = await _getPreferences();
    await prefs.setDouble(key, value);
  }

  Future<void> saveString(String key, String value) async {
    final prefs = await _getPreferences();
    await prefs.setString(key, value);
  }

  Future<void> saveStringList(String key, List<String> value) async {
    final prefs = await _getPreferences();
    await prefs.setStringList(key, value);
  }

  Future<int?> getInt(String key) async {
    final prefs = await _getPreferences();
    return prefs.getInt(key);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await _getPreferences();
    return prefs.getBool(key);
  }

  Future<double?> getDouble(String key) async {
    final prefs = await _getPreferences();
    return prefs.getDouble(key);
  }

  Future<String?> getString(String key) async {
    final prefs = await _getPreferences();
    return prefs.getString(key);
  }

  Future<List<String>?> getStringList(String key) async {
    final prefs = await _getPreferences();
    return prefs.getStringList(key);
  }

  Future<void> remove(String key) async {
    final prefs = await _getPreferences();
    await prefs.remove(key);
  }

  Future<void> clear() async {
    final prefs = await _getPreferences();
    await prefs.clear();
  }

  Future<void> saveLightStatus(String key,String  value) async {
    final prefs = await _getPreferences();
    await prefs.setString(key, value);
  }

  Future<String?> getLightStatus(String key) async {
    final prefs = await _getPreferences();
    return prefs.getString(key);
  }
}
