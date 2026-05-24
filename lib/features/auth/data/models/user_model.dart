import '../../domain/entities/user_entity.dart';

/// Data model for Firebase Auth user — maps between Firebase User
/// and our domain [UserEntity].
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
  });

  /// Create from Firebase User fields.
  factory UserModel.fromFirebase({
    required String uid,
    required String email,
  }) {
    return UserModel(uid: uid, email: email);
  }
}
