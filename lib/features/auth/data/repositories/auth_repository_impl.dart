import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';

/// Implementation of [AuthRepository] backed by Firebase Auth.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.register(
        email: email,
        password: password,
      );
    } on ServerException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.login(
        email: email,
        password: password,
      );
    } on ServerException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> logout() => _remoteDataSource.logout();

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _remoteDataSource.getCurrentUser();
  }

  @override
  Stream<UserEntity?> get authStateChanges =>
      _remoteDataSource.authStateChanges;
}
