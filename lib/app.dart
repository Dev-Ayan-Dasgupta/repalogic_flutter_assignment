import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:design_system/design_system.dart';
import 'package:core_localization/core_localization.dart';
import 'package:core_storage/core_storage.dart';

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
      routerConfig: _router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}
