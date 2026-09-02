import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams extends Equatable {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class SignUpParams extends Equatable {
  final String email;
  final String password;
  final String fullName;
  const SignUpParams({required this.email, required this.password, required this.fullName});
  @override
  List<Object?> get props => [email, password, fullName];
}

class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;
  LoginUseCase(this.repository);
  @override
  Future<UserEntity> call(LoginParams params) {
    return repository.login(email: params.email, password: params.password);
  }
}

class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;
  SignUpUseCase(this.repository);
  @override
  Future<UserEntity> call(SignUpParams params) {
    return repository.signUp(email: params.email, password: params.password, fullName: params.fullName);
  }
}

class GoogleSignInUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;
  GoogleSignInUseCase(this.repository);
  @override
  Future<UserEntity> call(NoParams params) {
    return repository.googleSignIn();
  }
}

class SignOutUseCase implements UseCase<void, NoParams> {
  final AuthRepository repository;
  SignOutUseCase(this.repository);
  @override
  Future<void> call(NoParams params) {
    return repository.signOut();
  }
}

class ResetPasswordUseCase implements UseCase<void, String> {
  final AuthRepository repository;
  ResetPasswordUseCase(this.repository);
  @override
  Future<void> call(String email) {
    return repository.sendPasswordResetEmail(email);
  }
}

class GetCurrentUserUseCase implements UseCase<UserEntity?, NoParams> {
  final AuthRepository repository;
  GetCurrentUserUseCase(this.repository);
  @override
  Future<UserEntity?> call(NoParams params) {
    return repository.getCurrentUser();
  }
}
