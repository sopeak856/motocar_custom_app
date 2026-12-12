import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _authTokenKey = 'motocar_auth_token';
const _accountModeKey = 'motocar_account_mode';
const _secureStorage = FlutterSecureStorage();
const _storageTimeout = Duration(seconds: 2);

Future<String?> readAuthToken() async {
  try {
    final preferences = await SharedPreferences.getInstance().timeout(
      _storageTimeout,
    );
    final prefsToken = preferences.getString(_authTokenKey);
    if (prefsToken != null && prefsToken.trim().isNotEmpty) {
      return prefsToken;
    }
  } catch (_) {
    // Fall back to secure storage if SharedPreferences is unavailable.
  }
  try {
    final secureToken = await _secureStorage
        .read(key: _authTokenKey)
        .timeout(_storageTimeout);
    if (secureToken != null && secureToken.trim().isNotEmpty) {
      await _savePrefsToken(secureToken);
      return secureToken;
    }
  } catch (_) {
    // If platform secure storage hangs or is unavailable, continue safely.
  }
  return null;
}

Future<void> saveAuthToken(String token) async {
  await _savePrefsToken(token);
  try {
    await _secureStorage
        .write(key: _authTokenKey, value: token)
        .timeout(_storageTimeout);
  } catch (_) {
    // SharedPreferences keeps the session saved if secure storage fails.
  }
}

Future<void> clearAuthToken() async {
  try {
    await _secureStorage.delete(key: _authTokenKey).timeout(_storageTimeout);
  } catch (_) {
    // Best-effort secure storage cleanup.
  }
  try {
    final preferences = await SharedPreferences.getInstance().timeout(
      _storageTimeout,
    );
    await preferences.remove(_authTokenKey);
    await preferences.remove(_accountModeKey);
  } catch (_) {
    // Best-effort cleanup.
  }
}

Future<String?> readAccountMode() async {
  try {
    final preferences = await SharedPreferences.getInstance().timeout(
      _storageTimeout,
    );
    final mode = preferences.getString(_accountModeKey);
    if (mode != null && mode.trim().isNotEmpty) return mode;
  } catch (_) {
    // Ignore storage read errors.
  }
  return null;
}

Future<void> saveAccountMode(String mode) async {
  try {
    final preferences = await SharedPreferences.getInstance().timeout(
      _storageTimeout,
    );
    await preferences.setString(_accountModeKey, mode);
  } catch (_) {
    // Ignore storage write errors.
  }
}

Future<void> _savePrefsToken(String token) async {
  try {
    final preferences = await SharedPreferences.getInstance().timeout(
      _storageTimeout,
    );
    await preferences.setString(_authTokenKey, token);
  } catch (_) {
    // Ignore when SharedPreferences is unavailable.
  }
}
