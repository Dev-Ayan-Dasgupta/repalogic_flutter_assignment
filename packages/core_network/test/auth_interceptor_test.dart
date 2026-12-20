import 'dart:convert';
import 'dart:typed_data';

import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('concurrent 401 responses share one token refresh and retry', () async {
    final store = _MemoryTokenStore()
      ..accessToken = 'expired'
      ..refreshToken = 'refresh-old';
    final adapter = _RefreshAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = adapter;
    var expired = 0;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStore: store,
        onSessionExpired: () async {
          expired++;
        },
      ),
    );

    final responses = await Future.wait([
      dio.get<Map<String, dynamic>>('/leads'),
      dio.get<Map<String, dynamic>>('/leads'),
    ]);

    expect(
      responses.map((response) => response.data?['ok']),
      everyElement(true),
    );
    expect(adapter.refreshCalls, 1);
    expect(store.accessToken, 'fresh-access');
    expect(expired, 0);
  });

  test('a transient refresh failure is retried before giving up', () async {
    final store = _MemoryTokenStore()
      ..accessToken = 'expired'
      ..refreshToken = 'refresh-old';
    final adapter = _RefreshAdapter(refreshFailures: 1);
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStore: store,
        onSessionExpired: () async {},
      ),
    );

    final response = await dio.get<Map<String, dynamic>>('/leads');

    expect(response.data?['ok'], true);
    expect(adapter.refreshCalls, 2);
    expect(store.accessToken, 'fresh-access');
  });
}

class _MemoryTokenStore implements TokenStore {
  String? accessToken;
  String? refreshToken;
  @override
  Future<String?> readAccessToken() async => accessToken;
  @override
  Future<String?> readRefreshToken() async => refreshToken;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _RefreshAdapter implements HttpClientAdapter {
  _RefreshAdapter({this.refreshFailures = 0});

  int refreshFailures;
  var refreshCalls = 0;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/auth/refresh') {
      refreshCalls++;
      if (refreshFailures > 0) {
        refreshFailures--;
        return ResponseBody.fromString(
          jsonEncode({'message': 'temporary refresh failure'}),
          500,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return ResponseBody.fromString(
        jsonEncode({
          'accessToken': 'fresh-access',
          'refreshToken': 'refresh-new',
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    if (options.headers['Authorization'] != 'Bearer fresh-access') {
      return ResponseBody.fromString(
        jsonEncode({'message': 'expired'}),
        401,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
