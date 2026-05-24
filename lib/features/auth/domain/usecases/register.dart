import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case: Register a new user.
class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<UserEntity> call({
    required String email,
    required String password,
  }) {
    return _repository.register(email: email, password: password);
  }
}
