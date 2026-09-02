import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/constants/app_assets.dart';
import 'package:omni_studio/core/constants/app_theme.dart';
import 'package:omni_studio/core/widgets/app_ambient_background.dart';
import 'package:omni_studio/core/widgets/app_bottom_nav.dart';
import 'package:omni_studio/core/widgets/app_pill_button.dart';

class HelpCategory {
  const HelpCategory({
    this.icon,
    this.imagePath,
    required this.title,
    required this.subtitle,
  });
  final IconData? icon;
  final String? imagePath;
  final String title;
  final String subtitle;
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _categories = [
    HelpCategory(
      imagePath: AppAssets.videoIcon,
      icon: Icons.movie_filter_rounded,
      title: 'Video Repurposing',
      subtitle: 'Trimming, codecs, Whisper limits',
    ),
    HelpCategory(
      imagePath: AppAssets.aiChatbot,
      icon: Icons.psychology_rounded,
      title: 'Multi-Agent Prompts',
      subtitle: 'Voice tone, thread formats',
    ),
    HelpCategory(
      icon: Icons.diamond_rounded,
      title: 'Billing & Pro Plans',
      subtitle: 'Invoices, cancellations, credits',
    ),
    HelpCategory(
      imagePath: AppAssets.referFriend,
      icon: Icons.card_giftcard_rounded,
      title: 'Referral Rewards',
      subtitle: 'Claiming free Pro months',
    ),
  ];

  static const _faqs = [
    (
      'What video formats are supported?',
      'OmniScribe supports MP4, MOV, MKV, WebM, and standard MP3/WAV/AAC audio files up to 2GB in size.',
    ),
    (
      'How does the multi-agent refiner work?',
      'When you submit an edit prompt, separate agent workers analyze the transcript context and synthesize tailored revisions for blog posts, LinkedIn hooks, and Twitter threads simultaneously.',
    ),
    (
      'Can I cancel my Pro subscription anytime?',
      'Yes, you can cancel your subscription at any time with 1 tap in Settings > Subscription Plan. You keep full access until the end of your billing cycle.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/studio');
                      }
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Help & Support',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h2.copyWith(fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 16),

              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: FreshMint.inputBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: FreshMint.shadow,
                      blurRadius: 12,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: FreshMint.accentDeep, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search help guides & FAQs...',
                          hintStyle: AppTextStyles.body.copyWith(color: FreshMint.textSecondary),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('Browse Categories', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.25,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: FreshMint.inputBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: FreshMint.shadow,
                          blurRadius: 12,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: FreshMint.bgSurfaceWarm,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: cat.imagePath != null
                              ? Image.asset(
                                  cat.imagePath!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Icon(
                                    cat.icon ?? Icons.help_outline_rounded,
                                    color: FreshMint.accentDeep,
                                    size: 20,
                                  ),
                                )
                              : Icon(
                                  cat.icon ?? Icons.help_outline_rounded,
                                  color: FreshMint.accentDeep,
                                  size: 20,
                                ),
                        ),
                        const SizedBox(height: 10),
                        Text(cat.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(cat.subtitle, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              Text('Frequently Asked Questions', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              ..._faqs.map((faq) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: FreshMint.inputBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: FreshMint.shadow,
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                      title: Text(faq.$1, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13.5)),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                          child: Text(
                            faq.$2,
                            style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary, fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 24),

              // Live Support CTA
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: FreshMint.bgSurfaceWarm,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: FreshMint.accentFill),
                ),
                child: Column(
                  children: [
                    Text('Still have questions?', style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text(
                      'Our creator support team responds in under 15 minutes.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    AppPillButton(
                      label: 'Chat with Support',
                      icon: Icons.chat_rounded,
                      style: PillButtonStyle.solid,
                      height: 48,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Support ticket opened. Connecting to agent...'),
                            backgroundColor: FreshMint.accentDeep,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
