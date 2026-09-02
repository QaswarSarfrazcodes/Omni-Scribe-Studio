import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({required String email, required String password});
  Future<UserEntity> signUp({required String email, required String password, required String fullName});
  Future<UserEntity> googleSignIn();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity> updateProfile({required String fullName, String? avatarUrl});
  Future<void> deleteAccount();
}
