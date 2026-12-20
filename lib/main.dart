import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';

import 'app.dart';
import 'core/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseCrashlytics? crashlytics;
  try {
    await Firebase.initializeApp();
    crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(true);
  } on FirebaseException {
    // Firebase platform configuration is supplied by the consuming environment.
  }

  if (crashlytics != null) {
    final reporter = crashlytics;
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(
        reporter.recordError(
          Exception('Unhandled Flutter framework error'),
          details.stack,
          fatal: true,
        ),
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        reporter.recordError(
          Exception('Unhandled asynchronous error'),
          stack,
          fatal: true,
        ),
      );
      return true;
    };
  }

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
