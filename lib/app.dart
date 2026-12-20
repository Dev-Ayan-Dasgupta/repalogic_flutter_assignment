import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:design_system/design_system.dart';
import 'package:core_localization/core_localization.dart';

import 'core/router/app_router.dart';
import 'core/app_config.dart';

class TyriosApp extends StatefulWidget {
  const TyriosApp({
    super.key,
    required this.authCubit,
    required this.leadRepository,
  });
  final AuthCubit authCubit;
  final LeadRepository leadRepository;

  @override
  State<TyriosApp> createState() => _TyriosAppState();
}

class _TyriosAppState extends State<TyriosApp> {
  late final GoRouter _router = AppRouter.create(
    authCubit: widget.authCubit,
    leadRepository: widget.leadRepository,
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
      routerConfig: _router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}
