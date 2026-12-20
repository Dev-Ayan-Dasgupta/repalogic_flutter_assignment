import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> _firstPageLeadIds() async {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
    ..interceptors.add(MockApiInterceptor(failRate: 0));
  final login = await dio.post<Map<String, dynamic>>(
    '/auth/token',
    data: {'email': 'manager@tyrios.test', 'password': 'Pass@123'},
  );
  final response = await dio.get<Map<String, dynamic>>(
    '/leads',
    queryParameters: {'page': 1, 'q': ''},
    options: Options(
      headers: {'Authorization': 'Bearer ${login.data!['accessToken']}'},
    ),
  );
  return (response.data!['items'] as List)
      .map((item) => (item as Map<String, dynamic>)['id'] as String)
      .toList(growable: false);
}

void main() {
  test('seeded demo lead IDs remain stable across backend restarts', () async {
    final firstRun = await _firstPageLeadIds();
    final restartedRun = await _firstPageLeadIds();

    expect(firstRun, restartedRun);
    expect(firstRun, hasLength(20));
    expect(firstRun, everyElement(startsWith('demo-lead-')));
  });
}
