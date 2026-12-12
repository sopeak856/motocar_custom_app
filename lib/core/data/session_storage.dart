import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _authTokenKey = 'motocar_auth_token';
const _accountModeKey = 'motocar_account_mode';
const _secureStorage = FlutterSecureStorage();

Future<String?> readAuthToken() async {
  try {
    final secureToken = await _secureStorage.read(key: _authTokenKey);
    if (secureToken != null && secureToken.trim().isNotEmpty) {
      await _savePrefsToken(secureToken);
      return secureToken;
    }
  } catch (_) {
    // Fall back to SharedPreferences when secure storage is unavailable.
  }
  try {
    final preferences = await SharedPreferences.getInstance();
    final prefsToken = preferences.getString(_authTokenKey);
    if (prefsToken != null && prefsToken.trim().isNotEmpty) {
      return prefsToken;
    }
  } catch (_) {
    // If local preferences are unavailable, start signed out safely.
  }
  return null;
}

Future<void> saveAuthToken(String token) async {
  await _savePrefsToken(token);
  try {
    await _secureStorage.write(key: _authTokenKey, value: token);
  } catch (_) {
    // SharedPreferences keeps the session saved if secure storage fails.
  }
}

Future<void> clearAuthToken() async {
  try {
    await _secureStorage.delete(key: _authTokenKey);
  } catch (_) {
    // Best-effort secure storage cleanup.
  }
  try {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_authTokenKey);
    await preferences.remove(_accountModeKey);
  } catch (_) {
    // Best-effort cleanup.
  }
}

Future<String?> readAccountMode() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    final mode = preferences.getString(_accountModeKey);
    if (mode != null && mode.trim().isNotEmpty) return mode;
  } catch (_) {
    // Ignore storage read errors.
  }
  return null;
}

Future<void> saveAccountMode(String mode) async {
  try {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_accountModeKey, mode);
  } catch (_) {
    // Ignore storage write errors.
  }
}

Future<void> _savePrefsToken(String token) async {
  try {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_authTokenKey, token);
  } catch (_) {
    // Ignore when SharedPreferences is unavailable.
  }
}
