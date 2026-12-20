import 'dart:developer' as developer;

import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/auth_models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_token_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this.remote, required this.local});

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  @override
  Future<AuthUser?> restoreSession() async {
    final accessToken = await local.readAccessToken();
    if (accessToken == null) return null;
    final storedTokens = AuthTokenModel(
      accessToken: accessToken,
      refreshToken: await local.readRefreshToken() ?? '',
    );
    try {
      if (!storedTokens.isAccessTokenExpired()) return storedTokens.toEntity();
      _demoLog(
        'Saved access token expired; refreshing session during restore.',
      );
      if (storedTokens.refreshToken.isEmpty) {
        await local.clearSession();
        return null;
      }
      final tokens = await _refreshSession(storedTokens.refreshToken);
      await local.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      _demoLog('Session restore refresh succeeded.');
      return tokens.toEntity();
    } on DioException {
      _demoLog('Session restore refresh failed; clearing saved session.');
      await local.clearSession();
      return null;
    } on FormatException {
      await local.clearSession();
      return null;
    }
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    try {
      final tokens = await remote.login(email: email, password: password);
      await local.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens.toEntity();
    } on DioException catch (error) {
      throw mapDioFailure(error);
    }
  }

  @override
  Future<void> logout() => local.clearSession();

  Future<AuthTokenModel> _refreshSession(String refreshToken) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await remote.refresh(refreshToken: refreshToken);
      } on DioException catch (error) {
        final isTransient =
            error.response == null || (error.response?.statusCode ?? 0) >= 500;
        if (!isTransient || attempt >= ApiConstants.transientRequestRetries) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 150 * (attempt + 1)));
      }
    }
  }

  void _demoLog(String message) {
    assert(() {
      developer.log(message, name: 'TYRIOS.auth');
      return true;
    }());
  }
}
