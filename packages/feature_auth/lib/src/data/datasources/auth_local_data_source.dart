import 'package:core_network/core_network.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource({required this.tokenStore});

  final TokenStore tokenStore;

  Future<String?> readAccessToken() => tokenStore.readAccessToken();
  Future<String?> readRefreshToken() => tokenStore.readRefreshToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => tokenStore.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
  );

  // Keep cached leads and queued edits across sign-out so offline work is not
  // lost when switching accounts. The repository filters cached leads by actor.
  Future<void> clearSession() => tokenStore.clearTokens();
}
