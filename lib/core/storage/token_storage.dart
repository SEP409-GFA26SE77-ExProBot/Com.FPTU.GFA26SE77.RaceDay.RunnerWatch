import 'secure_storage.dart';

class TokenStorage {
  TokenStorage([SecureStorage? storage])
    : _storage = storage ?? const SecureStorage();

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  final SecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(_accessTokenKey);

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(_accessTokenKey, accessToken);
    await _storage.write(_refreshTokenKey, refreshToken);
  }

  Future<void> clear() async {
    await _storage.delete(_accessTokenKey);
    await _storage.delete(_refreshTokenKey);
  }
}
