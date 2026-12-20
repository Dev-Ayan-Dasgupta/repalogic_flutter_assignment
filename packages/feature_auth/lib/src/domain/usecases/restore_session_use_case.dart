import '../entities/auth_models.dart';
import '../repositories/auth_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);
  final AuthRepository _repository;
  Future<AuthUser?> call() => _repository.restoreSession();
}
