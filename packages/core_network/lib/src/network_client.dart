import 'package:dio/dio.dart';

import 'api_constants.dart';
import 'auth_interceptor.dart';
import 'mock_api_interceptor.dart';
import 'token_store.dart';

class NetworkClient {
  NetworkClient({
    required TokenStore tokenStore,
    required Future<void> Function() onSessionExpired,
    String baseUrl = 'https://mock.tyrios.test',
    MockApiInterceptor? mockApi,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: ApiConstants.requestTimeout,
         ),
       ) {
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStore: tokenStore,
        onSessionExpired: onSessionExpired,
      ),
    );
    dio.interceptors.add(mockApi ?? MockApiInterceptor());
  }

  final Dio dio;
}
