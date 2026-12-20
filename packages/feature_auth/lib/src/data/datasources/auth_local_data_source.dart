import 'package:core_storage/core_storage.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource({
    required SecureTokenStore tokenStore,
    required Future<void> Function() clearCachedData,
  }) : _tokenStore = tokenStore,
       _clearCachedData = clearCachedData;

  final SecureTokenStore _tokenStore;
  final Future<void> Function() _clearCachedData;

  Future<String?> readAccessToken() => _tokenStore.readAccessToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => _tokenStore.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
  );

  Future<void> clearSession() async {
    await _tokenStore.clearTokens();
    await _clearCachedData();
  }
}
