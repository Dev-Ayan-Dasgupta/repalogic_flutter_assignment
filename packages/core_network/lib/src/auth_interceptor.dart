import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import 'api_constants.dart';
import 'token_store.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStore,
    required this.onSessionExpired,
  });

  final Dio dio;
  final TokenStore tokenStore;
  final Future<void> Function() onSessionExpired;
  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await tokenStore.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        _demoLog('Authenticated request has no saved access token.');
      }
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
      _demoLog('Access token rejected; requesting a refresh token.');
      token = await _refreshAccessToken();
      if (token == null) throw StateError('Refresh failed');
    } catch (_) {
      _demoLog('Token refresh failed; clearing the session.');
      await tokenStore.clearTokens();
      await onSessionExpired();
      handler.next(err);
      return;
    }

    try {
      final response = await dio.fetch<dynamic>(
        request
          ..headers['Authorization'] = 'Bearer $token'
          ..extra['retried'] = true,
      );
      handler.resolve(response);
    } catch (retryError) {
      _demoLog(
        'Request retry after token refresh failed with HTTP '
        '${retryError is DioException ? retryError.response?.statusCode : 'unknown'}.',
      );
      handler.next(retryError is DioException ? retryError : err);
    }
  }

  Future<String?> _refreshAccessToken() async {
    final pending = _refreshCompleter;
    if (pending != null) return pending.future;

    final completer = Completer<String?>();
    _refreshCompleter = completer;
    try {
      final refreshToken = await tokenStore.readRefreshToken();
      if (refreshToken == null) throw StateError('No refresh token');
      for (var attempt = 0; ; attempt++) {
        try {
          final response = await dio.post<Map<String, dynamic>>(
            '/auth/refresh',
            data: {'refreshToken': refreshToken},
            options: Options(extra: const {'skipAuth': true}),
          );
          final accessToken = response.data!['accessToken'] as String;
          final newRefreshToken = response.data!['refreshToken'] as String;
          await tokenStore.saveTokens(
            accessToken: accessToken,
            refreshToken: newRefreshToken,
          );
          _demoLog('Token refresh succeeded; retrying the original request.');
          completer.complete(accessToken);
          return accessToken;
        } on DioException catch (error) {
          final isTransient =
              error.response == null ||
              (error.response?.statusCode ?? 0) >= 500;
          if (!isTransient || attempt >= ApiConstants.transientRequestRetries) {
            rethrow;
          }
          _demoLog(
            'Token refresh hit a transient error; retrying '
            '(${attempt + 1}/${ApiConstants.transientRequestRetries}).',
          );
          await Future<void>.delayed(
            Duration(milliseconds: 150 * (attempt + 1)),
          );
        }
      }
    } catch (_) {
      completer.complete(null);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  void _demoLog(String message) {
    assert(() {
      developer.log(message, name: 'TYRIOS.auth');
      return true;
    }());
  }
}
