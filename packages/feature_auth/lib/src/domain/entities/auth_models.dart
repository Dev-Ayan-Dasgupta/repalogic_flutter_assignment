import 'package:equatable/equatable.dart';

enum UserRole { rep, manager }

class AuthUser extends Equatable {
  const AuthUser({required this.email, required this.role});
  final String email;
  final UserRole role;

  @override
  List<Object?> get props => [email, role];
}
