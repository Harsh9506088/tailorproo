import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The signed-in person's tokens and ids. The tokens live in the phone's
/// encrypted keystore; the ids and role, which grant nothing on their own,
/// stay in plain preferences.
class SessionManager {
  SessionManager._();

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';
  static const _shopIdKey = 'shop_id';
  static const _userRoleKey = 'user_role';

  static const _secure = FlutterSecureStorage();

  // Read once, then served from memory: every request needs it.
  static String? _accessToken;
  static bool _loaded = false;

  static Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required int userId,
    required int shopId,
    required String role,
  }) async {
    await _secure.write(key: _accessTokenKey, value: accessToken);
    await _secure.write(key: _refreshTokenKey, value: refreshToken);
    _accessToken = accessToken;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
    await prefs.setInt(_shopIdKey, shopId);
    await prefs.setString(_userRoleKey, role);
  }

  /// Swaps in a renewed pair of tokens, keeping the ids and role.
  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _secure.write(key: _accessTokenKey, value: accessToken);
    await _secure.write(key: _refreshTokenKey, value: refreshToken);
    _accessToken = accessToken;
    _loaded = true;
  }

  static Future<String?> getRefreshToken() async {
    await getAccessToken(); // moves tokens from an older version first
    return _secure.read(key: _refreshTokenKey);
  }

  static Future<String?> getAccessToken() async {
    if (_loaded) return _accessToken;
    _accessToken = await _secure.read(key: _accessTokenKey);
    if (_accessToken == null) _accessToken = await _moveOldTokens();
    _loaded = true;
    return _accessToken;
  }

  /// Returns true if a session (access token) exists on the phone.
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// The signed-in person's role, such as OWNER; null if not saved.
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  static Future<void> clearSession() async {
    _accessToken = null;
    _loaded = true;
    await _secure.delete(key: _accessTokenKey);
    await _secure.delete(key: _refreshTokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_shopIdKey);
    await prefs.remove(_userRoleKey);
  }

  /// Earlier versions kept the tokens in plain preferences. Move them into
  /// the keystore so people who update stay signed in.
  static Future<String?> _moveOldTokens() async {
    final prefs = await SharedPreferences.getInstance();
    final access = prefs.getString(_accessTokenKey);
    if (access == null || access.isEmpty) return null;
    await _secure.write(key: _accessTokenKey, value: access);
    final refresh = prefs.getString(_refreshTokenKey);
    if (refresh != null) await _secure.write(key: _refreshTokenKey, value: refresh);
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    return access;
  }
}
