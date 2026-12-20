import 'package:core_network/core_network.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource({
    required this.tokenStore,
    required this.clearCachedData,
  });

  final TokenStore tokenStore;
  final Future<void> Function() clearCachedData;

  Future<String?> readAccessToken() => tokenStore.readAccessToken();
  Future<String?> readRefreshToken() => tokenStore.readRefreshToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => tokenStore.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
  );

  Future<void> clearSession() async {
    await tokenStore.clearTokens();
    await clearCachedData();
  }
}
