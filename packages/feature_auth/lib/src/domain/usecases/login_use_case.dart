import '../entities/auth_models.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;
  Future<AuthUser> call(String email, String password) =>
      _repository.login(email, password);
}
