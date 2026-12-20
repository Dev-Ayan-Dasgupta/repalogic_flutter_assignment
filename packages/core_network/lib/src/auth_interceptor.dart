import 'dart:async';

import 'package:dio/dio.dart';

import 'token_store.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStore tokenStore,
    required this.onSessionExpired,
  }) : _dio = dio,
       _tokenStore = tokenStore;

  final Dio _dio;
  final TokenStore _tokenStore;
  final Future<void> Function() onSessionExpired;
  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await _tokenStore.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra['skipAuth'] == true ||
        request.extra['retried'] == true) {
      handler.next(err);
      return;
    }

    String? token;
    try {
      token = await _refreshAccessToken();
      if (token == null) throw StateError('Refresh failed');
    } catch (_) {
      await _tokenStore.clearTokens();
      await onSessionExpired();
      handler.next(err);
      return;
    }

    try {
      final response = await _dio.fetch<dynamic>(
        request
          ..headers['Authorization'] = 'Bearer $token'
          ..extra['retried'] = true,
      );
      handler.resolve(response);
    } catch (retryError) {
      handler.next(retryError is DioException ? retryError : err);
    }
  }

  Future<String?> _refreshAccessToken() async {
    final pending = _refreshCompleter;
    if (pending != null) return pending.future;

    final completer = Completer<String?>();
    _refreshCompleter = completer;
    try {
      final refreshToken = await _tokenStore.readRefreshToken();
      if (refreshToken == null) throw StateError('No refresh token');
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(extra: const {'skipAuth': true}),
      );
      final accessToken = response.data!['accessToken'] as String;
      final newRefreshToken = response.data!['refreshToken'] as String;
      await _tokenStore.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
      completer.complete(accessToken);
      return accessToken;
    } catch (_) {
      completer.complete(null);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }
}
