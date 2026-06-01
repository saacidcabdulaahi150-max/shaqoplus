import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService extends GetxService {
  late SharedPreferences _prefs;

  Future<LocalStorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Future<void> clear() async {
    await _prefs.clear();
  }

  String? get userId => getString('user_id');

  Future<void> setUserId(String userId) async {
    await setString('user_id', userId);
  }

  bool get hasSeenOnboarding {
    return getBool('onboarding_seen') ?? false;
  }

  Future<void> setOnboardingSeen() async {
    await setBool('onboarding_seen', true);
  }

  // ─── User Data Methods ───────────────────────────────────────────
  static const String _userKey = 'user_data';

  Future<Map<String, dynamic>?> getUserData() async {
    final jsonString = getString(_userKey);
    if (jsonString == null) return null;
    try {
      return Map<String, dynamic>.from(json.decode(jsonString) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserData(dynamic user) async {
    final map = user is Map ? user : user.toJson();
    await setString(_userKey, json.encode(map));
  }

  Future<void> clearUserData() async {
    await remove(_userKey);
  }
}