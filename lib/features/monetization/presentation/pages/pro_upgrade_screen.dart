import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/glass_container.dart';

enum ProPlan { monthly, yearly }

class ProUpgradeScreen extends StatefulWidget {
  const ProUpgradeScreen({super.key});

  @override
  State<ProUpgradeScreen> createState() => _ProUpgradeScreenState();
}

class _ProUpgradeScreenState extends State<ProUpgradeScreen> {
  ProPlan _plan = ProPlan.yearly;

  void _handleSubscribe() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.verified_rounded, color: FreshMint.success, size: 24),
            const SizedBox(width: 8),
            Text('Pro Activated!', style: AppTextStyles.h2),
          ],
        ),
        content: Text(
          'Welcome to OmniScribe Studio Pro. You have unlocked unlimited multimodal generation with Gemini 2.0 Flash, Groq 70B, and 4K Cover Art.',
          style: AppTextStyles.body,
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FreshMint.accentDeep,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/studio');
            },
            child: const Text('Back to Studio'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Top Bar with close & PRO badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: FreshMint.textPrimary, size: 24),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/studio');
                      }
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: FreshMint.primaryGradient,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: [
                        BoxShadow(
                          color: FreshMint.accentDeep.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.diamond_rounded, size: 14, color: FreshMint.accentDeepDark),
                        const SizedBox(width: 6),
                        Text(
                          'PRO SUITE',
                          style: AppTextStyles.caption.copyWith(
                            color: FreshMint.accentDeepDark,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Brand Mark Emblem
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: FreshMint.accentDeep.withValues(alpha: 0.20),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        gradient: FreshMint.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: FreshMint.accentDeepDark,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Headline
              Text(
                'Unlock OmniScribe\nStudio Pro',
                textAlign: TextAlign.center,
                style: AppTextStyles.display.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Unlimited video transcription, multi-agent AI refiners, custom voice cloning, and 4K cover art — ad-free & lightning fast.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: FreshMint.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Plan Switcher Cards
              Row(
                children: [
                  Expanded(
                    child: _PlanGlassCard(
                      title: 'Annual Plan',
                      price: '\$14.99',
                      period: '/ month',
                      badge: 'SAVE 20%',
                      subtitle: 'Billed \$179.88/yr',
                      isSelected: _plan == ProPlan.yearly,
                      onTap: () => setState(() => _plan = ProPlan.yearly),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PlanGlassCard(
                      title: 'Monthly Plan',
                      price: '\$18.99',
                      period: '/ month',
                      subtitle: 'Billed monthly',
                      isSelected: _plan == ProPlan.monthly,
                      onTap: () => setState(() => _plan = ProPlan.monthly),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Feature Highlights List
              GlassContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: 24,
                child: Column(
                  children: [
                    _featureRow('Gemini 2.0 Flash & Groq 70B LPUs', 'Unrestricted high-speed generation'),
                    _featureRow('Whisper Large v3 Transcription', '99.4% speech-to-text accuracy in 98 languages'),
                    _featureRow('Autonomous Multi-Turn Refiner', 'Conversational editor with real-time diffs'),
                    _featureRow('4K Cover Art Synthesis Studio', 'Cinematic, Cyberpunk, 3D and Watercolor styles'),
                    _featureRow('Direct Social Media One-Tap Share', 'Markdown, LinkedIn, X Thread, YouTube Chapters'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Subscribe CTA Button
              AppPillButton(
                label: _plan == ProPlan.yearly ? 'Start 7-Day Free Trial' : 'Upgrade to Pro Monthly',
                style: PillButtonStyle.solid,
                icon: Icons.auto_awesome_rounded,
                onPressed: _handleSubscribe,
              ),
              const SizedBox(height: 14),
              Text(
                'Cancel anytime with 1-click in Google Play / App Store • 100% Money-Back Guarantee',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.textSecondary),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureRow(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: FreshMint.bgSurfaceWarm,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: FreshMint.accentDeep, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13.5)),
                Text(subtitle, style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanGlassCard extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? badge;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlanGlassCard({
    required this.title,
    required this.price,
    required this.period,
    this.badge,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      onTap: onTap,
      surfaceColor: isSelected ? FreshMint.bgSurfaceWarm : Colors.white,
      borderWidth: isSelected ? 2.0 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSelected ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: FreshMint.accentDeep,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: AppTextStyles.h1.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(period, style: AppTextStyles.caption.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.textSecondary)),
        ],
      ),
    );
  }
}
