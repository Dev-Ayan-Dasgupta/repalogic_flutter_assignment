import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_models.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthChecking extends AuthState {
  const AuthChecking();
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.error});
  final String? error;
  @override
  List<Object?> get props => [error];
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);
  final AuthUser user;
  @override
  List<Object?> get props => [user];
}
