import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _authTokenKey = 'motocar_auth_token';
const _legacyAuthTokenKey = 'motocar_auth_token';
const _secureStorage = FlutterSecureStorage();

Future<String?> readAuthToken() async {
  String? secureToken;
  try {
    secureToken = await _secureStorage.read(key: _authTokenKey);
  } catch (_) {
    // If platform secure storage is unavailable, start signed out safely.
  }
  await _clearLegacyToken();
  return secureToken;
}

Future<void> saveAuthToken(String token) async {
  await _secureStorage.write(key: _authTokenKey, value: token);
  await _clearLegacyToken();
}

Future<void> clearAuthToken() async {
  await _secureStorage.delete(key: _authTokenKey);
  await _clearLegacyToken();
  
}

Future<void> _clearLegacyToken() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_legacyAuthTokenKey);
  } catch (_) {
    // The legacy copy is never read back; cleanup is best effort.
  }
}
