import 'package:core_network/core_network.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStore implements TokenStore {
  SecureTokenStore({this.storage = const FlutterSecureStorage()});

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  final FlutterSecureStorage storage;

  @override
  Future<String?> readAccessToken() => storage.read(key: _accessKey);

  @override
  Future<String?> readRefreshToken() => storage.read(key: _refreshKey);

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await storage.write(key: _accessKey, value: accessToken);
    await storage.write(key: _refreshKey, value: refreshToken);
  }

  @override
  Future<void> clearTokens() async {
    await storage.delete(key: _accessKey);
    await storage.delete(key: _refreshKey);
  }
}
