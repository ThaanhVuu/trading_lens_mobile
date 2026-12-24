import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';

class TokenStore {
  TokenStore(this._kv);

  static const _accessKey = 'auth_access_token';
  static const _refreshKey = 'auth_refresh_token';

  static const _profileKey = 'auth_user_profile';

  final SecureKvStore _kv;

  String? _cachedAccess;
  String? _cachedRefresh;

  Future<String?> readAccessToken() async =>
      _cachedAccess ??= await _kv.read(_accessKey);

  Future<String?> readRefreshToken() async =>
      _cachedRefresh ??= await _kv.read(_refreshKey);

  /// Hồ sơ lần gần nhất, để mở app lúc mất mạng vẫn còn đăng nhập.
  Future<String?> readProfile() => _kv.read(_profileKey);

  Future<void> saveProfile(String json) => _kv.write(_profileKey, json);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _cachedAccess = accessToken;
    _cachedRefresh = refreshToken;
    await _kv.write(_accessKey, accessToken);
    await _kv.write(_refreshKey, refreshToken);
  }

  Future<void> clear() async {
    _cachedAccess = null;
    _cachedRefresh = null;
    await _kv.delete(_accessKey);
    await _kv.delete(_refreshKey);
    await _kv.delete(_profileKey);
  }
}
