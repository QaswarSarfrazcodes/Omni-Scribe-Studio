import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

// --- Events ---
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  const AuthSignUpRequested({required this.email, required this.password, required this.fullName});
  @override
  List<Object?> get props => [email, password, fullName];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

class AuthPasswordResetRequested extends AuthEvent {
  final String email;
  const AuthPasswordResetRequested({required this.email});
  @override
  List<Object?> get props => [email];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthProfileUpdated extends AuthEvent {
  final String fullName;
  final String? avatarUrl;
  const AuthProfileUpdated({required this.fullName, this.avatarUrl});
  @override
  List<Object?> get props => [fullName, avatarUrl];
}

// --- States ---
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthPasswordResetSent extends AuthState {
  final String email;
  const AuthPasswordResetSent(this.email);
  @override
  List<Object?> get props => [email];
}

// --- Bloc ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase? loginUseCase;
  final SignUpUseCase? signUpUseCase;
  final GoogleSignInUseCase? googleSignInUseCase;
  final SignOutUseCase? signOutUseCase;
  final ResetPasswordUseCase? resetPasswordUseCase;
  final GetCurrentUserUseCase? getCurrentUserUseCase;

  AuthBloc({
    this.loginUseCase,
    this.signUpUseCase,
    this.googleSignInUseCase,
    this.signOutUseCase,
    this.resetPasswordUseCase,
    this.getCurrentUserUseCase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>((event, emit) async {
      emit(AuthLoading());
      if (getCurrentUserUseCase != null) {
        try {
          final user = await getCurrentUserUseCase!(const NoParams());
          if (user != null) {
            emit(AuthAuthenticated(user));
            return;
          }
        } catch (_) {}
      }
      emit(AuthUnauthenticated());
    });

    on<AuthSignUpRequested>((event, emit) async {
      emit(AuthLoading());
      if (signUpUseCase != null) {
        try {
          final user = await signUpUseCase!(
            SignUpParams(
              email: event.email,
              password: event.password,
              fullName: event.fullName,
            ),
          );
          emit(AuthAuthenticated(user));
          return;
        } catch (e) {
          emit(AuthFailure(e.toString()));
          return;
        }
      }
      // Fallback
      await Future.delayed(const Duration(milliseconds: 400));
      emit(
        AuthAuthenticated(
          UserEntity(
            id: 'usr-new',
            email: event.email,
            fullName: event.fullName.isEmpty ? event.email.split('@').first : event.fullName,
            isAdmin: event.email.contains('admin'),
          ),
        ),
      );
    });

    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());
      if (loginUseCase != null) {
        try {
          final user = await loginUseCase!(
            LoginParams(email: event.email, password: event.password),
          );
          emit(AuthAuthenticated(user));
          return;
        } catch (e) {
          emit(AuthFailure(e.toString()));
          return;
        }
      }
      // Fallback
      await Future.delayed(const Duration(milliseconds: 400));
      emit(
        AuthAuthenticated(
          UserEntity(
            id: 'usr-${event.email.hashCode.abs()}',
            email: event.email,
            fullName: event.email.split('@').first,
            isAdmin: event.email.contains('admin'),
          ),
        ),
      );
    });

    on<AuthGoogleSignInRequested>((event, emit) async {
      emit(AuthLoading());
      if (googleSignInUseCase != null) {
        try {
          final user = await googleSignInUseCase!(const NoParams());
          emit(AuthAuthenticated(user));
          return;
        } catch (e) {
          emit(AuthFailure(e.toString()));
          return;
        }
      }
      await Future.delayed(const Duration(milliseconds: 400));
      emit(
        const AuthAuthenticated(
          UserEntity(
            id: 'usr-google',
            email: 'google.creator@omniscribe.studio',
            fullName: 'Google Creator',
            isAdmin: true,
          ),
        ),
      );
    });

    on<AuthPasswordResetRequested>((event, emit) async {
      if (resetPasswordUseCase != null) {
        try {
          await resetPasswordUseCase!(event.email);
        } catch (_) {}
      }
      emit(AuthPasswordResetSent(event.email));
    });

    on<AuthSignOutRequested>((event, emit) async {
      emit(AuthLoading());
      if (signOutUseCase != null) {
        try {
          await signOutUseCase!(const NoParams());
        } catch (_) {}
      }
      emit(AuthUnauthenticated());
    });

    on<AuthProfileUpdated>((event, emit) {
      if (state is AuthAuthenticated) {
        final current = (state as AuthAuthenticated).user;
        emit(
          AuthAuthenticated(
            current.copyWith(
              fullName: event.fullName,
              avatarUrl: event.avatarUrl ?? current.avatarUrl,
            ),
          ),
        );
      }
    });
  }
}
