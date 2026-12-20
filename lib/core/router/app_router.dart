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
        // Custom scheme links place "leads" in the URI host: tyrios://leads/{id}.
        if (state.uri.scheme == 'tyrios' && state.uri.host == 'leads') {
          final id = state.uri.pathSegments.isEmpty
              ? ''
              : state.uri.pathSegments.first;
          if (id.isNotEmpty) return '/leads/${Uri.encodeComponent(id)}';
        }
        final auth = authCubit.state;
        final atLogin = state.matchedLocation == '/login';
        if (auth is AuthChecking) return null;
        if (auth is AuthSignedOut && !atLogin) {
          return Uri(
            path: '/login',
            queryParameters: {'from': state.uri.path},
          ).toString();
        }
        if (auth is AuthSignedIn && atLogin) {
          final from = state.uri.queryParameters['from'];
          return from != null && from.startsWith('/leads/') ? from : '/leads';
        }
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
            if (auth is! AuthSignedIn) {
              return const SizedBox.shrink();
            }
            final actor = LeadActor(
              email: auth.user.email,
              isManager: auth.user.role == UserRole.manager,
            );
            return _LeadLinkScreen(
              id: state.pathParameters['id']!,
              actor: actor,
              repository: leadRepository,
            );
          },
        ),
      ],
    );
  }
}

class _LeadLinkScreen extends StatelessWidget {
  const _LeadLinkScreen({
    required this.id,
    required this.actor,
    required this.repository,
  });
  final String id;
  final LeadActor actor;
  final LeadRepository repository;

  Future<Lead?> _load() async {
    for (var page = 1; page <= 100; page++) {
      final result = await repository.getLeads(
        actor: actor,
        page: page,
        forceRefresh: true,
      );
      for (final lead in result.items) {
        if (lead.id == id) return lead;
      }
      if (!result.hasMore || result.isOffline) break;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Lead?>(
    future: _load(),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final lead = snapshot.data;
      if (lead == null) {
        return const Scaffold(body: Center(child: Text('Lead not found')));
      }
      return LeadFormScreen(actor: actor, repository: repository, lead: lead);
    },
  );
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
