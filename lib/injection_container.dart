import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';
import 'core/services/gemini_ai_service.dart';
import 'core/services/groq_ai_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/unified_ai_service.dart';
import 'core/theme/theme_bloc.dart';

// Auth Feature
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Generation Feature
import 'features/generation/data/datasources/generation_remote_data_source.dart';
import 'features/generation/data/repositories/generation_repository_impl.dart';
import 'features/generation/domain/repositories/generation_repository.dart';
import 'features/generation/presentation/bloc/generation_bloc.dart';

// Other Blocs
import 'features/admin/presentation/bloc/admin_bloc.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/projects_history/presentation/bloc/projects_history_bloc.dart';
import 'features/refiner_chat/presentation/bloc/refiner_bloc.dart';

final sl = GetIt.instance;

Future<void> initInjection() async {
  // --- External / Core Services ---
  final sharedPreferences = await SharedPreferences.getInstance();
  const secureStorage = FlutterSecureStorage();
  final connectivity = Connectivity();

  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);
  sl.registerLazySingleton<Connectivity>(() => connectivity);

  sl.registerLazySingleton<StorageService>(
    () => StorageService(
      sharedPreferences: sl<SharedPreferences>(),
      secureStorage: sl<FlutterSecureStorage>(),
    ),
  );

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<GeminiAIService>(() => GeminiAIService());
  sl.registerLazySingleton<GroqAIService>(() => GroqAIService());

  sl.registerLazySingleton<UnifiedAIService>(
    () => UnifiedAIService(
      geminiService: sl<GeminiAIService>(),
      groqService: sl<GroqAIService>(),
      storageService: sl<StorageService>(),
    ),
  );

  // --- Data Sources ---
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );

  sl.registerLazySingleton<GenerationRemoteDataSource>(
    () => GenerationRemoteDataSourceImpl(
      dioClient: sl<DioClient>(),
      unifiedAIService: sl<UnifiedAIService>(),
    ),
  );

  // --- Repositories ---
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      storageService: sl<StorageService>(),
    ),
  );

  sl.registerLazySingleton<GenerationRepository>(
    () => GenerationRepositoryImpl(
      remoteDataSource: sl<GenerationRemoteDataSource>(),
    ),
  );

  // --- Use Cases ---
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignUpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GoogleSignInUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignOutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));

  // --- Blocs ---
  sl.registerFactory(
    () => ThemeBloc(storageService: sl<StorageService>()),
  );

  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      signUpUseCase: sl<SignUpUseCase>(),
      googleSignInUseCase: sl<GoogleSignInUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
      resetPasswordUseCase: sl<ResetPasswordUseCase>(),
      getCurrentUserUseCase: sl<GetCurrentUserUseCase>(),
    ),
  );

  sl.registerFactory(
    () => GenerationBloc(repository: sl<GenerationRepository>()),
  );

  sl.registerFactory(
    () => ProjectsHistoryBloc(repository: sl<GenerationRepository>()),
  );

  sl.registerFactory(
    () => RefinerBloc(repository: sl<GenerationRepository>()),
  );

  sl.registerFactory(
    () => NotificationsBloc(),
  );

  sl.registerFactory(
    () => AdminBloc(),
  );
}
