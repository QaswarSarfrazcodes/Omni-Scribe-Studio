import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _checkSessionAndRoute();
  }

  Future<void> _checkSessionAndRoute() async {
    final prefs = SharedPreferences.getInstance();
    final sessionFuture = Future<bool>(() {
      try {
        return Supabase.instance.client.auth.currentSession != null;
      } catch (_) {
        return false;
      }
    });

    final results = await Future.wait([prefs, sessionFuture]);
    final seenOnboarding =
        (results[0] as SharedPreferences).getBool('seen_onboarding') ?? false;
    final hasSession = results[1] as bool;

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    if (hasSession) {
      context.go('/studio');
    } else if (!seenOnboarding) {
      context.go('/onboarding');
    } else {
      context.go('/auth');
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.orb,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  final scale = 1.0 + (_pulse.value * 0.05);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: FreshMint.accentDeep.withValues(alpha: 0.22),
                        blurRadius: 28,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        gradient: FreshMint.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: FreshMint.accentDeepDark,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'OmniScribe Studio',
                style: AppTextStyles.h1.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'AI Omnichannel Video Repurposing',
                style: AppTextStyles.caption.copyWith(
                  color: FreshMint.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
