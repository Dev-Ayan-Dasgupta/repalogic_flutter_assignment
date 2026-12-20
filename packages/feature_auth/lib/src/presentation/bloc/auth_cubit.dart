import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth_config.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/restore_session_use_case.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(AuthRepository repository)
    : _login = LoginUseCase(repository),
      _restore = RestoreSessionUseCase(repository),
      _logout = LogoutUseCase(repository),
      super(const AuthChecking());
  final LoginUseCase _login;
  final RestoreSessionUseCase _restore;
  final LogoutUseCase _logout;
  Future<void> restore() async {
    try {
      final user = await _restore().timeout(
        AuthConfig.sessionRestoreTimeout,
        onTimeout: () => null,
      );
      emit(user == null ? const AuthSignedOut() : AuthSignedIn(user));
    } catch (_) {
      emit(const AuthSignedOut());
    }
  }

  Future<void> login(String email, String password) async {
    emit(const AuthChecking());
    try {
      emit(AuthSignedIn(await _login(email.trim(), password)));
    } catch (_) {
      emit(const AuthSignedOut(error: 'loginError'));
    }
  }

  Future<void> logout() async {
    await _logout();
    emit(const AuthSignedOut());
  }

  void sessionExpired() => emit(const AuthSignedOut(error: 'sessionExpired'));
}
