import 'package:equatable/equatable.dart';

enum UserRole { rep, manager }

class AuthUser extends Equatable {
  const AuthUser({required this.email, required this.role});
  final String email;
  final UserRole role;

  @override
  List<Object?> get props => [email, role];
}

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
