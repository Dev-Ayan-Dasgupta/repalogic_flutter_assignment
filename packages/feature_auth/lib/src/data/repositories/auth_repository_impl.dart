import 'dart:convert';

import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/auth_models.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required Dio dio,
    required SecureTokenStore tokenStore,
    required LeadLocalStore localStore,
  }) : _dio = dio,
       _tokenStore = tokenStore,
       _localStore = localStore;

  final Dio _dio;
  final SecureTokenStore _tokenStore;
  final LeadLocalStore _localStore;

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _tokenStore.readAccessToken();
    return token == null ? null : _userFromToken(token);
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/token',
        data: {'email': email, 'password': password},
        options: Options(extra: const {'skipAuth': true}),
      );
      final access = response.data!['accessToken'] as String;
      await _tokenStore.saveTokens(
        accessToken: access,
        refreshToken: response.data!['refreshToken'] as String,
      );
      return _userFromToken(access);
    } on DioException catch (error) {
      throw mapDioFailure(error);
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStore.clearTokens();
    await _localStore.clear();
  }

  AuthUser _userFromToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3)
      throw const UnauthorizedFailure('Invalid session token');
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    ) as Map<String, dynamic>;
    final email = payload['sub'] as String?;
    final role = payload['role'] as String?;
    if (email == null || role == null)
      throw const UnauthorizedFailure(
        'Session token is missing identity claims',
      );
    return AuthUser(
      email: email,
      role: role == 'manager' ? UserRole.manager : UserRole.rep,
    );
  }
}
