import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_theme.dart';
import 'core/theme/theme_bloc.dart';
import 'features/admin/presentation/bloc/admin_bloc.dart';
import 'features/admin/presentation/pages/admin_dashboard_screen.dart';
import 'features/admin/presentation/pages/admin_error_logs_screen.dart';
import 'features/admin/presentation/pages/admin_generation_logs_screen.dart';
import 'features/admin/presentation/pages/admin_login_screen.dart';
import 'features/admin/presentation/pages/admin_users_screen.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/dashboard/presentation/pages/content_dashboard_page.dart';
import 'features/error/presentation/pages/error_screen.dart';
import 'features/generation/presentation/bloc/generation_bloc.dart';
import 'features/generation/presentation/pages/ai_processing_page.dart';
import 'features/home/presentation/pages/studio_home_page.dart';
import 'features/monetization/presentation/pages/pro_upgrade_screen.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/notifications/presentation/pages/notifications_screen.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/player/presentation/pages/synchronized_video_player_page.dart';
import 'features/profile/presentation/pages/profile_account_screen.dart';
import 'features/projects_history/presentation/bloc/projects_history_bloc.dart';
import 'features/projects_history/presentation/pages/project_detail_screen.dart';
import 'features/projects_history/presentation/pages/projects_history_screen.dart';
import 'features/referral/presentation/pages/referral_invite_screen.dart';
import 'features/refiner_chat/presentation/bloc/refiner_bloc.dart';
import 'features/settings/presentation/pages/settings_screen.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'features/support/presentation/pages/help_center_screen.dart';
import 'injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try initializing Supabase (fallback gracefully if keys are absent)
  try {
    await Supabase.initialize(
      url: const String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://placeholder.supabase.co'),
      anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'placeholder-anon-key'),
    );
  } catch (_) {}

  // Initialize Clean Architecture Service Locator (get_it)
  await initInjection();

  runApp(const OmniScribeApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) {
        final tabParam = state.uri.queryParameters['tab'];
        final tab = tabParam == 'login' ? AuthTab.login : AuthTab.signUp;
        return AuthPage(initialTab: tab);
      },
    ),
    GoRoute(
      path: '/studio',
      builder: (context, state) => const StudioHomePage(),
    ),
    GoRoute(
      path: '/processing/:id',
      builder: (context, state) => AiProcessingPage(
        projectId: state.pathParameters['id'] ?? 'proj-1',
      ),
    ),
    GoRoute(
      path: '/dashboard/:id',
      builder: (context, state) => ContentDashboardPage(
        projectId: state.pathParameters['id'] ?? 'demo-1',
      ),
    ),
    GoRoute(
      path: '/player/:id',
      builder: (context, state) => SynchronizedVideoPlayerPage(
        projectId: state.pathParameters['id'] ?? 'demo-1',
      ),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const ProjectsHistoryScreen(),
    ),
    GoRoute(
      path: '/project/:id',
      builder: (context, state) {
        final isFailed = state.uri.queryParameters['failed'] == 'true';
        return ProjectDetailScreen(
          projectId: state.pathParameters['id'] ?? 'demo-1',
          isFailed: isFailed,
        );
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileAccountScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/help',
      builder: (context, state) => const HelpCenterScreen(),
    ),
    GoRoute(
      path: '/upgrade',
      builder: (context, state) => const ProUpgradeScreen(),
    ),
    GoRoute(
      path: '/referral',
      builder: (context, state) => const ReferralInviteScreen(),
    ),
    GoRoute(
      path: '/error',
      builder: (context, state) => const ErrorScreen(),
    ),
    // --- Web Admin Routes ---
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/users',
      builder: (context, state) => const AdminUsersScreen(),
    ),
    GoRoute(
      path: '/admin/logs',
      builder: (context, state) => const AdminGenerationLogsScreen(),
    ),
    GoRoute(
      path: '/admin/errors',
      builder: (context, state) => const AdminErrorLogsScreen(),
    ),
  ],
);

class OmniScribeApp extends StatelessWidget {
  const OmniScribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => sl<ThemeBloc>()),
        BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested())),
        BlocProvider<GenerationBloc>(create: (_) => sl<GenerationBloc>()),
        BlocProvider<ProjectsHistoryBloc>(create: (_) => sl<ProjectsHistoryBloc>()..add(const ProjectsHistoryFetchRequested())),
        BlocProvider<RefinerBloc>(create: (_) => sl<RefinerBloc>()),
        BlocProvider<NotificationsBloc>(create: (_) => sl<NotificationsBloc>()..add(const NotificationsFetchRequested())),
        BlocProvider<AdminBloc>(create: (_) => sl<AdminBloc>()..add(const AdminDataFetchRequested())),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'OmniScribe Studio',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
