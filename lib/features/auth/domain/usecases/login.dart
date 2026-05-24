import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case: Log in an existing user.
class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<UserEntity> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}
