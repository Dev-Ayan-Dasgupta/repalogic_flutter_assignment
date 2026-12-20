import '../entities/auth_models.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> restoreSession();
  Future<AuthUser> login(String email, String password);
  Future<void> logout();
}
