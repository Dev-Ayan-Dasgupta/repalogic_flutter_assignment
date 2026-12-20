import 'dart:async';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';
import 'package:repalogic_flutter_assignment/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('queues a lead offline and syncs it after reconnecting', (
    tester,
  ) async {
    final connectivity = _FakeConnectivity();
    ConnectivityPlatform.instance = connectivity;
    await Hive.initFlutter();
    final leads = await Hive.openBox<dynamic>('integration_leads');
    final queue = await Hive.openBox<dynamic>('integration_queue');
    final settings = await Hive.openBox<dynamic>('integration_settings');
    final localStore = LeadLocalStore(leads: leads, queue: queue);
    final tokenStore = _MemoryTokenStore();
    late AuthCubit authCubit;
    final network = NetworkClient(
      tokenStore: tokenStore,
      onSessionExpired: () async => authCubit.sessionExpired(),
      mockApi: MockApiInterceptor(failRate: 0),
    );
    network.dio.interceptors.insert(0, _OfflineInterceptor(connectivity));
    authCubit = AuthCubit(
      AuthRepositoryImpl(
        remote: AuthRemoteDataSource(network.dio),
        local: AuthLocalDataSource(tokenStore: tokenStore),
      ),
    );
    final repository = LeadRepositoryImpl(
      remote: LeadRemoteDataSource(network.dio),
      local: LeadLocalDataSource(localStore),
    );

    await tester.pumpWidget(
      TyriosApp(
        authCubit: authCubit,
        leadRepository: repository,
        settingsStore: SettingsLocalStore(settings),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'rep1@tyrios.test',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Pass@123');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Leads'), findsOneWidget);

    connectivity.setOffline();
    await tester.pump();
    await tester.tap(find.text('New lead'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Offline Test Lead');
    await tester.enterText(fields.at(1), 'Integration Store');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.tap(find.text('Save lead'));
    await tester.pumpAndSettle();

    expect(queue.values, hasLength(1));
    expect(
      localStore.cachedLeads.map((lead) => lead['name']),
      contains('Offline Test Lead'),
    );

    await authCubit.logout();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'manager@tyrios.test',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Pass@123');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Leads'), findsOneWidget);
    expect(find.text('Offline Test Lead'), findsOneWidget);
    expect(queue.values, hasLength(1));

    connectivity.setOnline();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(queue.values, isEmpty);
    final refreshed = await repository.getLeads(
      actor: const LeadActor(email: 'rep1@tyrios.test', isManager: false),
      page: 1,
      forceRefresh: true,
    );
    expect(
      refreshed.items.map((lead) => lead.name),
      contains('Offline Test Lead'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await authCubit.close();
    await leads.close();
    await queue.close();
    await settings.close();
    await Hive.close();
    connectivity.dispose();
  });
}

class _FakeConnectivity extends ConnectivityPlatform {
  final _changes = StreamController<List<ConnectivityResult>>.broadcast();
  bool online = true;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      online ? [ConnectivityResult.wifi] : [ConnectivityResult.none];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => _changes.stream;

  void setOffline() {
    online = false;
    _changes.add([ConnectivityResult.none]);
  }

  void setOnline() {
    online = true;
    _changes.add([ConnectivityResult.wifi]);
  }

  void dispose() => _changes.close();
}

class _OfflineInterceptor extends Interceptor {
  _OfflineInterceptor(this.connectivity);
  final _FakeConnectivity connectivity;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!connectivity.online && !options.path.contains('/auth/')) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );
      return;
    }
    handler.next(options);
  }
}

class _MemoryTokenStore implements TokenStore {
  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;
  @override
  Future<String?> readRefreshToken() async => refresh;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    access = null;
    refresh = null;
  }
}
