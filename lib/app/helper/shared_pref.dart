import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesManager {
  SharedPreferences? sharedPreferences;

  static const String keyAccessToken = 'accessToken';
  static const String keyUserData = 'user_data';
  static const String keyRole = 'user_role';
  static const String keyFcmToken = 'fcm_token';

  /// Random id of this install. The server keeps one push token per id.
  String deviceId() {
    final saved = getString('device_id') ?? '';
    if (saved.isNotEmpty) return saved;
    final random = Random.secure();
    final id = List.generate(
            16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'))
        .join();
    putString('device_id', id);
    return id;
  }

  static const String _tokenKey = 'token';

  final FlutterSecureStorage _secureStorage;

  /// The login token lives in Keychain / Keystore. It is kept in memory too,
  /// so `getString('token')` can stay synchronous.
  String? _token;

  SharedPreferencesManager({
    required this.sharedPreferences,
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  /// Must finish before the first `getString('token')`.
  Future<void> loadToken() async {
    // Older versions saved the password as plain text.
    await sharedPreferences?.remove('saved_password');

    final oldToken = sharedPreferences?.getString(_tokenKey) ?? '';
    if (oldToken.isNotEmpty) {
      // Saved by an older version, or secure storage did not work last time.
      _token = oldToken;
      await _saveToken(oldToken);
      return;
    }

    try {
      _token = await _secureStorage.read(key: _tokenKey);
      // iOS keeps the Keychain after an uninstall; the uid is gone then.
      final uid = sharedPreferences?.getString('uid') ?? '';
      if ((_token ?? '').isNotEmpty && uid.isEmpty) {
        _token = null;
        await _secureStorage.delete(key: _tokenKey);
      }
    } catch (e) {
      debugPrint('Secure storage read failed: ${e.runtimeType}');
    }
  }

  /// The plain copy is only removed once the secure copy reads back.
  Future<bool> _saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
      if (await _secureStorage.read(key: _tokenKey) == token) {
        // Logged out, or another login, while this was being written.
        if (_token != token) return true;
        await sharedPreferences?.remove(_tokenKey);
        return true;
      }
    } catch (e) {
      debugPrint('Secure storage write failed: ${e.runtimeType}');
    }
    // Device without working secure storage: stay logged in the old way.
    if (_token != token) return false;
    return await sharedPreferences?.setString(_tokenKey, token) ?? false;
  }

  Future<bool> _clearToken() async {
    _token = null;
    final removed = await sharedPreferences?.remove(_tokenKey) ?? true;
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (e) {
      debugPrint('Secure storage delete failed: ${e.runtimeType}');
    }
    return removed;
  }

  Future<bool>? putBool(String key, bool value) =>
      sharedPreferences?.setBool(key, value);

  bool getBool(String key) => sharedPreferences?.getBool(key) ?? false;

  Future<bool>? putDouble(String key, double value) =>
      sharedPreferences?.setDouble(key, value);

  double? getDouble(String key) => sharedPreferences?.getDouble(key);

  Future<bool>? putInt(String key, int value) =>
      sharedPreferences?.setInt(key, value);

  int? getInt(String key) => sharedPreferences?.getInt(key);

  Future<bool>? putString(String key, String value) {
    if (key == _tokenKey) {
      _token = value;
      return _saveToken(value);
    }
    return sharedPreferences?.setString(key, value);
  }

  String? getString(String key) =>
      key == _tokenKey ? _token : sharedPreferences?.getString(key);

  /// Owner session: token + uid must both be present before home APIs run.
  bool hasOwnerSession() {
    final token = getString('token') ?? '';
    final uid = getString('uid') ?? '';
    return token.isNotEmpty && uid.isNotEmpty;
  }

  Future<bool>? putStringList(String key, List<String> value) =>
      sharedPreferences?.setStringList(key, value);

  Future<bool>? putCartString(String key, var value) =>
      sharedPreferences?.setStringList(key, value);

  List<String>? getStringList(String key) =>
      sharedPreferences?.getStringList(key);

  bool? isKeyExists(String key) =>
      key == _tokenKey ? _token != null : sharedPreferences?.containsKey(key);

  Future<bool>? clearKey(String key) =>
      key == _tokenKey ? _clearToken() : sharedPreferences?.remove(key);

  Future<bool>? clearAll() async {
    await _clearToken();
    return await sharedPreferences?.clear() ?? true;
  }
}
