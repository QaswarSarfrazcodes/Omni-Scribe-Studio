import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final StorageService storageService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.storageService,
  });

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    try {
      final user = await remoteDataSource.login(email, password);
      await storageService.saveAuthSession(
        token: 'token-${user.id}',
        userId: user.id,
        email: user.email,
        fullName: user.fullName,
      );
      return user;
    } on AuthExceptionCustom catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final user = await remoteDataSource.signUp(email, password, fullName);
      await storageService.saveAuthSession(
        token: 'token-${user.id}',
        userId: user.id,
        email: user.email,
        fullName: user.fullName,
      );
      return user;
    } on AuthExceptionCustom catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserEntity> googleSignIn() async {
    try {
      final user = await remoteDataSource.googleSignIn();
      await storageService.saveAuthSession(
        token: 'token-${user.id}',
        userId: user.id,
        email: user.email,
        fullName: user.fullName,
      );
      return user;
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
    } catch (e) {
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await remoteDataSource.signOut();
    await storageService.clearAuthSession();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final cachedEmail = await storageService.getUserEmail();
    if (cachedEmail == null || cachedEmail.isEmpty) {
      return null;
    }
    final user = await remoteDataSource.getCurrentUser();
    return user;
  }

  @override
  Future<UserEntity> updateProfile({required String fullName, String? avatarUrl}) async {
    final updated = await remoteDataSource.updateProfile(fullName: fullName, avatarUrl: avatarUrl);
    await storageService.saveAuthSession(
      token: 'token-${updated.id}',
      userId: updated.id,
      email: updated.email,
      fullName: updated.fullName,
    );
    return updated;
  }

  @override
  Future<void> deleteAccount() async {
    await remoteDataSource.deleteAccount();
    await storageService.clearAuthSession();
  }
}
