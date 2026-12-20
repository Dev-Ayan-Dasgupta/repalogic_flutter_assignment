import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:design_system/design_system.dart';
import 'package:core_localization/core_localization.dart';
import 'package:core_storage/core_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'core/router/app_router.dart';
import 'core/app_config.dart';

class TyriosApp extends StatefulWidget {
  const TyriosApp({
    super.key,
    required this.authCubit,
    required this.leadRepository,
    required this.settingsStore,
  });
  final AuthCubit authCubit;
  final LeadRepository leadRepository;
  final SettingsLocalStore settingsStore;

  @override
  State<TyriosApp> createState() => _TyriosAppState();
}

class _TyriosAppState extends State<TyriosApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final theme = widget.settingsStore.readString('themeMode');
    final language = widget.settingsStore.readString('locale');
    if (!mounted) return;
    setState(() {
      _themeMode = theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
      _locale = Locale(language ?? 'en');
    });
  }

  late final GoRouter _router = AppRouter.create(
    authCubit: widget.authCubit,
    leadRepository: widget.leadRepository,
    onThemeModeChanged: (mode) {
      setState(() => _themeMode = mode);
      widget.settingsStore.write('themeMode', mode.name);
    },
    onLocaleChanged: (locale) {
      setState(() => _locale = locale);
      widget.settingsStore.write('locale', locale.languageCode);
    },
    getLocale: () => _locale,
    getThemeMode: () => _themeMode,
    settingsStore: widget.settingsStore,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: widget.authCubit,
    child: MaterialApp.router(
      title: AppConfig.current.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      locale: _locale,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          _ConnectivityStatusShell(child: child ?? const SizedBox.shrink()),
    ),
  );
}

class _ConnectivityStatusShell extends StatefulWidget {
  const _ConnectivityStatusShell({required this.child});
  final Widget child;

  @override
  State<_ConnectivityStatusShell> createState() =>
      _ConnectivityStatusShellState();
}

class _ConnectivityStatusShellState extends State<_ConnectivityStatusShell> {
  final _connectivity = Connectivity();
  bool? _isOnline;
  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _connectivity.onConnectivityChanged.listen(_setStatus);
    _readCurrentStatus();
  }

  Future<void> _readCurrentStatus() async {
    final results = await _connectivity.checkConnectivity();
    if (mounted) _setStatus(results);
  }

  void _setStatus(List<ConnectivityResult> results) {
    final online = results.any((result) => result != ConnectivityResult.none);
    if (_isOnline != online) setState(() => _isOnline = online);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SafeArea(
        bottom: false,
        child: SizedBox(
          width: double.infinity,
          height: 28,
          child: ColoredBox(
            color: _isOnline == true
                ? const Color(0xFF2E7D32)
                : const Color(0xFF616161),
            child: Center(
              child: Text(
                _isOnline == true ? 'ONLINE' : 'OFFLINE',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
      ),
      Expanded(child: widget.child),
    ],
  );
}
