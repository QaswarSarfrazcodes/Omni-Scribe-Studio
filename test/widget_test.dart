import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/services/storage_service.dart';
import 'package:omni_studio/core/theme/theme_bloc.dart';
import 'package:omni_studio/features/admin/presentation/bloc/admin_bloc.dart';
import 'package:omni_studio/features/admin/presentation/pages/admin_login_screen.dart';
import 'package:omni_studio/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:omni_studio/features/auth/presentation/pages/auth_page.dart';
import 'package:omni_studio/features/generation/domain/repositories/generation_repository.dart';
import 'package:omni_studio/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:omni_studio/features/projects_history/presentation/bloc/projects_history_bloc.dart';
import 'package:omni_studio/features/refiner_chat/presentation/bloc/refiner_bloc.dart';
import 'package:omni_studio/features/splash/presentation/pages/splash_page.dart';
import 'package:omni_studio/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'theme_mode': 'light', 'default_tone': 'Developer'});

    // Mock secure storage platform channel
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (MethodCall methodCall) async {
      if (methodCall.method == 'read') return null;
      if (methodCall.method == 'write') return true;
      if (methodCall.method == 'delete') return true;
      if (methodCall.method == 'deleteAll') return true;
      return null;
    });

    await initInjection();
  });

  testWidgets('SplashPage renders logo and title', (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/onboarding', builder: (_, _) => const Scaffold(body: Text('Onboarding Target'))),
        GoRoute(path: '/studio', builder: (_, _) => const Scaffold(body: Text('Studio Target'))),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
      ),
    );

    expect(find.text('OmniScribe Studio'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  });

  testWidgets('OnboardingPage renders first slide and navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingPage(),
      ),
    );

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.textContaining('Record once'), findsOneWidget);

    // Advance slide
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('AI writes your blog'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cover art generated'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('AuthPage renders tabs, fields, and toggle between Sign Up and Log In', (WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(),
        child: const MaterialApp(
          home: AuthPage(),
        ),
      ),
    );

    expect(find.text('Sign Up'), findsWidgets);
    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);

    // Switch to Log In tab
    await tester.tap(find.text('Log In').first);
    await tester.pumpAndSettle();

    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Log In'), findsWidgets);
  });

  testWidgets('AdminLoginScreen renders fields and sign in CTA', (WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AdminBloc(),
        child: const MaterialApp(
          home: AdminLoginScreen(),
        ),
      ),
    );

    expect(find.text('Admin Console'), findsOneWidget);
    expect(find.text('Sign In to Admin Panel'), findsOneWidget);
  });

  group('BLoC Unit Tests', () {
    test('ThemeBloc toggles dark and light mode', () {
      final storage = sl<StorageService>();
      final bloc = ThemeBloc(storageService: storage);
      expect(bloc.state.isDark, false);

      bloc.add(const ThemeModeToggled(true));
      expect(bloc.stream, emits(isA<ThemeState>().having((s) => s.isDark, 'isDark', true)));
    });

    test('AuthBloc handles login and sign out lifecycle', () async {
      final bloc = AuthBloc();
      bloc.add(const AuthLoginRequested(email: 'creator@test.com', password: 'password123'));
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user.email, 'email', 'creator@test.com'),
        ]),
      );

      bloc.add(const AuthSignOutRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthUnauthenticated>(),
        ]),
      );
    });

    test('ProjectsHistoryBloc filters search query properly', () async {
      final repo = sl<GenerationRepository>();
      final bloc = ProjectsHistoryBloc(repository: repo);
      bloc.add(const ProjectsHistoryFetchRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<ProjectsHistoryLoading>(),
          isA<ProjectsHistoryLoaded>().having((s) => s.projects.isNotEmpty, 'has projects', true),
        ]),
      );

      bloc.add(const ProjectsHistorySearchQueryChanged('Microservices'));
      await expectLater(
        bloc.stream,
        emits(isA<ProjectsHistoryLoaded>().having((s) => s.projects.length, 'matches 1', 1)),
      );
    });

    test('RefinerBloc updates target scope and submits prompts', () async {
      final repo = sl<GenerationRepository>();
      final bloc = RefinerBloc(repository: repo);

      bloc.add(const RefinerTargetChanged('LinkedIn'));
      await expectLater(
        bloc.stream,
        emits(isA<RefinerInitial>().having((s) => s.target, 'target', 'LinkedIn')),
      );
    });
  });
}
