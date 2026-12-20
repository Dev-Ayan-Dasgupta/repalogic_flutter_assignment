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
    final token = await local.readAccessToken();
    return token == null ? null : _userFromToken(token);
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

  AuthUser _userFromToken(String token) {
    try {
      return AuthTokenModel(accessToken: token, refreshToken: '').toEntity();
    } on FormatException {
      throw const UnauthorizedFailure('Invalid session token');
    }
  }
}
