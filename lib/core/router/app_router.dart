import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:core_storage/core_storage.dart';

import '../../features/settings/settings_screen.dart';

class AppRouter {
  static GoRouter create({
    required AuthCubit authCubit,
    required LeadRepository leadRepository,
    required ValueChanged<ThemeMode> onThemeModeChanged,
    required ValueChanged<Locale> onLocaleChanged,
    required Locale Function() getLocale,
    required ThemeMode Function() getThemeMode,
    required SettingsLocalStore settingsStore,
  }) {
    final refresh = _RouterRefresh(authCubit);
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: refresh,
      redirect: (context, state) {
        final auth = authCubit.state;
        final atLogin = state.matchedLocation == '/login';
        if (auth is AuthChecking) return null;
        if (auth is AuthSignedOut && !atLogin) return '/login';
        if (auth is AuthSignedIn && atLogin) return '/leads';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/leads',
          builder: (context, state) {
            final auth = authCubit.state;
            if (auth is! AuthSignedIn) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return LeadListScreen(
              actor: LeadActor(
                email: auth.user.email,
                isManager: auth.user.role == UserRole.manager,
              ),
              repository: leadRepository,
              onLogout: () => authCubit.logout(),
            );
          },
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) {
            final auth = authCubit.state;
            if (auth is! AuthSignedIn) return const SizedBox.shrink();
            return SettingsScreen(
              email: auth.user.email,
              role: auth.user.role.name,
              onLogout: () => authCubit.logout(),
              locale: getLocale(),
              themeMode: getThemeMode(),
              onThemeModeChanged: onThemeModeChanged,
              onLocaleChanged: onLocaleChanged,
              settingsStore: settingsStore,
            );
          },
        ),
        GoRoute(
          path: '/leads/new',
          builder: (context, state) {
            final auth = authCubit.state;
            if (auth is! AuthSignedIn) {
              return const SizedBox.shrink();
            }
            return LeadFormScreen(
              actor: LeadActor(
                email: auth.user.email,
                isManager: auth.user.role == UserRole.manager,
              ),
              repository: leadRepository,
            );
          },
        ),
        GoRoute(
          path: '/leads/:id',
          builder: (context, state) {
            final auth = authCubit.state;
            final lead = state.extra as Lead?;
            if (auth is! AuthSignedIn || lead == null) {
              return const SizedBox.shrink();
            }
            return LeadFormScreen(
              actor: LeadActor(
                email: auth.user.email,
                isManager: auth.user.role == UserRole.manager,
              ),
              repository: leadRepository,
              lead: lead,
            );
          },
        ),
      ],
    );
  }
}

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(AuthCubit cubit) {
    _subscription = cubit.stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AuthState> _subscription;
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
