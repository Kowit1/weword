import '../entities/user_entity.dart';

/// Contract for authentication operations.
///
/// Implemented in the data layer using Firebase Auth.
abstract class AuthRepository {
  /// Register a new user with email and password.
  Future<UserEntity> register({
    required String email,
    required String password,
  });

  /// Sign in with email and password.
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  /// Sign out the current user.
  Future<void> logout();

  /// Returns the currently authenticated user, or null.
  Future<UserEntity?> getCurrentUser();

  /// Stream of auth state changes.
  Stream<UserEntity?> get authStateChanges;
}
