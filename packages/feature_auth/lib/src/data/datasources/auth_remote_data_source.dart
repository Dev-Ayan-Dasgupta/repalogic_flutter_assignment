import 'package:dio/dio.dart';

import '../models/auth_token_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<AuthTokenModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/token',
      data: {'email': email, 'password': password},
      options: Options(extra: const {'skipAuth': true}),
    );
    return AuthTokenModel.fromJson(response.data!);
  }

  Future<AuthTokenModel> refresh({required String refreshToken}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
      options: Options(extra: const {'skipAuth': true}),
    );
    return AuthTokenModel.fromJson(response.data!);
  }
}
