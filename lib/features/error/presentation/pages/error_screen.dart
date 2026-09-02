import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/constants/app_theme.dart';
import 'package:omni_studio/core/widgets/app_ambient_background.dart';
import 'package:omni_studio/core/widgets/app_pill_button.dart';

class ErrorScreen extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const ErrorScreen({
    super.key,
    this.title = "You're Offline",
    this.message = 'Please check your internet connection and try again to continue syncing your drafts.',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.orb,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: FreshMint.accentDeep.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 48,
                      color: FreshMint.accentDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(title, style: AppTextStyles.h1.copyWith(fontSize: 24, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 32),
                AppPillButton(
                  label: 'Retry Connection',
                  icon: Icons.refresh_rounded,
                  style: PillButtonStyle.luxury,
                  onPressed: onRetry ?? () => context.go('/studio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
