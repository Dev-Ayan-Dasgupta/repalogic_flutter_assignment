import 'package:flutter/material.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';

import 'app.dart';
import 'core/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStore = await StorageBootstrap.initialize();
  final settingsStore = await SettingsLocalStore.initialize();
  final tokenStore = SecureTokenStore();
  late final AuthCubit authCubit;
  final network = NetworkClient(
    tokenStore: tokenStore,
    baseUrl: AppConfig.current.apiBaseUrl,
    onSessionExpired: () async => authCubit.sessionExpired(),
  );
  final authRepository = AuthRepositoryImpl(
    remote: AuthRemoteDataSource(network.dio),
    local: AuthLocalDataSource(
      tokenStore: tokenStore,
      clearCachedData: localStore.clear,
    ),
  );
  final leadRepository = LeadRepositoryImpl(
    remote: LeadRemoteDataSource(network.dio),
    local: LeadLocalDataSource(localStore),
  );
  authCubit = AuthCubit(authRepository)..restore();
  runApp(
    TyriosApp(
      authCubit: authCubit,
      leadRepository: leadRepository,
      settingsStore: settingsStore,
    ),
  );
}
